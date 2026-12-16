// SPDX-License-Identifier: GPL-2.0
/*
 * mailbox.c - JC's platform driver for the LiteX SPI mailbox (Phase 4d).
 *
 * Device tree:  compatible = "jc,litex-mailbox", reg, interrupts  (devicetree/)
 * Userspace:    /dev/mailbox   read() blocks, returns one struct mbx_record per frame
 *               poll()/select() supported, O_NONBLOCK -> -EAGAIN
 *               sysfs: latest, frames, crc_errors, overruns
 *
 * Data flow: STM32 -> SPI -> mailbox regs -> IRQ -> mbx_irq() copies the frame into
 * a small ring buffer -> wakes readers -> mbx_read() copies to userspace.
 *
 * Written for Linux 6.12 (the reference Buildroot kernel). Kernel-C reminders:
 *   - errors are negative errno values; "goto err_x" unwinds in reverse order
 *     (here devm_* does most unwinding for you)
 *   - __iomem pointers are only touched through readl()/litex_read32(), never *ptr
 *   - container_of(ptr, type, member) gets the outer struct from a member pointer
 */
#include <linux/module.h>
#include <linux/platform_device.h>
#include <linux/of.h>
#include <linux/io.h>
#include <linux/interrupt.h>
#include <linux/miscdevice.h>
#include <linux/fs.h>
#include <linux/poll.h>
#include <linux/uaccess.h>
#include <linux/spinlock.h>
#include <linux/wait.h>
#include <linux/timekeeping.h>
#include <linux/litex.h>        /* litex_read32() / litex_write32() */

#include "mailbox_regs.h"
#include "mailbox_frame.h"      /* from common/, see Kbuild ccflags */

#define DRV_NAME   "jc-mailbox"
#define RING_SIZE  64           /* records; must be a power of two */

struct mbx_dev {
	struct device       *dev;
	void __iomem        *base;
	int                  irq;
	struct miscdevice    misc;

	spinlock_t           lock;          /* protects everything below */
	struct mbx_record    ring[RING_SIZE];
	unsigned int         head;          /* next slot the IRQ writes */
	unsigned int         tail;          /* next slot read() takes */
	struct mbx_record    latest;
	bool                 have_latest;
	u32                  overruns;
	wait_queue_head_t    wq;
};

/* ---------------------------------------------------------------------------------- */
/* Register helpers                                                                  */

static inline u32 mbx_rd(struct mbx_dev *m, unsigned int off)
{
	return litex_read32(m->base + off);
}

static inline void mbx_wr(struct mbx_dev *m, unsigned int off, u32 val)
{
	litex_write32(m->base + off, val);
}

/* Ring buffer helpers. Call with m->lock held. */
static inline bool ring_empty(struct mbx_dev *m) { return m->head == m->tail; }
static inline bool ring_full(struct mbx_dev *m)  { return m->head - m->tail == RING_SIZE; }

/* ---------------------------------------------------------------------------------- */
/* Interrupt handler (hard IRQ context: no sleeping, no copy_to_user, no mutex)      */

static irqreturn_t mbx_irq(int irq, void *data)
{
	struct mbx_dev *m = data;
	struct mbx_record rec = { 0 };
	u32 pending;

	pending = mbx_rd(m, MBX_REG_EV_PENDING);
	if (!(pending & MBX_EV_NEW_FRAME))
		return IRQ_NONE;            /* not ours (or spurious) */

	rec.timestamp_ns = ktime_get_real_ns();

	/* %TODO(P4d): read DATA0..DATA2 and unpack them into rec.raw[0..11].
	 *   Byte 0 is in bits 31:24 of DATA0 (docs/ICD.md). Shifts and masks, e.g.
	 *     rec.raw[0] = (d0 >> 24) & 0xff;
	 *   Do it in a loop over the three words rather than 12 lines. */

	/* %TODO(P4d): acknowledge the event by writing MBX_EV_NEW_FRAME to EV_PENDING.
	 *   Think: should you ack before or after reading the data? What happens if
	 *   a new frame arrives in between? (Look at what the gateware does when a
	 *   second frame arrives before the first is read.) */

	spin_lock(&m->lock);
	/* %TODO(P4d): store rec:
	 *     m->latest = rec; m->have_latest = true;
	 *     if the ring is full: drop the OLDEST (m->tail++) and m->overruns++
	 *       (or keep the oldest: decide, and write it in docs/ICD.md section 4)
	 *     m->ring[m->head & (RING_SIZE - 1)] = rec; m->head++; */
	spin_unlock(&m->lock);

	wake_up_interruptible(&m->wq);
	return IRQ_HANDLED;
}

/* ---------------------------------------------------------------------------------- */
/* File operations                                                                    */

static inline struct mbx_dev *file_to_mbx(struct file *f)
{
	/* misc_open() sets private_data to our struct miscdevice. */
	return container_of(f->private_data, struct mbx_dev, misc);
}

static ssize_t mbx_read(struct file *f, char __user *buf, size_t len, loff_t *off)
{
	struct mbx_dev *m = file_to_mbx(f);
	struct mbx_record rec;
	unsigned long flags;
	int ret;

	if (len < sizeof(rec))
		return -EINVAL;             /* userspace must read whole records */

	/* %TODO(P4d): wait for data.
	 *   if (f->f_flags & O_NONBLOCK) and the ring is empty -> return -EAGAIN
	 *   else wait_event_interruptible(m->wq, <ring not empty>)
	 *        and return -ERESTARTSYS if it returns nonzero.
	 *   Checking the ring outside the lock in the wait condition is OK here
	 *   (why? because we re-check under the lock below). */
	ret = 0;
	(void)ret;

	spin_lock_irqsave(&m->lock, flags);  /* _irqsave: the IRQ handler takes this lock too */
	if (ring_empty(m)) {
		spin_unlock_irqrestore(&m->lock, flags);
		return -EAGAIN;             /* lost a race with another reader */
	}
	/* %TODO(P4d): rec = m->ring[m->tail & (RING_SIZE - 1)]; m->tail++; */
	memset(&rec, 0, sizeof(rec));
	spin_unlock_irqrestore(&m->lock, flags);

	/* Only now, with the lock dropped, touch user memory (copy_to_user may sleep). */
	/* %TODO(P4d): copy_to_user(buf, &rec, sizeof(rec)); nonzero -> -EFAULT.
	 *   Return sizeof(rec). */
	return -ENODATA;
}

static __poll_t mbx_poll(struct file *f, struct poll_table_struct *wait)
{
	struct mbx_dev *m = file_to_mbx(f);
	__poll_t mask = 0;

	poll_wait(f, &m->wq, wait);
	/* %TODO(P4d): if the ring is not empty, mask |= EPOLLIN | EPOLLRDNORM. */
	(void)m;
	return mask;
}

static const struct file_operations mbx_fops = {
	.owner  = THIS_MODULE,
	.read   = mbx_read,
	.poll   = mbx_poll,
	.llseek = noop_llseek,
};

/* ---------------------------------------------------------------------------------- */
/* sysfs: /sys/bus/platform/devices/<addr>.mailbox/{latest,frames,crc_errors,overruns} */

static ssize_t latest_show(struct device *dev, struct device_attribute *attr, char *buf)
{
	struct mbx_dev *m = dev_get_drvdata(dev);

	/* %TODO(P4d): copy m->latest under the lock (spin_lock_irqsave), decode it
	 *   (seq, temp, humidity, pressure, flags; little-endian fields, see
	 *   common/mailbox_frame.h offsets; get_unaligned_le16() helps) and print
	 *   "seq temp_centi_c hum_centi_pct pressure_pa flags\n" with sysfs_emit().
	 *   If !have_latest, emit "none\n". */
	(void)m;
	return sysfs_emit(buf, "none\n");
}
static DEVICE_ATTR_RO(latest);   /* makes dev_attr_latest, mode 0444, using latest_show */

static ssize_t frames_show(struct device *dev, struct device_attribute *attr, char *buf)
{
	struct mbx_dev *m = dev_get_drvdata(dev);

	return sysfs_emit(buf, "%u\n", mbx_rd(m, MBX_REG_FRAMES));
}
static DEVICE_ATTR_RO(frames);

/* %TODO(P4d): crc_errors (from the MBX_REG_CRC_ERRORS register) and overruns
 * (from m->overruns), same pattern as frames. Then add them to mbx_attrs[]. */

static struct attribute *mbx_attrs[] = {
	&dev_attr_latest.attr,
	&dev_attr_frames.attr,
	NULL,
};
ATTRIBUTE_GROUPS(mbx);           /* makes mbx_groups[] for .dev_groups below */

/* ---------------------------------------------------------------------------------- */
/* Probe / remove                                                                     */

static int mbx_probe(struct platform_device *pdev)
{
	struct device *dev = &pdev->dev;
	struct mbx_dev *m;
	int ret;

	m = devm_kzalloc(dev, sizeof(*m), GFP_KERNEL);   /* freed automatically on unbind */
	if (!m)
		return -ENOMEM;
	m->dev = dev;
	spin_lock_init(&m->lock);
	init_waitqueue_head(&m->wq);
	platform_set_drvdata(pdev, m);

	/* %TODO(P4d): map the registers:
	 *     m->base = devm_platform_ioremap_resource(pdev, 0);
	 *     if (IS_ERR(m->base)) return PTR_ERR(m->base);
	 *   (Kernel idiom: pointer-returning calls encode errors with ERR_PTR.) */

	/* %TODO(P4d): get the IRQ number with platform_get_irq(pdev, 0); < 0 is an error. */

	/* Quiet the hardware before the handler can run. */
	/* %TODO(P4d): write 0 to EV_ENABLE and clear EV_PENDING. */

	/* %TODO(P4d): devm_request_irq(dev, m->irq, mbx_irq, 0, DRV_NAME, m);
	 *   Return the error with dev_err_probe(dev, ret, "irq request failed\n"). */

	m->misc.minor  = MISC_DYNAMIC_MINOR;
	m->misc.name   = "mailbox";          /* -> /dev/mailbox */
	m->misc.fops   = &mbx_fops;
	m->misc.parent = dev;
	m->misc.mode   = 0444;
	ret = misc_register(&m->misc);
	if (ret)
		return dev_err_probe(dev, ret, "misc_register failed\n");

	/* %TODO(P4d): enable the mailbox (CTRL) and the interrupt (EV_ENABLE) last,
	 *   once everything that the IRQ handler and readers use is ready. */

	dev_info(dev, "mailbox at %p irq %d\n", m->base, m->irq);
	return 0;
}

static void mbx_remove(struct platform_device *pdev)
{
	struct mbx_dev *m = platform_get_drvdata(pdev);

	/* %TODO(P4d): disable the interrupt in hardware (EV_ENABLE = 0) first. */
	misc_deregister(&m->misc);
	/* devm_* takes care of the IRQ, the mapping and the memory, in reverse order. */
}

static const struct of_device_id mbx_of_match[] = {
	{ .compatible = "jc,litex-mailbox" },
	{ /* sentinel */ }
};
MODULE_DEVICE_TABLE(of, mbx_of_match);

static struct platform_driver mbx_driver = {
	.probe  = mbx_probe,
	.remove = mbx_remove,          /* void-returning since Linux 6.11 */
	.driver = {
		.name           = DRV_NAME,
		.of_match_table = mbx_of_match,
		.dev_groups     = mbx_groups,
	},
};
module_platform_driver(mbx_driver);  /* generates module_init/exit that (un)register it */

MODULE_LICENSE("GPL");
MODULE_AUTHOR("JC");
MODULE_DESCRIPTION("SPI mailbox driver for JC's LiteX SoC on the Arty A7");

// SPDX-License-Identifier: GPL-2.0
/*
 * membuf.c - Phase 4a/4b practice char device, on your PC or in QEMU.
 *
 * /dev/membuf stores up to MEMBUF_SIZE bytes.
 *   echo hi > /dev/membuf     writes the buffer
 *   cat /dev/membuf           blocks until there is new data, then returns it
 * A kernel timer fakes "new data" every second (like the mailbox IRQ will),
 * so the blocking read() works the same way your real driver's will.
 *
 * Kernel C idioms you meet here (see the learning plan, Step 4a):
 *   - struct file_operations with designated initialisers (.read = ...)
 *   - negative errno return values (-EFAULT, -ERESTARTSYS)
 *   - copy_to_user / copy_from_user: never touch a user pointer directly
 *   - a mutex for process context, wait_event_interruptible for blocking
 */
#include <linux/module.h>
#include <linux/miscdevice.h>
#include <linux/fs.h>
#include <linux/uaccess.h>
#include <linux/mutex.h>
#include <linux/wait.h>
#include <linux/timer.h>
#include <linux/jiffies.h>
#include <linux/slab.h>

#define MEMBUF_SIZE 256

static char buf[MEMBUF_SIZE];
static size_t buf_len;
static unsigned long generation;        /* bumps on every new data */
static DEFINE_MUTEX(buf_lock);
static DECLARE_WAIT_QUEUE_HEAD(buf_wq);
static struct timer_list tick;

/* Each open file remembers which generation it last saw. */
struct membuf_reader {
	unsigned long seen;
};

static void tick_fn(struct timer_list *t)
{
	/* Timer callbacks run in softirq (atomic) context: no sleeping, so no mutex here.
	 * %TODO(P4b): is reading/writing `generation` here racy with read()? What would
	 * you use instead of the mutex in atomic context? (Answer before Step 4d.) */
	generation++;
	wake_up_interruptible(&buf_wq);
	mod_timer(&tick, jiffies + HZ);
}

static int membuf_open(struct inode *inode, struct file *f)
{
	struct membuf_reader *r = kzalloc(sizeof(*r), GFP_KERNEL);

	if (!r)
		return -ENOMEM;
	r->seen = generation;
	f->private_data = r;
	return 0;
}

static int membuf_release(struct inode *inode, struct file *f)
{
	kfree(f->private_data);
	return 0;
}

static ssize_t membuf_read(struct file *f, char __user *ubuf, size_t len, loff_t *off)
{
	struct membuf_reader *r = f->private_data;
	ssize_t ret;

	/* %TODO(P4b): block until generation != r->seen:
	 *     if (wait_event_interruptible(buf_wq, generation != r->seen))
	 *             return -ERESTARTSYS;      // a signal (Ctrl-C) woke us
	 * then update r->seen. */
	(void)r;

	mutex_lock(&buf_lock);
	/* %TODO(P4a): copy min(len, buf_len) bytes to the user with copy_to_user().
	 *   copy_to_user returns the number of bytes NOT copied: nonzero -> -EFAULT.
	 *   Return the number of bytes copied. Ignore *off for now: every read
	 *   returns the whole buffer, like a sensor reading. */
	ret = 0;
	mutex_unlock(&buf_lock);
	return ret;
}

static ssize_t membuf_write(struct file *f, const char __user *ubuf, size_t len, loff_t *off)
{
	/* %TODO(P4a): lock, copy_from_user() up to MEMBUF_SIZE bytes into buf,
	 * set buf_len, bump generation, unlock, wake_up_interruptible(&buf_wq),
	 * and return len (or -EFAULT). */
	return -EINVAL;
}

static const struct file_operations membuf_fops = {
	.owner   = THIS_MODULE,
	.open    = membuf_open,
	.release = membuf_release,
	.read    = membuf_read,
	.write   = membuf_write,
};

static struct miscdevice membuf_misc = {
	.minor = MISC_DYNAMIC_MINOR,
	.name  = "membuf",          /* -> /dev/membuf */
	.fops  = &membuf_fops,
	.mode  = 0666,
};

static int __init membuf_init(void)
{
	int ret = misc_register(&membuf_misc);

	if (ret)
		return ret;
	timer_setup(&tick, tick_fn, 0);
	mod_timer(&tick, jiffies + HZ);
	return 0;
}

static void __exit membuf_exit(void)
{
	/* %TODO(P4b): the order matters. Which must go first, the timer or the
	 * device, and why? (Hint: what if the timer fires after misc_deregister?)
	 * Use timer_delete_sync() (older kernels: del_timer_sync()). */
	misc_deregister(&membuf_misc);
}

module_init(membuf_init);
module_exit(membuf_exit);
MODULE_LICENSE("GPL");
MODULE_AUTHOR("JC");
MODULE_DESCRIPTION("Phase 4 practice: blocking char device");

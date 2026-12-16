// SPDX-License-Identifier: GPL-2.0
/*
 * hello.c - Phase 4a, step 1: the smallest possible module.
 * Build and load on your PC / QEMU guest:
 *     make && sudo insmod hello.ko who=JC && sudo dmesg | tail && sudo rmmod hello
 */
#include <linux/module.h>
#include <linux/init.h>
#include <linux/printk.h>

static char *who = "world";
module_param(who, charp, 0444);         /* shows up in /sys/module/hello/parameters/who */
MODULE_PARM_DESC(who, "Who to greet");

/* __init: this function's memory is freed after loading. */
static int __init hello_init(void)
{
	/* %TODO(P4a): pr_info() a greeting that includes `who`.
	 * Then try returning -ENOMEM instead of 0 and see what insmod says. */
	return 0;
}

static void __exit hello_exit(void)
{
	/* %TODO(P4a): pr_info() a goodbye. */
}

module_init(hello_init);
module_exit(hello_exit);

MODULE_LICENSE("GPL");          /* without this, many kernel symbols are off-limits */
MODULE_AUTHOR("JC");
MODULE_DESCRIPTION("Phase 4a hello module");

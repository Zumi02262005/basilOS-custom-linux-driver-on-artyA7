# Out-of-tree build against the Buildroot kernel (for quick iteration;
# the Buildroot package in buildroot-external/package/mailbox-driver does the same).
#
#   make KDIR=<buildroot>/output/build/linux-6.12 \
#        CROSS_COMPILE=<buildroot>/output/host/bin/riscv32-buildroot-linux-gnu-
#   scp mailbox.ko root@<arty-ip>:/tmp && ssh root@<arty-ip> insmod /tmp/mailbox.ko
#
# %TODO(P4d): put your real paths in scripts/env.sh so you don't retype them.
KDIR          ?= $(HOME)/buildroot/output/build/linux-6.12
CROSS_COMPILE ?= riscv32-buildroot-linux-gnu-
ARCH          := riscv

all:
	$(MAKE) -C $(KDIR) M=$(CURDIR) ARCH=$(ARCH) CROSS_COMPILE=$(CROSS_COMPILE) modules
clean:
	$(MAKE) -C $(KDIR) M=$(CURDIR) ARCH=$(ARCH) clean

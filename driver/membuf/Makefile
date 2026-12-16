# Out-of-tree module build. On the PC: make. KDIR = the kernel build tree to build against.
obj-m := membuf.o

KDIR ?= /lib/modules/$(shell uname -r)/build

all:
	$(MAKE) -C $(KDIR) M=$(CURDIR) modules
clean:
	$(MAKE) -C $(KDIR) M=$(CURDIR) clean

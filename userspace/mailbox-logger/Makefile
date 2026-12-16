# Built by Buildroot (package/mailbox-logger), or by hand:
#   make CC=<buildroot>/output/host/bin/riscv32-buildroot-linux-gnu-gcc
# On the PC, for testing against a fake device: make && ./mailbox-logger -d /tmp/fake_mailbox -o /tmp/logs
CC      ?= gcc
CFLAGS  ?= -O2 -g
CFLAGS  += -Wall -Wextra -std=gnu11 -I../../common
COMMON  ?= ../../common

mailbox-logger: mailbox-logger.c $(COMMON)/mailbox_frame.h
	$(CC) $(CFLAGS) -I$(COMMON) -o $@ mailbox-logger.c $(LDFLAGS)

install: mailbox-logger
	install -D -m 0755 mailbox-logger $(DESTDIR)/usr/bin/mailbox-logger

clean:
	rm -f mailbox-logger
.PHONY: install clean

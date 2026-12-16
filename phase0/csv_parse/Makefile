# Phase 0 warm-up. `make` for the PC; `make CROSS_COMPILE=<prefix>-` for RISC-V.
CROSS_COMPILE ?=
CC      := $(CROSS_COMPILE)gcc
CFLAGS  ?= -O2 -g
CFLAGS  += -Wall -Wextra -std=c11

csv_parse: csv_parse.c ../../common/mailbox_frame.h
	$(CC) $(CFLAGS) -o $@ csv_parse.c

test: csv_parse
	./csv_parse --crc-test
	./csv_parse < sample.csv

clean:
	rm -f csv_parse

.PHONY: test clean

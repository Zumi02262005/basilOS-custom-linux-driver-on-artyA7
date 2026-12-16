/* SPDX-License-Identifier: GPL-2.0 OR MIT */
/*
 * mailbox_frame.h - the SPI frame the STM32 sends to the Arty mailbox.
 *
 * Shared by: stm32/ (builds frames), driver/mailbox/ (reads registers),
 * userspace/mailbox-logger/ (decodes frames). It is the single source of
 * truth; docs/ICD.md describes the same layout in words.
 *
 * PROPOSED layout, 12 bytes, multi-byte fields little-endian:
 *
 *   byte  0      sync        0xA5
 *   byte  1      seq         increments by 1 per frame, wraps at 255
 *   bytes 2..3   temp        int16,  0.01 degC   (2534 = 25.34 degC)
 *   bytes 4..5   humidity    uint16, 0.01 %RH
 *   bytes 6..9   pressure    uint32, Pa
 *   byte  10     flags       bit0 = sensor fault, others 0
 *   byte  11     crc8        CRC-8, poly 0x07, init 0x00, over bytes 0..10
 *
 * On the wire: one frame per chip-select assertion, SPI mode 0, MSB first,
 * byte 0 first.
 *
 * %TODO(P3): confirm or change this layout in docs/ICD.md BEFORE writing code
 *            against it (which sensors? which units? need a timestamp?).
 *            If you change MBX_FRAME_LEN, also change gateware/mailbox.py.
 */
#ifndef MAILBOX_FRAME_H
#define MAILBOX_FRAME_H

#ifdef __KERNEL__
#include <linux/types.h>
#else
#include <stdint.h>
#include <stddef.h>
#endif

#define MBX_FRAME_LEN   12
#define MBX_SYNC_BYTE   0xA5
#define MBX_CRC8_POLY   0x07
#define MBX_CRC8_INIT   0x00

/* Byte offsets inside a frame. Use these instead of magic numbers. */
#define MBX_OFF_SYNC      0
#define MBX_OFF_SEQ       1
#define MBX_OFF_TEMP      2
#define MBX_OFF_HUM       4
#define MBX_OFF_PRESS     6
#define MBX_OFF_FLAGS    10
#define MBX_OFF_CRC      11

#define MBX_FLAG_SENSOR_FAULT  (1u << 0)

/*
 * Decoded frame, for C code on either side. NOT used as an on-wire layout:
 * the compiler may add padding, and byte order differs between machines.
 * Always (de)serialise byte by byte with the offsets above.
 */
struct mbx_reading {
	uint8_t  seq;
	int16_t  temp_centi_c;
	uint16_t hum_centi_pct;
	uint32_t pressure_pa;
	uint8_t  flags;
};

/*
 * What one read() of /dev/mailbox returns: a kernel timestamp plus the
 * raw frame bytes. Fixed size, so userspace reads exactly sizeof() bytes.
 */
struct mbx_record {
	uint64_t timestamp_ns;          /* ktime_get_real_ns() at the IRQ */
	uint8_t  raw[MBX_FRAME_LEN];    /* bytes exactly as received */
	uint8_t  pad[4];                /* keep the size a multiple of 8 */
};

/*
 * crc8 over len bytes, MSB-first, poly MBX_CRC8_POLY, init MBX_CRC8_INIT,
 * no reflection, no final XOR (this is "CRC-8/SMBUS").
 * Check value: crc8("123456789", 9) == 0xF4.
 *
 * static inline so every user (STM32, logger, tests) gets the same code
 * from this one header.
 */
static inline uint8_t mbx_crc8(const uint8_t *data, size_t len)
{
	uint8_t crc = MBX_CRC8_INIT;

	/* %TODO(P3): implement the bitwise CRC-8 loop.
	 *   for each byte: crc ^= byte;
	 *     repeat 8 times: if the top bit of crc is set,
	 *       crc = (crc << 1) ^ poly, else crc <<= 1.
	 *   Remember crc is 8 bits: mask or cast after the shift.
	 * Test it against the check value above before using it anywhere. */
	(void)data;
	(void)len;

	return crc;
}

#endif /* MAILBOX_FRAME_H */

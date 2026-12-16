/* SPDX-License-Identifier: GPL-2.0 */
/*
 * mailbox_regs.h - register offsets of the SPI mailbox, relative to its base.
 *
 * The base address and IRQ come from the device tree, never from here.
 * These offsets come from build/jc_arty/csr.csv: subtract the mailbox's
 * csr_base from each mailbox_* register address.
 *
 * %TODO(P4c): after your first gateware build, verify every offset against
 *             csr.csv and update docs/ICD.md section 2 to match. The values
 *             below assume 32-bit CSRs (4 bytes apart) in the order mailbox.py
 *             declares them, followed by the EventManager registers.
 */
#ifndef MAILBOX_REGS_H
#define MAILBOX_REGS_H

#define MBX_REG_DATA0        0x00
#define MBX_REG_DATA1        0x04
#define MBX_REG_DATA2        0x08
#define MBX_REG_FRAMES       0x0C
#define MBX_REG_CRC_ERRORS   0x10
#define MBX_REG_CTRL         0x14
#define MBX_REG_EV_STATUS    0x18
#define MBX_REG_EV_PENDING   0x1C
#define MBX_REG_EV_ENABLE    0x20

#define MBX_CTRL_ENABLE      BIT(0)
#define MBX_EV_NEW_FRAME     BIT(0)

#endif

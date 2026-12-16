# basilOS: Interface Control Document (ICD)

Version: 0.1  ·  Date: %TODO

Every boundary between two parts of the system is defined here. Change this file first,
then the code. The code copies of each interface are listed under each section.

## 1. SPI link: STM32 -> Arty (Pmod JA)

Code copy: `common/mailbox_frame.h`, `gateware/jc_pmods.py`, `stm32/Core/Src/app_sender.c`

| Item | Value |
| --- | --- |
| Role | STM32 = master, mailbox = slave |
| Mode | SPI mode 0 (CPOL=0, CPHA=0), MSB first, 8-bit words |
| Clock | 1 MHz to start. %TODO: final rate after the stress test |
| Chip select | Active low, held low for one whole frame |
| Frame rate | %TODO Hz |
| Logic level | 3.3 V both sides, common ground |

### Pins
| Signal | Pmod JA pin | Arty FPGA pin | Nucleo pin (proposed) |
| --- | --- | --- | --- |
| CS_n | 1 | G13 | %TODO (e.g. PD14, Zio D10) |
| MOSI | 2 | B11 | %TODO (e.g. PA7 or PB5, Zio D11; see UM1974 solder bridges) |
| MISO | 3 | A11 | %TODO (e.g. PA6, Zio D12) |
| SCK | 4 | D12 | %TODO (e.g. PA5, Zio D13) |
| GND | 5 | - | GND |
| VCC | 6 | - | do NOT connect both boards' 3.3 V rails together |

%TODO: double-check the Arty pins against the Arty A7 reference manual Pmod table and
`litex_boards/platforms/digilent_arty.py` (`("pmoda", "G13 B11 A11 D12 D13 B18 A18 K16")`).

### Frame layout (12 bytes, little-endian fields)
| Byte | Field | Type | Unit / value |
| --- | --- | --- | --- |
| 0 | sync | u8 | 0xA5 |
| 1 | seq | u8 | +1 per frame, wraps |
| 2-3 | temp | s16 | 0.01 degC |
| 4-5 | humidity | u16 | 0.01 %RH |
| 6-9 | pressure | u32 | Pa |
| 10 | flags | u8 | bit0 sensor fault |
| 11 | crc8 | u8 | CRC-8/SMBUS (poly 0x07, init 0) over bytes 0..10 |

%TODO: confirm fields for your real sensors.

## 2. Mailbox registers (CPU side)

Code copy: `gateware/mailbox.py`, `driver/mailbox/mailbox_regs.h`

LiteX assigns addresses. After every gateware build, copy the real offsets from
`build/jc_arty/csr.csv` into this table and into `mailbox_regs.h`.

| Offset | Name | Access | Meaning |
| --- | --- | --- | --- |
| 0x00 | data0 | R | frame bytes 0..3 (byte 0 in bits 31:24) |
| 0x04 | data1 | R | frame bytes 4..7 |
| 0x08 | data2 | R | frame bytes 8..11 |
| 0x0C | frames | R | count of good frames since reset |
| 0x10 | crc_errors | R | count of frames with bad CRC or wrong length |
| 0x14 | ctrl | RW | bit0 = enable mailbox |
| 0x18 | ev_status | R | event raw status |
| 0x1C | ev_pending | RW1C | write 1 to clear "new frame" event |
| 0x20 | ev_enable | RW | bit0 = enable "new frame" interrupt |

Base address: %TODO from csr.csv (`csr_base,mailbox,...`). IRQ number: %TODO (`mailbox_interrupt` in csr.json constants).

## 3. Device tree node
Code copy: `devicetree/mailbox-overlay.dts`
- compatible = "jc,litex-mailbox"
- reg = <base size>, interrupts = <irq>

## 4. /dev/mailbox (driver -> userspace)
Code copy: `common/mailbox_frame.h` (`struct mbx_record`)
- read(): blocks until a new frame; returns exactly one `struct mbx_record` (24 bytes).
- O_NONBLOCK: returns -EAGAIN if nothing new. poll()/select() supported.
- Overrun: %TODO decide: keep newest or keep oldest when userspace is slow? How is it reported?

## 5. sysfs (driver -> userspace)
Under `/sys/bus/platform/devices/<addr>.mailbox/`:
| Attribute | Format |
| --- | --- |
| latest | `seq temp_centi_c hum_centi_pct pressure_pa flags\n` |
| frames | decimal count |
| crc_errors | decimal count |
| overruns | decimal count |

## 6. CSV file (logger)
Path: `/var/log/sensors/YYYY-MM-DD.csv`, one file per UTC day, header on first line:

    timestamp_iso,seq,temp_c,humidity_pct,pressure_pa,flags

%TODO: confirm columns and precision.

## 7. Network (logger -> PC)
- UDP, port %TODO (proposed 5005), one CSV line per datagram, same columns as the file.
- %TODO: later TCP or MQTT?

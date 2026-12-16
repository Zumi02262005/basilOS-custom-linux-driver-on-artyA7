# basilOS: test plan and results

Each test refers to SRS IDs. Record result, date and the commit hash you tested.

| Test | Verifies | Level | Procedure | Pass criterion | Result | Date | Commit |
| --- | --- | --- | --- | --- | --- | --- | --- |
| T-01 | SR-01 | System | Power on, load images, log in | basilOS banner and login prompt; `cat /etc/os-release` says basilOS | | | |
| T-02 | SR-03 | Unit (sim) | `gateware/sim/test_mailbox.py` | good frame latched, bad CRC counted, short frame counted | | | |
| T-03 | SR-02 | Unit (bench) | Logic analyser on JA | 12 bytes, CS framing, CRC correct, rate %TODO Hz | | | |
| T-04 | SR-03 | Integration | Read registers from LiteX BIOS (`mem_read`) with STM32 running | data regs change, frames count up | | | |
| T-05 | SR-04 | Integration | `cat /dev/mailbox \| hexdump -C` | one 24-byte record per frame | | | |
| T-06 | SR-05 | Integration | `cat /sys/.../latest frames crc_errors` | values match the STM32 | | | |
| T-07 | SR-10 | Stress | STM32 at 100 Hz, 10 min, logger running | frames == STM32 sent count, or loss explained | | | |
| T-08 | %TODO | | | | | | |

## Unit tests that run without hardware
- `common/` CRC: check value `crc8("123456789") == 0xF4` (`phase0/csv_parse` has a test hook)
- Gateware: `gateware/sim/test_mailbox.py`
- Logger: run it against a FIFO fed by `userspace/host/fake_mailbox.py`

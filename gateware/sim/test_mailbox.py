#
# test_mailbox.py - simulate the mailbox before it goes anywhere near Vivado (Phase 4c).
#
# Run in the build host's LiteX Python env:
#     cd gateware && python3 sim/test_mailbox.py
# Writes mailbox.vcd; open it in Surfer or GTKWave.
#
# What it checks (docs/TEST_PLAN.md T-02):
#   1. a good frame is latched into data0..2, frames == 1, event pending
#   2. a frame with a bad CRC is rejected, crc_errors == 1
#   3. a short frame (11 bytes) is rejected, crc_errors == 2

import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

from migen import *
from litex.gen.sim import run_simulation   # %TODO: if this import fails on your LiteX version, use `from migen.sim import run_simulation`

from mailbox import SPIMailbox, FRAME_LEN


def crc8(data, poly=0x07):
    """Reference CRC-8 in Python, same as mbx_crc8() in common/mailbox_frame.h."""
    crc = 0
    # %TODO(P4c): same algorithm as the C version. Check: crc8(b"123456789") == 0xF4
    return crc


def make_frame(seq, temp=2534, hum=6120, press=100912, flags=0, corrupt=False):
    body = bytes([0xA5, seq & 0xFF]) \
        + temp.to_bytes(2, "little", signed=True) \
        + hum.to_bytes(2, "little") \
        + press.to_bytes(4, "little") \
        + bytes([flags])
    crc = crc8(body) ^ (0xFF if corrupt else 0)
    return body + bytes([crc])


class Pads:
    def __init__(self):
        self.clk  = Signal()
        self.cs_n = Signal(reset=1)
        self.mosi = Signal()
        self.miso = Signal()


SCK_HALF = 10   # sys-clock cycles per half SCK period (sys/SCK = 20, like 100 MHz / 5 MHz)


def spi_send(pads, data):
    """Generator: act as the STM32, SPI mode 0, MSB first, one CS per call."""
    # %TODO(P4c): bit-bang one transfer.
    #   yield pads.cs_n.eq(0); wait a few cycles (a bare `yield` waits one cycle)
    #   for each byte, for each bit from bit 7 down to 0:
    #       set mosi, wait SCK_HALF cycles, clk=1, wait SCK_HALF, clk=0
    #   wait a few cycles, cs_n=1, then wait ~10 cycles so the core sees CS high.
    yield


def testbench(dut, pads):
    good = make_frame(seq=1)

    yield from spi_send(pads, good)
    # %TODO(P4c): read the CSRs and assert:
    #   (yield dut.frames.status) == 1
    #   (yield dut.data0.status)  == int.from_bytes(good[0:4], "big")
    #   ... data1, data2, and that the event is pending:
    #   (yield dut.ev.new_frame.pending) == 1   (check the attribute name in csr_eventmanager.py)

    yield from spi_send(pads, make_frame(seq=2, corrupt=True))
    # %TODO(P4c): assert crc_errors == 1 and frames still == 1

    yield from spi_send(pads, make_frame(seq=3)[:FRAME_LEN - 1])
    # %TODO(P4c): assert crc_errors == 2

    print("mailbox sim: done (assertions are only as good as the TODOs above)")


if __name__ == "__main__":
    pads = Pads()
    dut  = SPIMailbox(pads)
    run_simulation(dut, testbench(dut, pads), vcd_name="mailbox.vcd")

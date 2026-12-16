# cocotb test for spi_mailbox.sv (Phase 6). Run: make
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, ClockCycles, Timer

FRAME_LEN = 12


def crc8(data, poly=0x07):
    crc = 0
    # %TODO(P6): reuse your CRC from gateware/sim/test_mailbox.py (or import it)
    return crc


def make_frame(seq, corrupt=False):
    body = bytes([0xA5, seq & 0xFF]) + (2534).to_bytes(2, "little", signed=True) \
        + (6120).to_bytes(2, "little") + (100912).to_bytes(4, "little") + bytes([0])
    return body + bytes([crc8(body) ^ (0xFF if corrupt else 0)])


async def spi_send(dut, data, half_ns=100):
    """Act as the STM32: SPI mode 0, MSB first. half_ns=100 -> 5 MHz SCK."""
    # %TODO(P6): drive dut.spi_cs_n, dut.spi_mosi, dut.spi_sck with Timer(half_ns, "ns")
    #   waits. Note these are asynchronous to dut.clk on purpose.
    await Timer(1, "ns")


@cocotb.test()
async def good_bad_short(dut):
    cocotb.start_soon(Clock(dut.clk, 10, "ns").start())   # 100 MHz
    dut.spi_cs_n.value = 1
    dut.spi_sck.value = 0
    dut.spi_mosi.value = 0
    dut.enable.value = 1
    dut.rst.value = 1
    await ClockCycles(dut.clk, 5)
    dut.rst.value = 0

    good = make_frame(1)
    await spi_send(dut, good)
    await ClockCycles(dut.clk, 10)
    # %TODO(P6): assert dut.frames.value == 1 and data0/1/2 match `good`

    await spi_send(dut, make_frame(2, corrupt=True))
    await ClockCycles(dut.clk, 10)
    # %TODO(P6): assert dut.crc_errors.value == 1

    await spi_send(dut, make_frame(3)[:FRAME_LEN - 1])
    await ClockCycles(dut.clk, 10)
    # %TODO(P6): assert dut.crc_errors.value == 2

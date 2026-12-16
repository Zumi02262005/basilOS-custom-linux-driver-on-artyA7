#
# mailbox.py - SPI "mailbox" peripheral for the LiteX SoC (Phase 4c).
#
# The STM32 (SPI master) sends one MBX_FRAME_LEN-byte frame per chip-select.
# This core:
#   1. receives it with LiteX's SPISlave (which oversamples SCK/CS/MOSI in the
#      sys clock through MultiReg synchronisers, so there is no separate SCK
#      clock domain to cross; the sys clock must be well above 4x SCK),
#   2. checks length and CRC-8,
#   3. latches a good frame into data0..data2 and counts it, or counts an error,
#   4. pulses the "new_frame" event, which raises the CPU interrupt.
#
# Register map (docs/ICD.md section 2; real offsets come from csr.csv):
#   data0, data1, data2 (R), frames (R), crc_errors (R), ctrl (RW),
#   ev_status / ev_pending / ev_enable (from the EventManager).

from migen import *

from litex.gen import *
from litex.soc.interconnect.csr import CSRStatus, CSRStorage, CSRField, AutoCSR
from litex.soc.interconnect.csr_eventmanager import EventManager, EventSourcePulse
from litex.soc.cores.spi.spi_slave import SPISlave

FRAME_LEN  = 12               # bytes; must match MBX_FRAME_LEN in common/mailbox_frame.h
FRAME_BITS = FRAME_LEN * 8
CRC8_POLY  = 0x07             # x^8 + x^2 + x + 1, init 0x00 (CRC-8/SMBUS)


def crc8_comb(bits):
    """Return a Migen expression for CRC-8 (poly 0x07, init 0) over `bits`.

    `bits` is a Python list of 1-bit Migen values, first-transmitted bit first
    (i.e. byte 0's MSB first). Python runs this loop at *build* time, so the
    result is a big XOR network in hardware, not a loop.
    """
    crc = [Constant(0, 1) for _ in range(8)]   # crc[0] is the LSB
    for b in bits:
        # %TODO(P4c): one step of the bit-serial CRC, MSB-first, written as list
        #   updates on `crc` (8 single-bit expressions):
        #     fb = crc[7] ^ b
        #     shift left by one (new crc[i] = old crc[i-1], new crc[0] = 0)
        #     then XOR fb into every bit position that is 1 in CRC8_POLY.
        #   Build the new list from the old one; don't update in place.
        #   Check your Python version of this against mbx_crc8() in C on the
        #   same frame before trusting the hardware one.
        pass
    return Cat(*crc)


class SPIMailbox(LiteXModule):
    def __init__(self, pads):
        # SPI slave. NOTE the naming in spi_slave.py: `self.spi.mosi` is the
        # data *received* on MOSI (shifted in, newest bit at bit 0), and
        # `self.spi.miso` is what we would send back. After a whole frame,
        # byte 0 sits in the top 8 bits of spi.mosi.
        self.spi = SPISlave(pads, data_width=FRAME_BITS)

        # CSRs (the order here sets the order of addresses in csr.csv) ------------------------
        self.data0      = CSRStatus(32, description="Frame bytes 0..3 (byte 0 in bits 31:24).")
        self.data1      = CSRStatus(32, description="Frame bytes 4..7.")
        self.data2      = CSRStatus(32, description="Frame bytes 8..11.")
        self.frames     = CSRStatus(32, description="Good frames received since reset.")
        self.crc_errors = CSRStatus(32, description="Frames rejected: bad CRC, bad sync or wrong length.")
        self.ctrl       = CSRStorage(fields=[
            CSRField("enable", size=1, reset=1, description="1 = accept frames."),
        ])

        # Interrupt ---------------------------------------------------------------------------
        self.ev = EventManager()
        self.ev.new_frame = EventSourcePulse(description="A good frame was latched.")
        self.ev.finalize()

        # # #

        frame     = self.spi.mosi                    # FRAME_BITS wide, valid when spi.irq pulses
        end       = self.spi.irq                     # 1-cycle pulse when CS goes high
        len_ok    = Signal()
        sync_ok   = Signal()
        crc_ok    = Signal()
        enable    = self.ctrl.fields.enable

        # %TODO(P4c): len_ok  = the transfer was exactly FRAME_BITS bits (spi.length).
        # %TODO(P4c): sync_ok = byte 0 (frame[FRAME_BITS-8:FRAME_BITS]) == 0xA5.
        # %TODO(P4c): crc_ok  = crc8_comb() over the first 88 transmitted bits equals
        #             the last byte. Mind the bit order: the first-transmitted bit is
        #             frame[FRAME_BITS-1], so build the list from the top down.
        #   Write them as self.comb += [...]. If timing fails at 100 MHz, register
        #   crc_ok one cycle later (and delay `end` to match).

        # %TODO(P4c): on `end & enable`:
        #     if len_ok & sync_ok & crc_ok:
        #         latch frame into data0/1/2 (.status), increment frames,
        #         and pulse self.ev.new_frame.trigger for one cycle;
        #     else:
        #         increment crc_errors.
        #   Use self.sync += If(...).Elif(...) for registers and
        #   self.comb for the one-cycle trigger.

        self.comb += self.spi.loopback.eq(0)   # MISO unused for now (sends zeros)

#
# jc_pmods.py - pin extensions for JC's Arty A7 build.
#
#   JA      -> SPI link from the STM32 (mailbox)          (Pmod pins 1-4)
#   JB + JC -> Pmod VGA (two adjacent ports)
#   JD      -> Pmod MicroSD (already added by linux-on-litex-vexriscv's make.py)
#
# LiteX lets you name a pin as "<connector>:<index>", where index 0..7 are the
# Pmod's signal pins 1,2,3,4,7,8,9,10 (pins 5/11 are GND, 6/12 are VCC).
# The Arty's connectors are defined in litex_boards/platforms/digilent_arty.py:
#   ("pmoda", "G13 B11 A11 D12 D13 B18 A18 K16") ...
#
# Keep docs/ICD.md section 1 in sync with this file.

from litex.build.generic_platform import Pins, Subsignal, IOStandard, Misc

# SPI mailbox on Pmod JA (worked example: this one is filled in) ---------------------------------
#
# Pmod Type 2A (SPI) order: pin 1 CS, pin 2 MOSI, pin 3 MISO, pin 4 SCK.
# The FPGA is the SPI *slave*, so all four are named from the slave's view.

mailbox_spi_pmod_io = [
    ("mailbox_spi", 0,
        Subsignal("cs_n", Pins("pmoda:0")),   # JA1
        Subsignal("mosi", Pins("pmoda:1")),   # JA2
        Subsignal("miso", Pins("pmoda:2")),   # JA3
        Subsignal("clk",  Pins("pmoda:3")),   # JA4
        Misc("PULLUP True"),                  # idle-high CS if the STM32 is unplugged
        IOStandard("LVCMOS33"),
    ),
]

# Pmod VGA on JB + JC -----------------------------------------------------------------------------
#
# VideoVGAPHY wants a resource named "vga" with subsignals hsync_n, vsync_n, r, g, b.
# Look at how digilent_nexys4ddr.py declares its "vga" resource and copy the shape.
# Bit order: in Pins("a b c d"), the FIRST pin is bit 0 (LSB).

vga_pmod_io = [
    ("vga", 0,
        # %TODO(P5a): fill in the five subsignals from the Pmod VGA reference manual
        #   (https://digilent.com/reference/pmod/pmodvga/reference-manual).
        #   The Pmod VGA's first header carries red and blue, the second carries
        #   green, HSYNC and VSYNC. Decide which of JB/JC is "first" by how the
        #   module physically plugs in, then write e.g.
        #     Subsignal("r", Pins("pmodb:0 pmodb:1 pmodb:2 pmodb:3")),
        #   Check: R0 must be the LSB. Check: sync pins are active low (hence "_n").
        IOStandard("LVCMOS33"),
    ),
]

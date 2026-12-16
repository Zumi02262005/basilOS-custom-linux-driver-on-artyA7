#
# jc_arty_target.py - JC's SoC: the reference Arty A7 SoC + Pmod VGA video + SPI mailbox.
#
# Used by linux-on-litex-vexriscv's make.py through a Board class (see
# upstream_patches.md). Keep the upstream repos unmodified except for those
# two small patches, so you can `git pull` them later.

from migen import *
from litex.gen import *
from litex.soc.cores.video import VideoVGAPHY

from litex_boards.targets import digilent_arty

from jc_pmods import vga_pmod_io, mailbox_spi_pmod_io
from mailbox import SPIMailbox


class JCArtySoC(digilent_arty.BaseSoC):
    def __init__(self, variant="a7-100",
        with_video_terminal    = False,
        with_video_framebuffer = False,
        with_mailbox           = True,
        **kwargs):
        digilent_arty.BaseSoC.__init__(self, variant=variant, **kwargs)
        platform = self.platform

        # Video (Pmod VGA on JB + JC) ---------------------------------------------------------
        if with_video_terminal or with_video_framebuffer:
            platform.add_extension(vga_pmod_io)
            # %TODO(P5a): add a 40 MHz "vga" clock domain for 800x600@60Hz.
            #   The Arty CRG keeps its PLL at self.crg.pll; it uses 5 of the
            #   7-series PLL's 6 outputs, so one is free. Pattern (from
            #   digilent_nexys4ddr.py's _CRG):
            #     self.crg.cd_vga = ClockDomain()
            #     self.crg.pll.create_clkout(self.crg.cd_vga, 40e6)
            #   Then check Vivado's timing report and the PLL's VCO choice.
            # %TODO(P5a): create the PHY and the terminal / framebuffer:
            #     self.videophy = VideoVGAPHY(platform.request("vga"), clock_domain="vga")
            #     if with_video_terminal:    self.add_video_terminal(phy=..., timings="800x600@60Hz", clock_domain="vga")
            #     if with_video_framebuffer: self.add_video_framebuffer(phy=..., timings="800x600@60Hz", clock_domain="vga")
            #   Get the video terminal (BIOS on screen) working before the framebuffer.
            pass

        # SPI mailbox (Pmod JA) ---------------------------------------------------------------
        if with_mailbox:
            platform.add_extension(mailbox_spi_pmod_io)
            self.mailbox = SPIMailbox(platform.request("mailbox_spi"))
            # %TODO(P4c): connect the mailbox interrupt to the CPU's interrupt
            #   controller. LiteX does this by name: self.irq.add("<submodule name>", ...).
            #   Look at how digilent_arty.py adds "can0", then check that
            #   build/jc_arty/csr.json has a "mailbox_interrupt" constant.

            # SPI pins come in asynchronously from the STM32; tell Vivado not to
            # time them against the sys clock. %TODO(P4c): look up
            # platform.add_false_path_constraints / set_false_path and decide
            # whether it is needed here (the MultiReg synchronisers already handle CDC).

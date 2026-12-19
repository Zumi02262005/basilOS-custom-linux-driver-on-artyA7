# Windows side

The laptop dual-boots. Everything runs on the Linux boot (Ubuntu 24.04) except Vivado,
which only works on the Windows boot. So one bitstream build crosses the boots once:

    Linux:    scripts/build_gateware.sh      make.py writes the Vivado project into $HANDOFF_DIR/<board>
    Windows:  build_bitstream.bat            (in that folder) Vivado builds <board>.bit there
    Linux:    scripts/import_bitstream.sh    brings the .bit and timing reports back
              scripts/program_fpga.sh        openFPGALoader loads it over JTAG, no Windows needed

`$HANDOFF_DIR` is a folder both boots can see; see docs/PHASE1.md step 2 for the options
and the Fast Startup trap.

Files here:

| File | What |
| --- | --- |
| build_bitstream.bat | Template. export_gateware.sh fills in the board name and copies it into the handoff folder. Set VIVADO in it once. |
| program_fpga.tcl | Fallback: program the Arty from Windows Vivado (`vivado -mode batch -source program_fpga.tcl -tclargs arty.bit`). Normally program_fpga.sh does it from Linux. |

Install: Vivado ML Standard (free). In the installer pick only Artix-7 under 7 Series
devices to keep it near 30 GB, and include the cable drivers so the Arty's JTAG shows up.

Serial console from Windows (only if you ever need it there): the Arty appears as two COM
ports; the higher-numbered one is usually the UART. PuTTY at 115200 8N1.

#!/usr/bin/env bash
# program_fpga.sh - load a bitstream into the FPGA's SRAM over JTAG (lost at power-off).
#
#   scripts/program_fpga.sh                 # this SoC's .bit (after import_bitstream.sh)
#   scripts/program_fpga.sh some/other.bit  # e.g. the prebuilt one
#
# Runs on the Linux boot with openFPGALoader, so you don't need to reboot into Windows
# just to load a bitstream. (Fallbacks: ./make.py ... --load uses OpenOCD; on Windows,
# program_fpga.tcl is in the handoff folder: vivado -mode batch -source program_fpga.tcl -tclargs <bit>.)
set -euo pipefail
source "$(dirname "$0")/env.sh"
BIT="${1:-$LOL_DIR/build/$BOARD/gateware/$BOARD.bit}"
[ -f "$BIT" ] || { echo "no $BIT (run import_bitstream.sh, or pass a .bit)"; exit 1; }

openFPGALoader -b "$OFL_BOARD" "$BIT"
echo "Loaded $BIT. Now: scripts/load_serial.sh  (press the Arty's PROG/RESET if the BIOS already timed out)"
# %TODO(P5c): to keep the bitstream across power cycles, write it to the SPI flash
#   (openFPGALoader -b "$OFL_BOARD" -f <bit>). Read what that overwrites first.

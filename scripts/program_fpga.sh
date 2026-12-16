#!/usr/bin/env bash
# program_fpga.sh - load the bitstream into the FPGA's SRAM (lost at power-off).
set -euo pipefail
source "$(dirname "$0")/env.sh"
BIT="${1:-$LOL_DIR/build/$BOARD/gateware/$BOARD.bit}"

# Default: the Arty stays plugged into Windows and Windows Vivado programs it.
WIN_DIR_W="$(wslpath -w "$WIN_BUILD_DIR/$BOARD")"
cp "$REPO/windows/program_fpga.tcl" "$WIN_BUILD_DIR/$BOARD/"
cmd.exe /c "cd /d $WIN_DIR_W && $VIVADO_WIN_BAT -mode batch -source program_fpga.tcl -tclargs $BOARD.bit"
# Alternatives: Vivado Hardware Manager GUI (Open Target > Auto Connect > Program Device),
# or openFPGALoader -b arty "$BIT" (macOS/Linux, or WSL after usbipd attach).
# %TODO(P5c): to keep the bitstream across power cycles, write it to the SPI flash
#   (openFPGALoader -b arty -f <bit>). Read what that overwrites first.

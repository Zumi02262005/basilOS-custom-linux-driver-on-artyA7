#!/usr/bin/env bash
# build_gateware.sh - Linux half of a bitstream build (dual boot: Vivado is on Windows).
#
#   1. make.py WITHOUT --build: LiteX writes the Verilog, the BIOS, csr.json/csr.csv,
#      the .dts/.dtb, images/boot.json, the Buildroot defconfig and the Vivado .tcl,
#      but does not call Vivado.
#   2. export_gateware.sh copies that project into $HANDOFF_DIR/<board>, fixes the
#      absolute Linux paths in the .tcl, and drops build_bitstream.bat next to it.
#   3. You reboot into Windows and double-click build_bitstream.bat (10 to 25 minutes).
#   4. You reboot into Linux and run scripts/import_bitstream.sh, then program_fpga.sh.
#
# Extra arguments go to make.py, e.g.  scripts/build_gateware.sh --cpu-count=1
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/env.sh"
litex_venv

cd "$LOL_DIR"
# make.py also rewrites images/boot.json and images/rv32.dtb for THIS SoC. If you are still
# booting the prebuilt bitstream, keep a copy of its .dtb (scripts/use_prebuilt.sh does).
# %TODO(P4c): once the mailbox exists, add
#   --fdtoverlays="$REPO/devicetree/mailbox-overlay.dts"
# and check build/$BOARD/*.dtb contains the mailbox node (dtc -I dtb -O dts ... | grep mailbox).
./make.py --board="$BOARD" --variant="$VARIANT" "$@"      # no --build: Vivado is on Windows

"$HERE/export_gateware.sh"

echo
echo "Generated in $LOL_DIR/build/$BOARD/ :"
ls -1 "build/$BOARD"/csr.json "build/$BOARD"/csr.csv "build/$BOARD"/*.dts 2>/dev/null || true
grep -qi mailbox "build/$BOARD/csr.csv" 2>/dev/null \
	&& echo "Reminder: copy the mailbox lines from csr.csv into driver/mailbox/mailbox_regs.h and docs/ICD.md"
cat <<MSG

Next:
  1. Reboot into Windows.
  2. Open the handoff folder and double-click build_bitstream.bat
     (or run it from a terminal to watch the log).
  3. Reboot into Linux and run:  scripts/import_bitstream.sh && scripts/program_fpga.sh
MSG

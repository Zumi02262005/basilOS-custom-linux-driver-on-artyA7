#!/usr/bin/env bash
# build_gateware.sh - generate the SoC in WSL, then build the bitstream with WINDOWS Vivado.
#
#   1. make.py WITHOUT --build: LiteX writes the Verilog, the BIOS, csr.json/csr.csv,
#      the .dts/.dtb, the Buildroot defconfig and the Vivado .tcl, but does not call Vivado.
#   2. export_to_windows.sh gateware: copies that project to C:\arty_build\<board> and
#      rewrites the Linux paths in the .tcl so Windows Vivado can open every file.
#   3. Vivado (Windows) runs the .tcl in batch mode, called from WSL through cmd.exe.
#   4. The .bit is copied back next to the other outputs.
set -euo pipefail
HERE="$(dirname "$0")"
source "$HERE/env.sh"
source "$HOME/litex-venv/bin/activate"

cd "$LOL_DIR"
# %TODO(P4c): once the mailbox exists, add
#   --fdtoverlays="$REPO/devicetree/mailbox-overlay.dts"
# and check build/$BOARD/*.dtb contains the mailbox node (dtc -I dtb -O dts ... | grep mailbox).
./make.py --board="$BOARD" --variant="$VARIANT" "$@"      # no --build: Vivado is on Windows

"$HERE/export_to_windows.sh" gateware

WIN_DIR_W="$(wslpath -w "$WIN_BUILD_DIR/$BOARD")"
echo "Running Windows Vivado in $WIN_DIR_W (10 to 25 minutes)..."
cmd.exe /c "cd /d $WIN_DIR_W && $VIVADO_WIN_BAT -mode batch -source $BOARD.tcl" \
    | tee "$WIN_BUILD_DIR/$BOARD/vivado_wsl.log"
cp "$WIN_BUILD_DIR/$BOARD/$BOARD.bit" "build/$BOARD/gateware/"
# %TODO(P1): open $BOARD_timing.rpt (in the Windows folder) and check that WNS >= 0.
#   A bitstream that misses timing can boot "sometimes", which is the worst kind of bug.

echo
echo "Outputs in $LOL_DIR/build/$BOARD/ :"
ls -1 "build/$BOARD"/gateware/*.bit "build/$BOARD"/csr.json "build/$BOARD"/*.dtb 2>/dev/null || true
echo "Reminder: copy the mailbox lines from csr.csv into driver/mailbox/mailbox_regs.h and docs/ICD.md"
grep -i mailbox "build/$BOARD/csr.csv" || echo "(no mailbox registers yet)"

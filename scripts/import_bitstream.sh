#!/usr/bin/env bash
# import_bitstream.sh - after the Windows build: bring the .bit and the reports back from
# $HANDOFF_DIR/<board> into linux-on-litex-vexriscv's build folder, next to csr.json
# and the .dtb they belong with.
set -euo pipefail
source "$(dirname "$0")/env.sh"

SRC="$HANDOFF_DIR/$BOARD"
DST="$LOL_DIR/build/$BOARD/gateware"
BIT="$SRC/$BOARD.bit"

[ -f "$BIT" ] || { echo "no $BIT: did build_bitstream.bat finish on Windows? (see $SRC/vivado_windows.log)"; exit 1; }
# A .bit older than the last export belongs to an older SoC, whose csr.json/.dtb no longer match.
if [ "$SRC/exported_at.txt" -nt "$BIT" ]; then
	echo "ERROR: $BIT is older than the last export: rebuild it on Windows first"; exit 1
fi

mkdir -p "$DST"
cp "$BIT" "$DST/"
cp "$SRC"/*.rpt "$DST/" 2>/dev/null || true
[ -f "$SRC/vivado_windows.log" ] && cp "$SRC/vivado_windows.log" "$DST/"
echo "Copied $(basename "$BIT") and $(ls "$SRC"/*.rpt 2>/dev/null | wc -l) reports to $DST"

# %TODO(P1): check timing before you trust this bitstream. Open $DST/${BOARD}_timing.rpt,
#   find "Design Timing Summary", and make this script exit 1 if WNS (worst negative slack)
#   is below 0. A bitstream that misses timing can boot "sometimes", the worst kind of bug.
#   Hint: grep -A6 'Design Timing Summary' ... | awk on the line under the "WNS(ns)" header.

RPT="$DST/${BOARD}_timing.rpt"
[ -f "$RPT" ] || { echo "no timing report: $RPT"; exit 1; }
WNS=$(grep -m1 -A2 'WNS(ns)' "$RPT" | tail -n1 | awk '{print $1}')
[[ "$WNS" =~ ^-?[0-9]+(\.[0-9]+)?$ ]] || { echo "ERROR: couldn't read WNS from $RPT (got '$WNS')"; exit 1; }
echo "Timing: WNS = $WNS ns"
if (( $(echo "$WNS < 0" | bc -l) )); then
    echo "ERROR: timing failed (WNS < 0). Don't use this bitstream."
    exit 1
fi

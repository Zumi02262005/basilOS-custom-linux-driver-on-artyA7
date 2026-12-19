#!/usr/bin/env bash
# export_gateware.sh - copy the Vivado project LiteX generated into $HANDOFF_DIR/<board>,
# where the Windows boot can build it. build_gateware.sh calls this; you rarely need to.
#
# Why: LiteX writes ABSOLUTE Linux paths (/home/...) into <board>.tcl for the Verilog
# it did not generate itself (the VexRiscv cluster, its RAM). Windows Vivado can't open
# those, so each one is copied into sources/ and the .tcl is rewritten to relative paths.
# Everything else LiteX writes (top .v, .xdc, .init memory files) is already relative.
set -euo pipefail
source "$(dirname "$0")/env.sh"

SRC="$LOL_DIR/build/$BOARD/gateware"
DST="$HANDOFF_DIR/$BOARD"
TCL="$DST/$BOARD.tcl"
[ -f "$SRC/$BOARD.tcl" ] || { echo "no $SRC/$BOARD.tcl: run make.py first"; exit 1; }
[ -d "$HANDOFF_DIR" ] || { echo "HANDOFF_DIR=$HANDOFF_DIR not found: mount it or mkdir -p it (docs/PHASE1.md)"; exit 1; }

rm -rf "$DST" && mkdir -p "$DST/sources"
find "$SRC" -maxdepth 1 -type f ! -name '*.bit' -exec cp {} "$DST/" \;

# Every {/absolute/path} in the .tcl: copy the file, point the .tcl at the copy.
grep -oE '\{/[^}]+\}' "$TCL" | tr -d '{}' | sort -u | while read -r f; do
	if [[ "$f" == "$SRC"/* ]]; then
		new="${f#"$SRC"/}"                       # already copied with the folder
	else
		[ -e "$DST/sources/$(basename "$f")" ] && { echo "ERROR: two sources named $(basename "$f")"; exit 1; }
		cp "$f" "$DST/sources/"
		new="sources/$(basename "$f")"
	fi
	sed -i "s#{$f}#{$new}#g" "$TCL"
done

if grep -n '{/' "$TCL"; then
	echo "ERROR: absolute Linux paths are still in $TCL (listed above)"; exit 1
fi

# The Windows-side build script, with the board name filled in, plus the JTAG fallback.
sed "s/@BOARD@/$BOARD/g" "$REPO/windows/build_bitstream.bat" > "$DST/build_bitstream.bat"
cp "$REPO/windows/program_fpga.tcl" "$DST/"
# Stamp so import_bitstream.sh can tell a fresh .bit from a stale one.
date -u +%Y-%m-%dT%H:%M:%SZ > "$DST/exported_at.txt"
git -C "$REPO" rev-parse --short HEAD > "$DST/repo_commit.txt" 2>/dev/null || true

echo "Vivado project ready in $DST ($(du -sh "$DST" | cut -f1))"

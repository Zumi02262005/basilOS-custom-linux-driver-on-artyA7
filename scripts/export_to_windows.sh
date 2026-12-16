#!/usr/bin/env bash
# export_to_windows.sh - copy build outputs from WSL to a Windows folder.
#
#   export_to_windows.sh gateware   Vivado project -> C:\arty_build\<board>, Linux paths fixed
#   export_to_windows.sh images     boot.json + Linux images -> C:\arty_build\images (for litex_term on Windows)
#
# Why: LiteX writes ABSOLUTE Linux paths (/home/...) into <board>.tcl for the Verilog
# it did not generate itself (the VexRiscv cluster, its RAM). Windows Vivado can't open
# those, so each one is copied into sources\ and the .tcl is rewritten to relative paths.
# Everything else LiteX writes (top .v, .xdc, .init memory files) is already relative.
set -euo pipefail
source "$(dirname "$0")/env.sh"

case "${1:-}" in
gateware)
	SRC="$LOL_DIR/build/$BOARD/gateware"
	DST="$WIN_BUILD_DIR/$BOARD"
	TCL="$DST/$BOARD.tcl"
	[ -f "$SRC/$BOARD.tcl" ] || { echo "no $SRC/$BOARD.tcl: run make.py first"; exit 1; }

	rm -rf "$DST" && mkdir -p "$DST/sources"
	find "$SRC" -maxdepth 1 -type f -exec cp {} "$DST/" \;

	# Every {/absolute/path} in the .tcl: copy the file, point the .tcl at the copy.
	grep -oE '\{/[^}]+\}' "$TCL" | tr -d '{}' | sort -u | while read -r f; do
		if [[ "$f" == "$SRC"/* ]]; then
			new="${f#"$SRC"/}"                       # already copied with the folder
		else
			cp "$f" "$DST/sources/"
			new="sources/$(basename "$f")"
		fi
		sed -i "s#{$f}#{$new}#g" "$TCL"
	done

	if grep -n '{/' "$TCL"; then
		echo "ERROR: absolute Linux paths are still in $TCL (listed above)"; exit 1
	fi
	echo "Vivado project ready in $(wslpath -w "$DST")"
	;;
images)
	DST="$WIN_BUILD_DIR/images"
	mkdir -p "$DST"
	# %TODO(P1): copy boot.json and every file it names (Image, rootfs.cpio, opensbi.bin,
	#   the .dtb) from $LOL_DIR/images/ to $DST. Read boot.json first: the paths in it
	#   are relative to the folder litex_term runs in, so keep the same layout.
	echo "not written yet: see the %TODO in $0"; exit 1
	;;
*)
	echo "usage: $0 gateware|images"; exit 1 ;;
esac

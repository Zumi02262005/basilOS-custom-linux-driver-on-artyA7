#!/usr/bin/env bash
# use_prebuilt.sh - Phase 1, step 1: boot the PREBUILT files before building anything.
#
#   scripts/use_prebuilt.sh <linux-images.zip|dir> <board.dtb>
#
# Get both from issue #164 of litex-hub/linux-on-litex-vexriscv (linked in the README):
#   - the Linux images archive (Image, rootfs.cpio.gz, opensbi.bin)
#   - the Arty A7-100T board archive (a .bit and the .dtb that matches it)
# The README warns: the .dtb must come from the SAME archive as the bitstream, or Linux
# sees the wrong RAM size or misses peripherals.
#
# This puts the images in $LOL_DIR/images/ (where boot.json looks), installs the .dtb as
# images/rv32.dtb, and keeps a copy in images/prebuilt/ because make.py overwrites
# rv32.dtb and boot.json every time it runs.
set -euo pipefail
source "$(dirname "$0")/env.sh"
IMAGES="${1:?usage: use_prebuilt.sh <linux-images.zip|dir> <board.dtb>}"
DTB="${2:?usage: use_prebuilt.sh <linux-images.zip|dir> <board.dtb>}"
OUT="$LOL_DIR/images"
mkdir -p "$OUT/prebuilt"

if [ -d "$IMAGES" ]; then
	cp -v "$IMAGES"/* "$OUT/prebuilt/"
else
	unzip -o -j "$IMAGES" -d "$OUT/prebuilt/"          # -j: drop folders inside the zip
fi
cp -v "$DTB" "$OUT/prebuilt/rv32.dtb"

# Copy into images/ and make boot.json the reference one for an initramfs in RAM.
cp "$OUT/prebuilt/"* "$OUT/"
cp "$OUT/boot_ram0.json" "$OUT/boot.json"

# Check every file boot.json names is there (keys are file names, values RAM addresses).
echo "boot.json wants:"
missing=0
for f in $(grep -oE '"[^"]+"[[:space:]]*:' "$OUT/boot.json" | sed -E 's/^"([^"]+)".*/\1/'); do
	case "$f" in bootargs|addr|r1|r2|r3) continue ;; esac
	if [ -f "$OUT/$f" ]; then printf '  %-16s %s\n' "$f" "$(du -h "$OUT/$f" | cut -f1)"
	else printf '  %-16s MISSING\n' "$f"; missing=1; fi
done
[ "$missing" = 0 ] || { echo "Fix the missing files (a name differs in the archive?) before booting."; exit 1; }

echo
echo "Ready. Next: scripts/program_fpga.sh <prebuilt .bit> && scripts/load_serial.sh"
echo "To go back to these files after a make.py run: cp $OUT/prebuilt/* $OUT/ && cp $OUT/boot_ram0.json $OUT/boot.json"

#!/usr/bin/env bash
# build_linux.sh - Buildroot: toolchain, kernel, rootfs, your packages, OpenSBI.
# First build: 1 to 2 hours. Later builds only redo what changed.
set -euo pipefail
source "$(dirname "$0")/env.sh"

EXT="$LOL_DIR/buildroot:$REPO/buildroot-external"   # two BR2_EXTERNAL trees, ':'-separated
GEN="$LOL_DIR/build/$BOARD/buildroot_defconfig"      # make.py writes this for your SoC
CFG="$REPO/buildroot-external/configs/jc_arty_defconfig"

[ -f "$GEN" ] || { echo "Run build_gateware.sh first ($GEN missing)"; exit 1; }
cat "$GEN" "$REPO/buildroot-external/configs/jc_arty_defconfig.fragment" > "$CFG"

cd "$BUILDROOT_DIR"
make BR2_EXTERNAL="$EXT" jc_arty_defconfig
# %TODO(P2): after the first full build, try `make linux-rebuild mailbox-driver-rebuild all`
#   to rebuild only what you changed, and write the commands you use in BUILD_GUIDE.md.
make -j"$(nproc)"

echo "Images in $BUILDROOT_DIR/output/images:"
ls -l output/images
# %TODO(P2): copy Image, rootfs.cpio(.gz: check images/boot_ram0.json) and opensbi.bin to $LOL_DIR/images/ (where boot.json expects them).

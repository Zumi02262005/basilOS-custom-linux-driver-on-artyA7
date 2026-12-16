#!/usr/bin/env bash
# make_sdcard.sh - prepare a MicroSD card the LiteX BIOS can boot from (Phase 5c).
#
# DANGER: this formats a disk. Run `lsblk` first and triple-check the device name.
set -euo pipefail
source "$(dirname "$0")/env.sh"
DEV="${1:?usage: make_sdcard.sh /dev/sdX}"

# %TODO(P5c): write this script yourself once you've read the reference README's SD boot section:
#   1. refuse to run if $DEV is mounted or is your system disk (check lsblk output)
#   2. one FAT32 partition (parted or sfdisk), mkfs.vfat
#   3. copy boot.json, Image, rootfs.cpio, opensbi.bin and the .dtb to it
#   4. (later) a second ext4 partition for /var/log/sensors data
echo "not written yet: see the %TODO in $0"
exit 1

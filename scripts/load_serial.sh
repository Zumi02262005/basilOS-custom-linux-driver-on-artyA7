#!/usr/bin/env bash
# load_serial.sh - push the Linux images over the UART into DDR and boot (Phase 1).
#
#   scripts/load_serial.sh             # uses $SERIAL_PORT (default /dev/ttyUSB1)
#   scripts/load_serial.sh /dev/ttyUSB0
#
# litex_term reads images/boot.json, which lists each file and the RAM address it goes to.
# Uploading at 115200 baud takes a few minutes; add --safe if you see CRC errors.
# Quit litex_term with Ctrl-C twice.
set -euo pipefail
source "$(dirname "$0")/env.sh"
litex_venv
PORT="${1:-$SERIAL_PORT}"
[ -e "$PORT" ] || { echo "$PORT not found. Plugged in? ls /dev/ttyUSB*"; exit 1; }

cd "$LOL_DIR"
echo "If nothing happens: press Enter for the BIOS prompt, then type  reboot"
litex_term --images=images/boot.json "$PORT"

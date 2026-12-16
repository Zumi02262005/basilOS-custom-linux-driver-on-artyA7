#!/usr/bin/env bash
# load_serial.sh - push the Linux images over the UART into DDR and boot (Phase 1).
set -euo pipefail
source "$(dirname "$0")/env.sh"
source "$HOME/litex-venv/bin/activate"
PORT="${1:-$SERIAL_PORT}"

cd "$LOL_DIR"
# If the Arty is plugged into Windows (the default), run litex_term on Windows instead:
#   scripts/export_to_windows.sh images, then in PowerShell:
#   cd C:\arty_build\images ; litex_term --images=boot.json COM4   (pip install litex on Windows Python)
# Press the Arty's reset button (or type `reboot` in the BIOS) after this starts.
litex_term --images=images/boot.json "$PORT"

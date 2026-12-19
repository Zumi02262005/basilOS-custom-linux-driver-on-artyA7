# shellcheck shell=bash
# env.sh - paths used by the other scripts. `source scripts/env.sh` (they do it themselves).
#
# Build host: native Ubuntu 24.04 on the laptop's Linux boot. Vivado lives on the
# Windows boot of the same laptop, so the two never run at the same time: gateware
# projects cross between them through $HANDOFF_DIR (see docs/PHASE1.md).
#
# Any variable can be overridden for one command, e.g.  BOARD=jc_arty scripts/build_gateware.sh
# %TODO(P1): check these paths for your machine once, then never retype them.
export REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export LITEX_DIR="${LITEX_DIR:-$HOME/litex}"                     # where litex_setup.py put LiteX
export LITEX_VENV="${LITEX_VENV:-$HOME/litex-venv}"              # Python venv holding LiteX
export LOL_DIR="${LOL_DIR:-$HOME/linux-on-litex-vexriscv}"       # clone of litex-hub/linux-on-litex-vexriscv
export BUILDROOT_DIR="${BUILDROOT_DIR:-$HOME/buildroot}"         # clone of buildroot (version: BUILD_GUIDE.md)

# Board name as make.py knows it. Phase 1 uses the stock "arty" board so any problem is
# your setup, not your changes. Switch to jc_arty once gateware/upstream_patches.md is applied.
export BOARD="${BOARD:-arty}"
export VARIANT="${VARIANT:-a7-100}"                              # make.py's Arty default is the 35T

# Folder that BOTH boots can see. Linux writes the Vivado project here; Windows builds it
# and leaves the .bit next to it. Options, best first (docs/PHASE1.md explains each):
#   a shared NTFS or exFAT data partition, e.g. /mnt/shared  (Windows sees it as D:\)
#   a USB stick, e.g. /media/$USER/ARTY
#   the Windows C: drive mounted read-write from Linux (needs Fast Startup off, no BitLocker)
# %TODO(P1): pick one, mount it, and set the path.
export HANDOFF_DIR="${HANDOFF_DIR:-/mnt/shared/arty_build}"

# The Arty's FTDI chip shows up as two ports: ttyUSB0 = JTAG, ttyUSB1 = UART (usually).
export SERIAL_PORT="${SERIAL_PORT:-/dev/ttyUSB1}"
export OFL_BOARD="${OFL_BOARD:-arty_a7_100t}"                    # openFPGALoader -b name

# Activate the LiteX venv if it exists (quietly does nothing before setup).
litex_venv() {
	[ -f "$LITEX_VENV/bin/activate" ] && source "$LITEX_VENV/bin/activate"
	command -v litex_term >/dev/null || { echo "LiteX not found: run scripts/setup_build_host.sh" >&2; return 1; }
}

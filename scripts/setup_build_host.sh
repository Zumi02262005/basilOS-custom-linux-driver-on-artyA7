#!/usr/bin/env bash
# setup_build_host.sh - one-time setup of native Ubuntu 24.04 as the build host.
# Read every line before running it: you should be able to say what each one does.
#
# Note: the reference project is tested on Ubuntu 22.04. 24.04 works for LiteX, but its
# Python is 3.12 and pip refuses to install into the system Python (PEP 668), so
# everything Python goes into a venv. Write any other 24.04 surprise in BUILD_GUIDE.md.
set -euo pipefail
source "$(dirname "$0")/env.sh"

# Build tools for LiteX, Buildroot, kernel modules, simulation and board access.
sudo apt-get update
sudo apt-get install -y \
    build-essential git python3 python3-pip python3-venv python3-setuptools \
    libncurses-dev bc bison flex libssl-dev rsync cpio unzip file wget \
    device-tree-compiler u-boot-tools \
    verilator iverilog gtkwave libevent-dev libjson-c-dev \
    openfpgaloader openocd picocom default-jre \
    qemu-system-misc \
    gcc-riscv64-unknown-elf
# %TODO(P1): open litex_setup.py, find riscv_gcc_install(), and write down which command
#   `./litex_setup.py --gcc=riscv` runs on Ubuntu. (Hint: compare with the last line above.)
#   Then check: riscv64-unknown-elf-gcc --version

# Serial and JTAG without sudo: your user must be in "dialout" (reboot after).
if ! grep -qw dialout <<< "$(id -nG "${USER:-$(id -un)}")"; then
	sudo usermod -aG dialout "${USER:-$(id -un)}"
	echo ">>> Added $USER to dialout. Reboot before using the board."
fi
# openFPGALoader's Ubuntu package ships udev rules for the Arty's FTDI chip; reload them.
sudo udevadm control --reload-rules && sudo udevadm trigger || true

# LiteX in a Python venv so it doesn't fight the system Python.
python3 -m venv "$LITEX_VENV"
source "$LITEX_VENV/bin/activate"
pip install --upgrade pip
pip install meson ninja cocotb
mkdir -p "$LITEX_DIR" && cd "$LITEX_DIR"
wget -nc https://raw.githubusercontent.com/enjoy-digital/litex/master/litex_setup.py
chmod +x litex_setup.py
./litex_setup.py --init --install          # no --user inside a venv

# The reference project and Buildroot.
[ -d "$LOL_DIR" ]       || git clone https://github.com/litex-hub/linux-on-litex-vexriscv "$LOL_DIR"
[ -d "$BUILDROOT_DIR" ] || git clone https://gitlab.com/buildroot.org/buildroot.git "$BUILDROOT_DIR"
# %TODO(P2): check out the Buildroot release the reference README names, and record it.

echo
echo "Done. Next:"
echo "  1. Reboot (dialout group), then run scripts/check_build_host.sh"
echo "  2. Set HANDOFF_DIR in scripts/env.sh and mount that folder (docs/PHASE1.md, step 2)"
echo "  3. On the Windows boot: set VIVADO in windows/build_bitstream.bat"
echo "  4. Later (Phase 4c/5a): apply gateware/upstream_patches.md to $LOL_DIR"

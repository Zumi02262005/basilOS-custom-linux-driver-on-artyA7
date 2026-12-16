# env.sh - paths used by the other scripts. `source scripts/env.sh` (they do it themselves).
# %TODO(P1): set these for your WSL2 machine once, then never retype them.
export REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export LITEX_DIR="$HOME/litex"                          # where litex_setup.py put LiteX
export LOL_DIR="$HOME/linux-on-litex-vexriscv"          # git clone of litex-hub/linux-on-litex-vexriscv
export BUILDROOT_DIR="$HOME/buildroot"                  # git clone of buildroot (version: see BUILD_GUIDE.md)
# Vivado runs on WINDOWS (not in WSL). The scripts call it through WSL's Windows interop.
# %TODO(P1): the real path of vivado.bat on your laptop. Typical installs:
#   C:\Xilinx\Vivado\2024.2\bin\vivado.bat   or   C:\AMDDesignTools\2025.2\Vivado\bin\vivado.bat
export VIVADO_WIN_BAT='C:\Xilinx\Vivado\%TODO_VERSION\bin\vivado.bat'
# Windows folder where the Vivado project is copied and built (short path, no spaces).
export WIN_BUILD_DIR="/mnt/c/arty_build"
export BOARD=jc_arty
export VARIANT=a7-100
export SERIAL_PORT=/dev/ttyUSB1                         # only if the Arty is attached to WSL with usbipd;
                                                        # on Windows it is a COM port (Device Manager)

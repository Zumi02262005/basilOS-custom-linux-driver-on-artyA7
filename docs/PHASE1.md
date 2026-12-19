# Phase 1: bring-up on the dual-boot laptop

Goal: Linux booting on the Arty over serial, first from prebuilt files, then from a
bitstream you built yourself. The learning plan's Phase 1 milestones map to the steps
below. Write every command that worked, and every error, in your lab notebook.

How the laptop is split:

| Job | Boot | Tool |
| --- | --- | --- |
| LiteX, make.py, Buildroot, kernel modules | Linux (Ubuntu 24.04) | scripts/*.sh |
| Synthesis, place and route, write the .bit | Windows | Vivado, via `build_bitstream.bat` |
| Program the FPGA, serial console, boot Linux | Linux | openFPGALoader, litex_term |

So only the Vivado build needs the Windows boot. Loading a bitstream and booting Linux
on the board all happen from Linux.

## Step 1: build host (milestone: LiteX and the RISC-V toolchain installed)

Do all of this on the **Linux boot**. The Arty stays **unplugged** until 1d: nothing in
1a to 1c needs it, and plugging it in before you are in the `dialout` group only gives you
"Permission denied" errors that look like a broken board.

**1a. Read, then run the setup script** (30 to 60 minutes, mostly downloads):

    cd ~/basilOS-custom-linux-driver-on-artyA7     # wherever your repo clone is
    less scripts/setup_build_host.sh               # read every line first
    scripts/setup_build_host.sh                    # asks for your sudo password

It installs the apt packages (compilers, dtc, Verilator, openFPGALoader, picocom, the
RISC-V GCC), adds you to the `dialout` group, creates the LiteX venv in `~/litex-venv`,
installs LiteX into it, and clones linux-on-litex-vexriscv and Buildroot into `~`.
If it stops with an error, fix that one thing and run it again; it is safe to re-run.

**1b. Reboot into Linux.** Group changes only apply to new logins, and on Ubuntu's desktop
a plain log-out often keeps the old session alive, so reboot. Check with `groups`: the list
must include `dialout`. If it doesn't, `id -nG "$USER"` tells you whether the change was
saved: if `dialout` is there, reboot again (or `newgrp dialout` for one terminal); if not,
run `sudo usermod -aG dialout "$USER"` and reboot.

**1c. Check without the board:**

    scripts/check_build_host.sh

Everything under "Tools" and "LiteX" should say `ok`. Under "Board access", the serial
port and JTAG lines say `warn` for now (no board yet); the handoff folder fails until
step 2. Both are expected.

**No spaces in the repo path.** Buildroot and the kernel's build system (Kbuild) break on
paths with spaces, often with confusing errors much later. If your clone lives somewhere
like `~/Desktop/Arty A7 Custom Linux/`, move it now (git doesn't care where it lives):

    mv ~/"Desktop/Arty A7 Custom Linux/basilOS-custom-linux-driver-on-artyA7" ~/basilOS
    cd ~/basilOS && git status              # still the same repo

Then open `~/basilOS` in VS Code instead. The check prints a "repo path" line for this.

**1d. Now plug in the Arty.**

- Use the micro-USB port **J10**, labelled PROG/UART, next to the Ethernet jack. That one
  cable powers the board, carries JTAG (for programming) and the serial console. You don't
  need the barrel-jack power supply for Phase 1.
- Use a **data** cable. Many micro-USB cables are charge-only: the board lights up but the
  laptop sees nothing.
- Leave the **JP1** (MODE) jumper as it shipped, and leave the Pmod ports empty for now.
- The power LED lights, and the LEDs may start blinking: that's Digilent's factory demo
  loading from the onboard flash. Harmless; you'll replace it in SRAM in step 3.

**1e. Check that Linux sees the board:**

    lsusb | grep -i ftdi            # expect: 0403:6010 Future Technology Devices ... FT2232
    ls -l /dev/ttyUSB*              # expect: ttyUSB0 (JTAG side) and ttyUSB1 (UART), group dialout
    sudo dmesg | tail               # expect: "FTDI USB Serial Device converter now attached to ttyUSB1"
    scripts/check_build_host.sh     # now "serial port" and "JTAG" should say ok

If `lsusb` shows nothing, try another cable or port. If JTAG says "no xc7a100t found",
unplug and replug once (so the udev rules apply), then run the check again.

**1f.** Copy the versions the check prints into the "Versions used" table in
`BUILD_GUIDE.md`, and write the whole session in your lab notebook.

From now on the board can stay plugged in. Rebooting into Windows with it attached is
fine; just don't run Vivado's hardware manager and openFPGALoader at the same time.

## Step 2: a folder both boots can see

The Vivado project goes from Linux to Windows, and the .bit comes back. Pick one:

| Option | Setup | Notes |
| --- | --- | --- |
| Shared data partition (best) | Shrink a partition, make a new NTFS one in Windows Disk Management, mount it on Linux at `/mnt/shared` via `/etc/fstab` | Permanent, nothing to carry |
| USB stick (exFAT) | Plug in; Ubuntu mounts it at `/media/$USER/<label>` | Zero setup, easy to forget |
| Windows C: from Linux | Mount the Windows partition read-write | Only without BitLocker; same Fast Startup rule |

**The trap: Windows Fast Startup.** With it on, Windows doesn't really shut down; it
hibernates and leaves NTFS partitions marked "in use", and Linux mounts them read-only
(or refuses). Turn it off once on the Windows boot: Control Panel > Power Options >
"Choose what the power buttons do" > untick "Turn on fast startup". In an admin terminal,
`powercfg /h off` turns off hibernation altogether, which also does it.

Example `/etc/fstab` line for a shared NTFS partition (find the UUID with `lsblk -f`):

    UUID=XXXXXXXXXXXXXXXX  /mnt/shared  ntfs3  uid=1000,gid=1000,umask=022,nofail  0  0

Then `sudo mkdir -p /mnt/shared && sudo mount -a && mkdir -p /mnt/shared/arty_build`, and
set `HANDOFF_DIR` in `scripts/env.sh`. Re-run `scripts/check_build_host.sh`.

## Step 3: prebuilt bitstream, BIOS banner (milestone 2)

Board plugged into J10 as in step 1d, on the Linux boot.

1. From issue #164 of litex-hub/linux-on-litex-vexriscv, download the Linux images
   archive and the Arty A7-100T board archive (it has a `.bit` and a `.dtb`).
   Make sure it is the **100T** archive, not the 35T.
2. Put the images where boot.json expects them:

       scripts/use_prebuilt.sh ~/Downloads/linux_images.zip ~/Downloads/arty/arty.dtb

3. Load the prebuilt bitstream and watch the serial port:

       scripts/program_fpga.sh ~/Downloads/arty/arty.bit
       picocom -b 115200 /dev/ttyUSB1          # quit: Ctrl-A Ctrl-X

   Press the Arty's RESET button. You should see the LiteX banner and a `litex>` prompt.
   Try `help`, `ident`, `mem_list`. Close picocom before the next step.

Optional, no board needed: `scripts/sim_linux.sh` boots the same images on a simulated SoC.

## Step 4: Linux from the prebuilt files (milestone 3)

    scripts/load_serial.sh

litex_term uploads Image, rootfs, opensbi.bin and rv32.dtb at 115200 baud (a few minutes),
then the BIOS jumps to OpenSBI, which starts the kernel. If the BIOS already timed out,
press Enter and type `reboot`. Log in as `root`, then save `cat /proc/cpuinfo` and
`cat /proc/meminfo` (it should report about 256 MB) in your notebook.

## Step 5: your own bitstream (milestone 4)

The plan's one-liner `./make.py --board=arty --variant=a7-100 --build --load` assumes
Vivado on the same OS. On this laptop it becomes:

    # Linux
    scripts/build_gateware.sh                 # make.py (no --build) + export to HANDOFF_DIR
    # reboot into Windows; in the handoff folder, double-click arty\build_bitstream.bat
    # reboot into Linux
    scripts/import_bitstream.sh               # .bit + timing reports back next to csr.json
    scripts/program_fpga.sh
    scripts/load_serial.sh

Note: make.py rewrote `images/rv32.dtb` and `images/boot.json` for your SoC, which is what
you want now. To go back to the prebuilt bitstream, restore them from `images/prebuilt/`
(use_prebuilt.sh prints the command).

Before trusting the bitstream, check timing (the `%TODO(P1)` in import_bitstream.sh).

## Step 6: read csr.json (milestone 5)

`$LOL_DIR/build/arty/csr.json` is the SoC's memory map, generated by LiteX. Find:
the CSR base of the UART, the CSR base of the Ethernet MAC and PHY, the base and size of
main RAM, and the UART's interrupt number. (Hint: `python3 -m json.tool` or `jq 'keys'`
to see the sections first.) Then find the same addresses in `build/arty/arty.dts`.
This is exactly what you'll do for the mailbox in Phase 4.

## Step 7: ping the PC (milestone 6)

Connect the Arty's Ethernet port to the laptop directly (or the same switch). Give the
laptop's wired interface a static address `192.168.1.100/24` (Settings > Network > Wired >
IPv4 > Manual). On the Arty, as root:

    ip addr add 192.168.1.50/24 dev eth0
    ip link set eth0 up
    ping -c 4 192.168.1.100

Those two addresses are also LiteX's defaults for netboot, so they'll keep working later.
(Phase 2 makes the address permanent through the rootfs overlay.)

## When something goes wrong

| Symptom | Likely cause |
| --- | --- |
| No `/dev/ttyUSB*` | Charge-only USB cable, or the board isn't powered |
| `Permission denied` on ttyUSB1 or JTAG | Not in `dialout` yet (reboot, step 1b), or udev rules not loaded |
| openFPGALoader finds no device | Wrong `-b` name (must be `arty_a7_100t`), or another program holds the cable |
| Banner never appears | Wrong port (try ttyUSB0), wrong baud, or picocom opened after the BIOS printed: press RESET |
| `CRC error` during upload | Add `--safe` to litex_term (edit load_serial.sh or run it by hand) |
| Linux sees the wrong RAM size, or hangs after OpenSBI | `.dtb` doesn't match the bitstream (README warning). Restore the matching one |
| Vivado: "file not found" with a `/home/...` path | export_gateware.sh missed an absolute path; look at the .tcl |
| Linux mounts the shared partition read-only | Windows Fast Startup or hibernation is on (step 2) |
| Timing report shows negative WNS | Don't use that bitstream; see the TODO in import_bitstream.sh |

## Your Phase 1 TODOs

    scripts/check_todos.sh scripts/ windows/

- `scripts/env.sh`: paths, especially `HANDOFF_DIR`
- `windows/build_bitstream.bat`: the path to vivado.bat
- `scripts/setup_build_host.sh`: what `litex_setup.py --gcc=riscv` really runs
- `scripts/import_bitstream.sh`: fail on negative WNS
- `scripts/sim_linux.sh` (optional): label the boot stages
- `docs/BUILD_GUIDE.md`: the versions table

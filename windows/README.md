# Windows side

Vivado runs natively on Windows; everything else (LiteX, Buildroot, dtc) runs in WSL2.
The WSL scripts call Windows Vivado through `cmd.exe`, so you normally stay in the WSL shell:

    scripts/build_gateware.sh     # make.py (WSL) -> export -> Vivado (Windows) -> .bit back in WSL
    scripts/program_fpga.sh       # Windows Vivado programs the Arty over JTAG

Manual fallback, in a Windows terminal:

    cd C:\arty_build\jc_arty
    C:\Xilinx\Vivado\<version>\bin\vivado.bat -mode batch -source jc_arty.tcl
    C:\Xilinx\Vivado\<version>\bin\vivado.bat -mode batch -source program_fpga.tcl -tclargs jc_arty.bit

Install: Vivado ML Standard (free). In the installer pick only Artix-7 under 7 Series
devices to keep it near 30 GB, and include the cable drivers so the Arty's JTAG shows up.

Serial console from Windows: the Arty appears as two COM ports; the higher-numbered one
is usually the UART. Use PuTTY at 115200 8N1, or `litex_term` from Windows Python
(`pip install litex`) after `scripts/export_to_windows.sh images`.

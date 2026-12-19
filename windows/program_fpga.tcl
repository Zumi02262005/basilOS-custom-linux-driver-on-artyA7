# program_fpga.tcl - load a bitstream into the Arty over JTAG with Windows Vivado.
#   vivado -mode batch -source program_fpga.tcl -tclargs jc_arty.bit
# Fallback only: scripts/program_fpga.sh does the same from Linux with openFPGALoader.
# SRAM only: lost at power-off.
set bitfile [lindex $argv 0]
open_hw_manager
connect_hw_server
open_hw_target
set dev [lindex [get_hw_devices xc7a100t*] 0]
current_hw_device $dev
set_property PROGRAM.FILE $bitfile $dev
program_hw_devices $dev
close_hw_manager

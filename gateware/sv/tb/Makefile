# cocotb + Verilator. Needs: pip install cocotb ; verilator >= 5.036
# %TODO(P6): cocotb 2.x renamed TOPLEVEL -> COCOTB_TOPLEVEL and MODULE -> COCOTB_TEST_MODULES;
#            use the names your installed cocotb expects (cocotb-config --version).
SIM             ?= verilator
TOPLEVEL_LANG    = verilog
VERILOG_SOURCES  = $(PWD)/../spi_mailbox.sv
TOPLEVEL         = spi_mailbox
MODULE           = test_spi_mailbox
EXTRA_ARGS      += --trace --trace-structs
include $(shell cocotb-config --makefiles)/Makefile.sim

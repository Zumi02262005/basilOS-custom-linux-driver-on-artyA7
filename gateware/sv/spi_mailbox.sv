// spi_mailbox.sv - OPTIONAL Phase 6: your own SystemVerilog mailbox.
//
// Same behaviour and register map as gateware/mailbox.py, so the driver does
// not change. Here you write the SPI receiver and CDC yourself instead of
// using LiteX's SPISlave. Wrap it in LiteX with Instance("spi_mailbox", ...)
// and platform.add_source("gateware/sv/spi_mailbox.sv"); expose the outputs
// through CSRStatus registers exactly as mailbox.py does.
//
// Simulate with: cd tb && make   (Verilator + cocotb)

module spi_mailbox #(
    parameter int FRAME_LEN = 12            // bytes, = MBX_FRAME_LEN
) (
    input  logic        clk,                // sys clock (100 MHz)
    input  logic        rst,                // sync reset, active high

    // SPI pins (asynchronous to clk!)
    input  logic        spi_sck,
    input  logic        spi_cs_n,
    input  logic        spi_mosi,
    output logic        spi_miso,

    // To the CSR wrapper
    input  logic        enable,
    output logic [31:0] data0,
    output logic [31:0] data1,
    output logic [31:0] data2,
    output logic [31:0] frames,
    output logic [31:0] crc_errors,
    output logic        new_frame           // 1-cycle pulse -> EventSourcePulse.trigger
);
    localparam int FRAME_BITS = FRAME_LEN * 8;

    assign spi_miso = 1'b0;

    // ---------------------------------------------------------------------------------------
    // %TODO(P6): two-flop synchronisers for sck, cs_n and mosi into clk.
    //   logic [1:0] sck_s, cs_s, mosi_s;  always_ff @(posedge clk) sck_s <= {sck_s[0], spi_sck}; ...
    //   Read Cummings' CDC paper: why two flops? why is it OK here (SCK << clk)?

    // %TODO(P6): edge detect on the synchronised SCK (rising edge = sample MOSI in mode 0)
    //   and on CS (falling = start, rising = end of frame).

    // %TODO(P6): state machine with an enum:
    //   typedef enum logic [1:0] {IDLE, RECEIVE, CHECK} state_t;
    //   IDLE: wait for CS low, clear bit counter
    //   RECEIVE: on each SCK rise shift MOSI into a FRAME_BITS shift register, count bits;
    //            on CS high go to CHECK
    //   CHECK: one cycle: if bit count == FRAME_BITS, sync byte == 8'hA5 and CRC ok,
    //          latch data0..2, frames++, new_frame = 1; else crc_errors++. Back to IDLE.

    // %TODO(P6): CRC-8 (poly 0x07). Either a function over the whole shift register
    //   (combinational, like crc8_comb in mailbox.py) or a serial CRC updated on each
    //   received bit (cheaper, and a good exercise).

    // Placeholders so the module elaborates before you start. Delete as you implement.
    always_ff @(posedge clk) begin
        if (rst) begin
            data0 <= '0; data1 <= '0; data2 <= '0;
            frames <= '0; crc_errors <= '0;
        end
    end
    assign new_frame = 1'b0;

endmodule

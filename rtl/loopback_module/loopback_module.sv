
module loopback_module
#(
    parameter CLK_FREQ   = 20_000_000,
    parameter BAUD_RATE  = 115200,
    parameter NBYTES_IN  = 2,
    parameter NWORDS     = 80
)
(
    input logic clk, rst,

    input logic [15:0] data,
    input logic valid,
    output logic tx
);

    localparam OVERSAMPLING = 16;
    localparam DVSR = 11; // CLK_FREQ / (BAUD_RATE * OVERSAMPLING)

    logic byte_valid, byte_ready, tx_full;
    logic [7:0] s_byte;

    assign byte_ready = !tx_full;

    byte_streamer #(
        .NBYTES_IN(NBYTES_IN),
        .NWORDS(NWORDS)
    ) b_streamer_inst (
        .clk(clk),
        .rst(rst),
        .data_in(data),
        .data_in_valid(valid),
        .data_out(s_byte),
        .data_out_ready(byte_ready),
        .data_out_valid(byte_valid)
    );

    uart_tx_wrapper #(
        .DBIT(8),
        .SB_TICK(OVERSAMPLING),
        .DVSR(DVSR),
        .DVSR_BIT(6),
        .FIFO_W(10)
    ) u_uart_tx (
        .clk(clk),
        .reset(rst),
        .tx(tx),
        .wr_uart(byte_valid),
        .w_data(s_byte),    
        .tx_full(tx_full)
    );

endmodule
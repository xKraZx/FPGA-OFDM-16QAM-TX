
module loop_back_module
#(
    parameter CLK_FREQ   = 20_000_000,
    parameter BAUD_RATE  = 115200
)
(
    input logic clk, rst,

    input logic [15:0] data,
    input logic valid,
    output logic tx
);

    localparam OVERSAMPLING = 16;
    localparam DVSR = CLK_FREQ / (BAUD_RATE * OVERSAMPLING);

    logic byte_valid, byte_ready, tx_full;
    logic [7:0] s_byte;

    assign byte_ready = !tx_full;

    byte_streamer #(
        .NBYTES_IN(2),
        .NWORDS(80)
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
        .SB_TICK(16),
        .DVSR(DVSR),
        .DVSR_BIT(6),
        .FIFO_W(7)
    ) u_uart_tx (
        .clk(clk),
        .reset(rst),
        .tx(tx),
        .wr_uart(byte_valid),
        .w_data(s_byte),    
        .tx_full(tx_full)
    );

endmodule
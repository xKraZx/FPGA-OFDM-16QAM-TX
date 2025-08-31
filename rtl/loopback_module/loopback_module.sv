//Krzysztof Waśko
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
    localparam DVSR = (CLK_FREQ + BAUD_RATE * OVERSAMPLING / 2) / (BAUD_RATE * OVERSAMPLING); // zaokraglenie, dla 20 MHz i 115200 = 11

    axi4stream_if #(.DATA_WIDTH(8)) streamer2uart_wrapper();


    assign streamer2uart_wrapper.tready = !tx_full;

    byte_streamer #(
        .NBYTES_IN(NBYTES_IN),
        .NWORDS(NWORDS)
    ) b_streamer_inst (
        .clk(clk),
        .rst(rst),
        .data_in(data),
        .data_in_valid(valid),
        .out(streamer2uart_wrapper)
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
        .wr_uart(streamer2uart_wrapper.tvalid),
        .w_data(streamer2uart_wrapper.tdata[0]),
        .tx_full(tx_full)
    );

endmodule
//Krzysztof Waśko
module data_receiver_module 
#(
    parameter CLK_FREQ = 100_000_000,
    parameter BAUD_RATE = 115200,
    parameter DATA_PARALLEL = 24
)
(
    input  logic clk,
    input  logic rst,
    input  logic rx,
    axi4stream_if.master out
);

axi4stream_if uart2buffer();

uart_rx_handler #(
    .BAUD_RATE(BAUD_RATE),
    .CLK_FREQ(CLK_FREQ)
)
uart_inst 
(
    .clk(clk),
    .rst(rst),
    .rx(rx),
    .out(uart2buffer)
);

shift_buffer #(.DATA_COUNT(DATA_PARALLEL)) shift_buffer_inst(
    .clk(clk),
    .rst(rst),
    .in(uart2buffer),
    .out(out)
);


endmodule
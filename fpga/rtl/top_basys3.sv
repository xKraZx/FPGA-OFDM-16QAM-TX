
module top_fpga_basys3 
(
    input  logic        clk,
    input  logic        rst,

    input  logic        uart_rx,
    input logic         uart_tx,

    output logic [7:0]  ofdm_sample,
    output logic        sample_valid
);

    logic [383:0] data_buffer;
    logic         data_ready, data_received;
    logic         ofdm_valid, ofdm_accepted;

data_receiver_module 
#(
    .CLK_FREQ(50000000),
    .BAUD_RATE(9600)
) 
data_rx 
(
    .clk(clk),
    .rst(rst),
    .rx(uart_rx),
    .data_out(data_buffer),
    .data_ready(data_ready),
    .data_received(data_received)
);

ofdm_module ofdm_tx 
(
    .clk(clk),
    .rst(rst),
    .data_out(data_buffer),
    .data_ready(data_ready),
    .data_received(data_received),
    .ofdm_out(ofdm_sample),
    .ofdm_valid(ofdm_valid),
    .ofdm_accepted(ofdm_accepted)
);

    assign ofdm_accepted = ofdm_valid;  
    assign sample_valid  = ofdm_valid;


endmodule

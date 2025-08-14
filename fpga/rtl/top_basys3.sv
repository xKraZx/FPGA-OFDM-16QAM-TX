
module top_fpga_basys3 
(
    input  logic        clk,
    input  logic        rst,

    input  logic        uart_rx,
    input logic         uart_tx,

    output logic [7:0]  ofdm_sample,
    output logic        sample_valid
);

    logic [23:0][7:0] data;
    logic         data_valid, data_ready;
    logic         ofdm_valid, ofdm_accepted;

data_receiver_module 
#(
    .CLK_FREQ(100_000_000),
    .BAUD_RATE(115200)
) 
data_rx 
(
    .clk(clk),
    .rst(rst),
    .rx(uart_rx),
    .module_data_out(data),
    .module_data_ready_in(data_ready),
    .module_data_valid_out(data_valid)
);

ofdm_module ofdm_tx 
(
    .clk(clk),
    .rst(rst),
    .module_data_in(data),
    .module_data_valid_in(data_valid),
    .module_data_ready_out(data_ready),
    .ofdm_out(ofdm_sample),
    .ofdm_valid(ofdm_valid),
    .ofdm_accepted(ofdm_accepted)
);

    assign ofdm_accepted = ofdm_valid;  
    assign sample_valid  = ofdm_valid;


endmodule

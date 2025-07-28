
module ofdm_module 
(
    input  logic         clk,
    input  logic         rst,

    input  logic [7:0]   data_out,
    input  logic         data_ready,
    output logic         data_received,

    output logic [7:0]   ofdm_out,
    output logic         ofdm_valid,
    input  logic         ofdm_accepted
);
    
    logic [15:0] qam_re [0:47];
    logic [15:0] qam_im [0:47];
    logic        symbols_ready, symbols_received;

qam_mapper qam_inst 
(
    .clk(clk),
    .rst(rst),
    .data_out(data_out),
    .data_ready(data_ready),
    .qam_re(qam_re),
    .qam_im(qam_im),
    .symbols_ready(symbols_ready),
    .symbols_received(symbols_received),
    .data_received(data_received)
);
    
endmodule
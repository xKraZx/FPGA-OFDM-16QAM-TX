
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

    logic [15:0] frame_re [0:63];
    logic [15:0] frame_im [0:63];
    logic        frame_ready, frame_received;

    logic [15:0] time_re [0:63];
    logic [15:0] time_im [0:63];
    logic        ifft_valid;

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

frame_builder fb_inst 
(
    .clk(clk),
    .rst(rst),
    .qam_re(qam_re),
    .qam_im(qam_im),
    .symbols_ready(symbols_ready),
    .symbols_received(symbols_received),
    .frame_re(frame_re),
    .frame_im(frame_im),
    .frame_ready(frame_ready),
    .frame_received(frame_received)
);

ifft ifft_inst 
(
    .clk(clk),
    .rst(rst),
    .freq_data_re(frame_re),
    .freq_data_im(frame_im),
    .frame_ready(frame_ready),
    .time_data_re(time_re),
    .time_data_im(time_im),
    .ifft_valid(ifft_valid),
    .frame_received(frame_received)
);

cyclic_prefix_adder cp_inst 
(
    .clk(clk),
    .rst(rst),
    .time_data_re(time_re),
    .time_data_im(time_im),
    .ifft_valid(ifft_valid),
    .ofdm_out(ofdm_out),
    .ofdm_valid(ofdm_valid),
    .ofdm_accepted(ofdm_accepted)
);
    
endmodule
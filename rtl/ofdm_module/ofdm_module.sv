
module ofdm_module 
(
    input  logic         clk,
    input  logic         rst,

    input  logic [191:0]   module_data_in,
    input  logic         module_data_valid_in,
    output logic         module_data_ready_out,

    output logic [7:0]   ofdm_out,
    output logic         ofdm_valid,
    input  logic         ofdm_accepted
);
    
    logic signed [15:0] qam_re [0:47];
    logic signed [15:0] qam_im [0:47];
    logic        symbols_valid, symbols_ready;

    logic [15:0] frame_re [0:63];
    logic [15:0] frame_im [0:63];
    logic        frame_valid, frame_ready;

    logic [15:0] time_re [0:63];
    logic [15:0] time_im [0:63];
    logic        ifft_valid;

qam_mapper qam_inst 
(
    .clk(clk),
    .rst(rst),
    .data_to_map_in_l(module_data_in),
    .data_valid_in_l(module_data_valid_in),
    .data_ready_out_l(module_data_ready_out),
    .qam_re_out_r(qam_re),
    .qam_im_out_r(qam_im),
    .symbols_valid_out_r(symbols_valid),
    .symbols_ready_in_r(symbols_ready)
);

frame_builder fb_inst 
(
    .clk(clk),
    .rst(rst),
    .qam_re(qam_re),
    .qam_im(qam_im),
    .symbols_ready(symbols_valid),
    .symbols_received(symbols_ready),
    .frame_re(frame_re),
    .frame_im(frame_im),
    .frame_ready(frame_valid),
    .frame_received(frame_ready)
);

ifft_wrapper ifft_inst 
(
    .clk(clk),
    .rst(rst),
    .frame_data_in_l(serial_frame),
    .frame_ready_out_l(serial_frame_ready),
    .frame_valid_in_l(serial_frame_valid),
    .frame_last_in_l(serial_frame_last),
    .ifft_data_out_r(composite_samples),
    .ifft_valid_out_r(composite_samples_valid)
    .ifft_ready_in_r(composite_samples_ready)
    .ifft_last_out_r(composite_samples_last)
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
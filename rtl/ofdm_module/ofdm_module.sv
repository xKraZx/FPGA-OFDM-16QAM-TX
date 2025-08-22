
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

    logic [31:0] frame [0:63];
    logic        frame_valid, frame_ready;

    logic [31:0] serial_frame;
    logic        serial_frame_valid, serial_frame_ready, serial_frame_last;

    logic [31:0] composite_samples;
    logic        composite_samples_valid, composite_samples_ready, composite_samples_last;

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

ifft_frame_builder fb_inst 
(
    .clk(clk),
    .rst(rst),
    .qam_re_in_l(qam_re),
    .qam_im_in_l(qam_im),
    .symbols_valid_in_l(symbols_valid),
    .symbols_ready_out_l(symbols_ready),
    .frame_out_r(frame),
    .frame_valid_out_r(frame_valid),
    .frame_ready_in_r(frame_ready)
);

parallel2serial p2s_inst
(
    .clk(clk),
    .rst(rst),
    .data_in_l(frame),
    .valid_in_l(frame_valid),
    .ready_out_l(frame_ready),
    .valid_out_r(serial_frame_valid),
    .ready_in_r(serial_frame_ready),
    .data_out_r(serial_frame),
    .last_out_r(serial_frame_last)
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
    .ifft_valid_out_r(composite_samples_valid),
    .ifft_ready_in_r(composite_samples_ready),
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
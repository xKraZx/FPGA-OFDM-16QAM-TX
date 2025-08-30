
module ofdm_module 
(
    input  logic         clk_100Mhz,
    input  logic         clk_20Mhz,
    input  logic         rst,

    input  logic [191:0]   module_data_in,
    input  logic         module_data_valid_in,
    output logic         module_data_ready_out,

    output logic [15:0]  module_re_out,
    output logic [15:0]  module_im_out,
    output logic         module_data_valid_out,
    output logic         ifft_overflow
);
    
    logic rstn;

    logic signed [15:0] qam_re [0:47];
    logic signed [15:0] qam_im [0:47];
    logic        symbols_valid, symbols_ready;

    logic [31:0] frame [0:63];
    logic        frame_valid, frame_ready;

    logic [31:0] serial_frame;
    logic        serial_frame_valid, serial_frame_ready, serial_frame_last;

    logic [31:0] composite_samples;
    logic        composite_samples_valid, composite_samples_ready, composite_samples_last;

    logic [31:0] async_fifo_data;
    logic        async_fifo_valid, async_fifo_ready;

    assign rstn = !rst;

qam_mapper qam_inst 
(
    .clk(clk_100Mhz),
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
    .clk(clk_100Mhz),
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
    .clk(clk_100Mhz),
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
    .clk(clk_100Mhz),
    .rst(rst),
    .frame_data_in_l(serial_frame),
    .frame_ready_out_l(serial_frame_ready),
    .frame_valid_in_l(serial_frame_valid),
    .frame_last_in_l(serial_frame_last),
    .ifft_data_out_r(composite_samples),
    .ifft_valid_out_r(composite_samples_valid),
    .ifft_ready_in_r(composite_samples_ready),
    .ifft_last_out_r(composite_samples_last),
    .ifft_overflow(ifft_overflow)
);

async_fifo a_fifo_inst
(
    .s_axis_aclk    (clk_100Mhz),
    .m_axis_aclk    (clk_20Mhz),
    .s_axis_aresetn (rstn),
    .s_axis_tvalid  (composite_samples_valid),
    .s_axis_tready  (composite_samples_ready),
    .s_axis_tdata   (composite_samples),
    .s_axis_tlast   (composite_samples_last),
    .m_axis_tvalid  (async_fifo_valid),
    .m_axis_tready  (async_fifo_ready),
    .m_axis_tdata   (async_fifo_data),
    .m_axis_tlast   ()
);

splitter splitter_inst
(
    .clk(clk_20Mhz),
    .rst(rst),
    .s_axis_tdata(async_fifo_data),
    .s_axis_tvalid(async_fifo_valid),
    .s_axis_tready(async_fifo_ready),
    .data_re(module_re_out),
    .data_im(module_im_out),
    .data_valid(module_data_valid_out)
);
    
endmodule
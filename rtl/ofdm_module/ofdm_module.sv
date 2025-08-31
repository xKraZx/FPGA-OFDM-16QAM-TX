//Krzysztof Waśko i Klaudia Włodarczyk
module ofdm_module 
(
    input  logic         clk_100Mhz,
    input  logic         clk_20Mhz,
    input  logic         rst,

    axi4stream_if.slave    in,

    output logic [15:0]  module_re_out,
    output logic [15:0]  module_im_out,
    output logic         module_data_valid_out,
    output logic         ifft_overflow
);
    
    logic rstn;

    axi4stream_if #(.DATA_WIDTH(32), .DATA_DEPTH(48)) qam2builder();

    axi4stream_if #(.DATA_WIDTH(32), .DATA_DEPTH(64)) builder2par_ser();

    axi4stream_if #(.DATA_WIDTH(32))  par_ser2wrapper();

    axi4stream_if #(.DATA_WIDTH(32))  wrapper2afifo();

    axi4stream_if #(.DATA_WIDTH(32))  afifo2splitter();

    assign rstn = !rst;

qam_mapper qam_inst 
(
    .clk(clk_100Mhz),
    .rst(rst),
    .in(in),
    .out(qam2builder)
);

ifft_frame_builder fb_inst 
(
    .clk(clk_100Mhz),
    .rst(rst),
    .in(qam2builder),
    .out(builder2par_ser)
);

parallel2serial p2s_inst
(
    .clk(clk_100Mhz),
    .rst(rst),
    .in(builder2par_ser),
    .out(par_ser2wrapper)
);

ifft_wrapper ifft_inst 
(
    .clk(clk_100Mhz),
    .rst(rst),
    .in(par_ser2wrapper),
    .out(wrapper2afifo),
    .ifft_overflow(ifft_overflow)
);

async_fifo a_fifo_inst
(
    .s_axis_aclk    (clk_100Mhz),
    .m_axis_aclk    (clk_20Mhz),
    .s_axis_aresetn (rstn),
    .s_axis_tvalid  (wrapper2afifo.tvalid),
    .s_axis_tready  (wrapper2afifo.tready),
    .s_axis_tdata   (wrapper2afifo.tdata[0]),
    .s_axis_tlast   (wrapper2afifo.tlast),
    .m_axis_tvalid  (afifo2splitter.tvalid),
    .m_axis_tready  (afifo2splitter.tready),
    .m_axis_tdata   (afifo2splitter.tdata[0]),
    .m_axis_tlast   ()
);

splitter splitter_inst
(
    .clk(clk_20Mhz),
    .rst(rst),
    .in(afifo2splitter),
    .data_re(module_re_out),
    .data_im(module_im_out),
    .data_valid(module_data_valid_out)
);
    
endmodule
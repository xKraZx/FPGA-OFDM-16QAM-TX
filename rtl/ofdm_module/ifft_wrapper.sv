
module ifft_wrapper
(
    input  logic        clk,
    input  logic        rst,

    input  logic [31:0] frame_data_in_l [0:63],
    output logic        frame_ready_out_l,
    input  logic        frame_valid_in_l,

    output logic [31:0] ifft_data_out_r [0:63],
    output logic        ifft_valid_out_r,
    input  logic        ifft_ready_in_r
);
    
  ifft u_ifft (
    .aclk(aclk),
    .s_axis_config_tdata(s_axis_config_tdata),
    .s_axis_config_tvalid(s_axis_config_tvalid),
    .s_axis_config_tready(s_axis_config_tready),
    .s_axis_data_tdata(s_axis_data_tdata),
    .s_axis_data_tvalid(s_axis_data_tvalid),
    .s_axis_data_tready(s_axis_data_tready),
    .s_axis_data_tlast(s_axis_data_tlast),
    .m_axis_data_tdata(m_axis_data_tdata),
    .m_axis_data_tvalid(m_axis_data_tvalid),
    .m_axis_data_tready(m_axis_data_tready),
    .m_axis_data_tlast(m_axis_data_tlast)
  );
    
endmodule
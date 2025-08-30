module splitter #(
    RES = 16
)(
    input  logic         clk,
    input  logic         rst,       

    input  logic         s_axis_tvalid,
    output logic         s_axis_tready,
    input  logic [(RES * 2)-1:0]  s_axis_tdata,

    output logic [RES-1:0] data_re,
    output logic [RES-1:0] data_im,
    output logic           data_valid
);

assign s_axis_tready = 1'b1;

always_ff @(posedge clk) begin
    if (!rst) begin
        data_re <= s_axis_tvalid ? s_axis_tdata[(RES * 2)-1:RES] : 16'b0;
        data_im <= s_axis_tvalid ? s_axis_tdata[RES-1:0] : 16'b0;
        data_valid <= s_axis_tvalid;
    end
end

endmodule
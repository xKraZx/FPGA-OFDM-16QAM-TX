//Krzysztof Waśko
module splitter #(
    RES = 16
)(
    input  logic         clk,
    input  logic         rst,       

    axi4stream_if.slave in,
    re_im_data_if.out_if out,
    
    output logic           data_valid
);

assign in.tready = 1'b1;

always_ff @(posedge clk) begin
    if (!rst) begin
        out.data_re <= in.tvalid ? in.tdata[0][(RES * 2)-1:RES] : 16'b0;
        out.data_im <= in.tvalid ? in.tdata[0][RES-1:0] : 16'b0;
        data_valid <= in.tvalid;
    end
end

endmodule
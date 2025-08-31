//Krzysztof Waśko
module splitter #(
    RES = 16
)(
    input  logic         clk,
    input  logic         rst,       

    axi4stream_if.slave in,

    output logic [RES-1:0] data_re,
    output logic [RES-1:0] data_im,
    output logic           data_valid
);

assign in.tready = 1'b1;

always_ff @(posedge clk) begin
    if (!rst) begin
        data_re <= in.tvalid ? in.tdata[0][(RES * 2)-1:RES] : 16'b0;
        data_im <= in.tvalid ? in.tdata[0][RES-1:0] : 16'b0;
        data_valid <= in.tvalid;
    end
end

endmodule
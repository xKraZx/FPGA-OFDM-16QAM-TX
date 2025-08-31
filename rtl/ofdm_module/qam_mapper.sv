//Krzysztof Waśko i Klaudia Włodarczyk
module qam_mapper #(
    parameter RES = 16
)(
    input  logic         clk,
    input  logic         rst,

    axi4stream_if.slave  in,
    axi4stream_if.master out
);

    logic data_ready_nxt;
    logic [47:0][3:0] data_4bits;

    always_ff @(posedge clk) begin
        if (rst) begin
            in.tready <= 0;
            out.tvalid <= 0;
        end else begin
            in.tready <= data_ready_nxt;

            if (in.tvalid && in.tready) begin
                data_4bits <= in.tdata[0];
                out.tvalid <= 1;
            end
            if (out.tvalid && out.tready) begin
                out.tvalid <= 0;
            end

        end
    end

    assign data_ready_nxt = ~out.tvalid;

    genvar i;
    generate
        for (i = 0; i < 48; i = i + 1) begin : qam_blocks
            qam #( .RES(RES) ) u_qam (
                .bits_in(data_4bits[i]),
                .i_out(out.tdata[i][2*RES-1:RES]),
                .q_out(out.tdata[i][RES-1:0])
            );
        end
    endgenerate
    
endmodule

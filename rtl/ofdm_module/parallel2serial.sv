//Krzysztof Waśko
module parallel2serial #(
    parameter N = 64,
    parameter W = 32
)(
    input  logic             clk,
    input  logic             rst,

    axi4stream_if.slave in,
    axi4stream_if.master out
);

    logic [W-1:0] buffer [0:N-1];

    logic sending;
    logic [$clog2(N):0] idx;

    always_comb begin
        if (!sending) begin
            in.tready  = 1'b1;
            out.tvalid = 1'b0;
            out.tlast = 1'b1;
            out.tdata[0] = 0;
        end else begin
            in.tready = 1'b0;
            out.tvalid = 1'b1;
            out.tlast = (idx == N-1) ? 1'b1 : 1'b0;
            out.tdata[0]  = buffer[idx];
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            sending   <= 1'b0;
            idx       <= 0;
        end else begin
            if (in.tvalid && in.tready) begin
                for (int i = 0; i < N; i++) begin
                    buffer[i] <= in.tdata[i];
                end
                sending   <= 1'b1;
                idx       <= 0;
            end

            if (out.tvalid && out.tready) begin
                if (idx == N-1) begin
                    sending   <= 1'b0;
                end else begin
                    idx <= idx + 1;
                end
            end
        end
    end

endmodule

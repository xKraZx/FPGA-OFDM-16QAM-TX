module parallel2serial #(
    parameter N = 64,
    parameter W = 32
)(
    input  logic             clk,
    input  logic             rst,

    // wejście równoległe
    input  logic             valid_in_l,
    output logic             ready_out_l,
    input  logic [W-1:0]     data_in_l [0:N-1],

    // wyjście szeregowe
    output logic             valid_out_r,
    input  logic             ready_in_r,
    output logic [W-1:0]     data_out_r,
    output logic             last_out_r
);

    // wewnętrzny bufor
    logic [W-1:0] buffer [0:N-1];

    logic sending;
    logic [5:0] idx; // licznik 0..63

    always_comb begin
        if (!sending) begin
            ready_out_l  = 1'b1;
            valid_out_r = 1'b0;
            last_out_r = 1'b1;
            data_out_r = 0;
        end else begin
            ready_out_l = 1'b0;
            valid_out_r = 1'b1;
            last_out_r = (idx == N-1) ? 1'b1 : 1'b0;
            data_out_r  = buffer[idx];
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            sending   <= 1'b0;
            idx       <= 0;
        end else begin
            // przyjęcie nowej ramki do bufora
            if (valid_in_l && ready_out_l) begin
                for (int i = 0; i < N; i++) begin
                    buffer[i] <= data_in_l[i];
                end
                sending   <= 1'b1;
                idx       <= 0;
            end

            // wysyłanie danych z bufora
            if (valid_out_r && ready_in_r) begin
                if (idx == N-1) begin
                    sending   <= 1'b0;
                end else begin
                    idx <= idx + 1;
                end
            end
        end
    end

endmodule


module qam_mapper #(
    parameter RES = 16
)(
    input  logic         clk,
    input  logic         rst,

    input  logic [23:0][7:0]   data_to_map_in_l,
    input  logic         data_valid_in_l,
    output logic         data_ready_out_l, 

    output logic signed [RES-1:0]  qam_re_out_r [0:47],
    output logic signed [RES-1:0]  qam_im_out_r [0:47],
    output logic         symbols_valid_out_r,
    input  logic         symbols_ready_in_r
);

    logic data_ready_nxt;
    logic [47:0][3:0] data_4bits;

    always_ff @(posedge clk) begin
        if (rst) begin
            data_ready_out_l <= 0;
            symbols_valid_out_r <= 0;
        end else begin
            data_ready_out_l <= data_ready_nxt;

            if (data_valid_in_l && data_ready_out_l) begin
                data_4bits <= data_to_map_in_l;
                symbols_valid_out_r <= 1;
            end
            if (symbols_valid_out_r && symbols_ready_in_r) begin
                symbols_valid_out_r <= 0;
            end

        end
    end

    assign data_ready_nxt = ~symbols_valid_out_r;

    genvar i;
    generate
        for (i = 0; i < 48; i = i + 1) begin : qam_blocks
            qam #( .RES(RES) ) u_qam (
                .bits_in(data_4bits[i]),
                .i_out(qam_re_out_r[i]),
                .q_out(qam_im_out_r[i])
            );
        end
    endgenerate
    
endmodule


module qam_mapper 
(
    input  logic         clk,
    input  logic         rst,

    input  logic [191:0]   data_to_map,
    input  logic         data_valid,
    output logic         data_ready, 

    output logic [15:0]  qam_re [0:47],   
    output logic [15:0]  qam_im [0:47],
    output logic         symbols_valid,
    input  logic         symbols_ready
);

    logic data_ready_nxt;
    logic [191:0] data;

    always_ff @(posedge clk) begin
        if (rst) begin
            data_ready <= 0;
            symbols_valid <= 0;
        end else begin
            data_ready <= data_ready_nxt;

            if (data_valid && data_ready) begin
                data <= data_to_map;
                symbols_valid <= 1;
            end
            if (symbols_valid && symbols_ready) begin
                symbols_valid <= 0;
            end

        end
    end

    assign data_ready_nxt = ~symbols_valid;

    genvar i;
    generate
        for (i = 0; i < 24; i = i + 1) begin : qam_blocks
            qam u_qam (
                .bits_in(data[4*i +: 4]),
                .i_out(qam_re[i]),
                .q_out(qam_im[i])
            );
        end
    endgenerate
    
endmodule

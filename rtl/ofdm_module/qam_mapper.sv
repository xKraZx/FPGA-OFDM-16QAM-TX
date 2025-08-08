
module qam_mapper 
(
    input  logic         clk,
    input  logic         rst,

    input  logic [191:0]   data_to_map,         
    input  logic         data_ready,

    output logic [15:0]  qam_re [0:47],   
    output logic [15:0]  qam_im [0:47],   
    output logic         symbols_ready, 

    input  logic         symbols_received, 
    output logic         data_received 
);

    genvar i;
    generate
        for (i = 0; i < 24; i = i + 1) begin : qam_blocks
            qam u_qam (
                .bits_in(data_to_map[4*i +: 4]),
                .i_out(qam_re[i]),
                .q_out(qam_im[i])
            );
        end
    endgenerate
    
endmodule
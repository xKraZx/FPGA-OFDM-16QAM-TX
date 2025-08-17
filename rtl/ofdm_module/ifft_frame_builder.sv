
module ifft_frame_builder 
(
    input  logic        clk,
    input  logic        rst,

    input  logic signed [15:0] qam_re_in_l [0:47],   
    input  logic signed [15:0] qam_im_in_l [0:47],
    input  logic        symbols_valid_in_l,
    output logic        symbols_ready_out_l,

    output logic [31:0] frame_out_r [0:63],
    output logic        frame_valid_out_r, 
    input  logic        frame_ready_in_r 
);
    
    
endmodule
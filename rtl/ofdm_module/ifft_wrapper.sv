
module ifft_wrapper
(
    input  logic        clk,
    input  logic        rst,

    input  logic [31:0] frame_data_in_l [0:63],
    output logic        frame_ready_out_l,
    input  logic        frame_valid_in_l,

    output logic [31:0] ifft_data_out_r [0:63],
    output logic        ifft_valid_out_r,
    input  logic        ifft_ready_in_r
);
    
    
endmodule
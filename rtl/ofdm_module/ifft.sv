
module ifft 
(
    input  logic        clk,
    input  logic        rst,

    input  logic [15:0] freq_data_re [0:63],
    input  logic [15:0] freq_data_im [0:63],
    input  logic        frame_ready,

    output logic [15:0] time_data_re [0:63],
    output logic [15:0] time_data_im [0:63],
    output logic        ifft_valid,

    input  logic        frame_received  
);
    
    
endmodule

module frame_builder 
(
    input  logic        clk,
    input  logic        rst,

    input  logic signed [15:0] qam_re [0:47],   
    input  logic signed [15:0] qam_im [0:47],
    input  logic        symbols_ready,   
    output logic        symbols_received,

    output logic [15:0] frame_re [0:63], 
    output logic [15:0] frame_im [0:63], 
    output logic        frame_ready,    
    input  logic        frame_received    
);
    
    
endmodule
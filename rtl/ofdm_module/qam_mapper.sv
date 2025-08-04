
module qam_mapper 
(
    input  logic         clk,
    input  logic         rst,

    input  logic [7:0]   data_out,         
    input  logic         data_ready,      

    output logic [15:0]  qam_re [0:47],   
    output logic [15:0]  qam_im [0:47],   
    output logic         symbols_ready, 

    input  logic         symbols_received, 
    output logic         data_received    
);
    
    
endmodule
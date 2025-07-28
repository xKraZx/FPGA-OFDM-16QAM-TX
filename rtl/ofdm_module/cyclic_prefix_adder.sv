
module cyclic_prefix_adder 
(
    input  logic        clk,
    input  logic        rst,

    input  logic [15:0] time_data_re [0:63], 
    input  logic [15:0] time_data_im [0:63],
    input  logic        ifft_valid,        

    output logic [7:0]  ofdm_out,           
    output logic        ofdm_valid,         
    input  logic        ofdm_accepted
);


endmodule
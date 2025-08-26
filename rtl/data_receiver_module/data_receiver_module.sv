
module data_receiver_module 
#(
    parameter CLK_FREQ = 100_000_000,
    parameter BAUD_RATE = 115200
)
(
    input  logic clk,
    input  logic rst,
    input  logic rx,

    // Interface to OFDM block
    input  logic         module_data_ready_in,
    output logic [23:0][7:0]   module_data_out,   
    output logic         module_data_valid_out
);

// Wewnętrzne sygnały
logic [7:0] byte_data;
logic       byte_valid;
logic       buffer_ready;


// UART Handler instancja
uart_rx_handler #(
    .BAUD_RATE(BAUD_RATE),
    .CLK_FREQ(CLK_FREQ)
)
uart_inst 
(
    .clk(clk),
    .rst(rst),
    .rx(rx),
    .byte_ready_in(buffer_ready),
    .byte_data_out(byte_data),
    .byte_valid_out(byte_valid)
);


// FIFO instancja
/*
fifo #(
    .B(8), // number of bits in a word
    .W(4)  // number of address bits
) fifo_inst (
    .clk(clk),
    .reset(rst),
    .wr(byte_valid),
    .w_data(byte_data),
    .r_data(data_out)
);*/

shift_buffer shift_buffer_inst(
    .clk(clk),
    .rst(rst),
    .buffer_valid_in_l(byte_valid),
    .buffer_data_in_l(byte_data),
    .buffer_ready_out_l(buffer_ready),
    .frame_ready_in_r(module_data_ready_in),
    .frame_data_out_r(module_data_out),
    .frame_valid_out_r(module_data_valid_out)
);


endmodule
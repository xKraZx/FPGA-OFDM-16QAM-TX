
module data_receiver_module 
#(
    parameter CLK_FREQ = 50000000,
    parameter BAUD_RATE = 9600
)
(
    input  logic clk,
    input  logic rst,
    input  logic rx,

    // Interface to OFDM block
    output logic [7:0]   data_out,   
    output logic         data_ready, // sygnał informujący, że dane gotowe
    input  logic         data_received // sygnał, że OFDM przyjął dane
);

// Wewnętrzne sygnały
logic [7:0] byte_data;
logic       byte_valid;
logic       buffer_ready;


// UART Handler instancja
uart_handler uart_inst 
(
    .clk(clk),
    .rst(rst),
    .rx(rx),
    .received_byte(byte_data),
    .byte_valid(byte_valid)
);


// FIFO instancja
fifo #(
    .B(8), // number of bits in a word
    .W(4)  // number of address bits
) fifo_inst (
    .clk,
    .reset(rst),
    .wr(byte_valid),
    .w_data(byte_data),
    .r_data(data_out)
);


endmodule
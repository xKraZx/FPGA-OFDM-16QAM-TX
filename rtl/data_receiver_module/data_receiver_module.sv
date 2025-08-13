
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
    input  logic         data_received, // sygnał, że OFDM przyjął dane
    output logic [23:0][7:0]   data_out,   
    output logic         data_ready // sygnał informujący, że dane gotowe
);

// Wewnętrzne sygnały
logic [7:0] byte_data;
logic       byte_valid;
logic       buffer_ready;


// UART Handler instancja
uart_handler #(
    .BAUD_RATE(BAUD_RATE),
    .CLK_FREQ(CLK_FREQ)
)
uart_inst 
(
    .clk(clk),
    .rst(rst),
    .rx(rx),
    .ok_to_send(buffer_ready),
    .byte_to_send(byte_data),
    .byte_valid(byte_valid)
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
    .valid_in(byte_valid),
    .data_in(byte_data),
    .frame_received(data_received),
    .frame_out(data_out),
    .frame_ready(data_ready),
    .buffer_ready(buffer_ready)
);


endmodule
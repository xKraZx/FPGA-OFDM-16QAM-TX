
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
logic [7:0] rx_data;
logic       byte_valid;
logic       buffer_ready;


// UART Handler instancja
uart_handler 
#(
    .CLK_FREQ(CLK_FREQ),
    .BAUD_RATE(BAUD_RATE)
) 
uart_inst 
(
    .clk(clk),
    .rst(rst),
    .rx(rx),
    .rx_data(rx_data),
    .byte_valid(byte_valid),
    .buffer_ready(buffer_ready)
);


// FIFO instancja
fifo fifo_inst 
(
    .clk(clk),
    .rst(rst),
    .data_in(rx_data),
    .write_en(byte_valid),
    .read_en(data_received),
    .data_out(data_out),
    .data_ready(data_ready),
    .buffer_ready(buffer_ready)
);


endmodule
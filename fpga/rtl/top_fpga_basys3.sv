
module top_fpga_basys3 
(
    input  logic        clk,
    input  logic        btnC,

    input  logic        RsRx,

    output logic  [7:0]   JA,
    output logic  [7:0]   JXADC,
    output logic  [7:0]   JB,
    output logic  [7:0]   JC
);

    logic [23:0][7:0] data;
    logic             data_valid, data_ready;
    logic [15:0]      re_data, im_data;

    logic rst_n, uart_rx, locked;
    logic clk_100Mhz, clk_20Mhz;

    assign rst_n = btnC || ~locked;
    assign uart_rx = RsRx;
    assign {JA, JXADC} = re_data;
    assign {JB, JC} = im_data;

    reg [1:0] rst_sync;
    always @(posedge clk_20Mhz or negedge rst_n) begin
        if (!rst_n)
            rst_sync <= 2'b11;   // wymuszamy reset przez 2 takty
        else
            rst_sync <= {rst_sync[0], 1'b0};
    end
    
    wire local_reset = rst_sync[1];
    

clk_gen clk_gen_u
(
    .clk_in(clk),
    .clk_100Mhz(clk_100Mhz),
    .clk_20Mhz(clk_20Mhz),
    .locked(locked)
);

data_receiver_module 
#(
    .CLK_FREQ(100_000_000),
    .BAUD_RATE(115200)
) 
data_receiver_u
(
    .clk(clk_100Mhz),
    .rst(local_reset),
    .rx(uart_rx),
    .module_data_out(data),
    .module_data_ready_in(data_ready),
    .module_data_valid_out(data_valid)
);

ofdm_module ofdm_u
(
    .clk_100Mhz(clk_100Mhz),
    .clk_20Mhz(clk_20Mhz),
    .rst(local_reset),
    .module_data_in(data),
    .module_data_valid_in(data_valid),
    .module_data_ready_out(data_ready),
    .module_re_out(re_data),
    .module_im_out(im_data)
);

endmodule

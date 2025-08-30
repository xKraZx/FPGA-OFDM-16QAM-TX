
module top_fpga_basys3 
(
    input  logic        clk,
    input  logic        btnC,

    input  logic        RsRx,
    output logic        RsTx,

    output logic  [7:0]   JB_8bit_DAC_re,
    output logic  [7:0]   JC_8bit_DAC_im,
    output logic          Sig_Trigger
);

    logic [23:0][7:0] data;
    logic             data_valid, data_ready, data_trigger;
    logic [15:0]      re_data, im_data;
    logic [7:0]       dac_re_data, dac_im_data;

    logic rst, uart_rx, uart_tx, locked;
    logic clk_100Mhz, clk_20Mhz;

    assign rst = btnC || ~locked;
    assign uart_rx = RsRx;
    assign RsTx = uart_tx;

    assign JB_8bit_DAC_re = dac_re_data;
    assign JC_8bit_DAC_im = dac_im_data;
    assign Sig_Trigger = data_trigger;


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
    .rst(rst),
    .rx(uart_rx),
    .module_data_out(data),
    .module_data_ready_in(data_ready),
    .module_data_valid_out(data_valid)
);

ofdm_module ofdm_u
(
    .clk_100Mhz(clk_100Mhz),
    .clk_20Mhz(clk_20Mhz),
    .rst(rst),
    .module_data_in(data),
    .module_data_valid_in(data_valid),
    .module_data_ready_out(data_ready),
    .module_re_out(re_data),
    .module_im_out(im_data),
    .module_data_valid_out(data_trigger),
    .ifft_overflow()
);

dac_scaler scaler_inst
(
    .re_data_in(re_data),
    .im_data_in(im_data),
    .dac_re_data_out(dac_re_data),
    .dac_im_data_out(dac_im_data)
);

loopback_module loopback_inst
(
    .clk(clk_20Mhz),
    .rst(rst),
    .data({dac_re_data, dac_im_data}),
    .valid(data_trigger),
    .tx(uart_tx)
);

endmodule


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

    axi4stream_if #(.DATA_WIDTH(192)) receiver2ofdm();
    re_im_data_if #(.DATA_WIDTH(16))  re_im_raw();
    re_im_data_if #(.DATA_WIDTH(8))  re_im_scaled();

    logic data_trigger;

    logic rst, uart_rx, uart_tx, locked;
    logic clk_100Mhz, clk_20Mhz;

    assign rst = btnC || ~locked;
    assign uart_rx = RsRx;
    assign RsTx = uart_tx;

    assign JB_8bit_DAC_re = re_im_scaled.data_re;
    assign JC_8bit_DAC_im = re_im_scaled.data_im;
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
    .out(receiver2ofdm)
);

ofdm_module ofdm_u
(
    .clk_100Mhz(clk_100Mhz),
    .clk_20Mhz(clk_20Mhz),
    .rst(rst),
    .in(receiver2ofdm),
    .out(re_im_raw),
    .module_data_valid_out(data_trigger),
    .ifft_overflow()
);

dac_scaler scaler_inst
(
    .in(re_im_raw),
    .out(re_im_scaled)
);

loopback_module loopback_inst
(
    .clk(clk_20Mhz),
    .rst(rst),
    .data({re_im_scaled.data_re, re_im_scaled.data_im}),
    .valid(data_trigger),
    .tx(uart_tx)
);

endmodule

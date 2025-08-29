`timescale 1ns / 1ps

module ofdm_module_tb;

    logic         clk_100Mhz;
    logic         clk_20Mhz;
    logic         rst;

    logic [191:0]   module_data_in;
    logic         module_data_valid_in;
    logic         module_data_ready_out;

    logic [15:0]  module_re_out;
    logic [15:0]  module_im_out;
    logic         sig_trigger;
    logic         ifft_debug;


    localparam CLK_PERIOD_100 = 10;
    localparam CLK_PERIOD_20 = 50;

    initial begin
        clk_100Mhz <= 0;
        clk_20Mhz <= 0;
    end
    always #(CLK_PERIOD_100/2)  clk_100Mhz = ~clk_100Mhz;   // 100 MHz
    always #(CLK_PERIOD_20/2) clk_20Mhz = ~clk_20Mhz;   // 20 MHz


    ofdm_module dut (
        .clk_100Mhz(clk_100Mhz),
        .clk_20Mhz(clk_20Mhz),
        .rst(rst),
    
        .module_data_in(module_data_in),
        .module_data_valid_in(module_data_valid_in),
        .module_data_ready_out(module_data_ready_out),
    
        .module_re_out(module_re_out),
        .module_im_out(module_im_out),
        .module_data_valid_out(sig_trigger),

        .ifft_overflow(ifft_debug)
    );

    logic [23:0][7:0] test_data;

    initial begin
        test_data = {
            8'h58, 8'h57, 8'h56, 8'h55, 8'h54, 8'h53, 8'h52, 8'h51,
            8'h50, 8'h4F, 8'h4E, 8'h4D, 8'h4C, 8'h4B, 8'h4A, 8'h49,
            8'h48, 8'h47, 8'h46, 8'h45, 8'h44, 8'h43, 8'h42, 8'h41
        };        
    end

    property no_overflow;
        @(posedge clk_20Mhz) ifft_debug == 0;
    endproperty
    
    // Sprawdzenie asercji
    assert property (no_overflow)
        else $error("Overflow!");
    

    initial begin
        $display("Start testu OFDM");
        rst = 1;
        module_data_in = '0;
        module_data_valid_in = 0;
        #(2*CLK_PERIOD_100);

        for (int i = 0; i < 24; i++) begin
            module_data_in[8*i +: 8] = test_data[i];
        end
        
        rst = 0;

        $display("Czekanie na ofdm");
        wait(module_data_ready_out == 1);

        $display("Wprowadzenie danych");
        module_data_valid_in=1;
        @(posedge clk_100Mhz);
        #CLK_PERIOD_100;
        module_data_valid_in=0;

        wait(sig_trigger);
        #(82 * CLK_PERIOD_20);
        $finish;
    end

    // Monitor
    initial begin
        $monitor($time, ": data_re=%h, data_im=%h",
                    module_re_out, module_im_out);
    end

endmodule

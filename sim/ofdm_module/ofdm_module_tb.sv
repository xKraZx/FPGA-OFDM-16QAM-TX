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
        .module_data_valid_out(sig_trigger)
    );


    initial begin
        $display("Start testu OFDM");
        rst = 1;
        module_data_in = '0;
        module_data_valid_in = 0;
        #(2*CLK_PERIOD_100);

        for (int i = 0; i < 48; i++) begin
            module_data_in[4*i +: 4] = i[3:0];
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

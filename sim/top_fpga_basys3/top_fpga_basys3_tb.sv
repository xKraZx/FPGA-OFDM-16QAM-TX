`timescale 1ns / 1ps

module top_fpga_basys3_tb;

    parameter CLK_PERIOD = 10;
    parameter CLK_PERIOD_20MHz = 50;
    parameter BAUD_RATE   = 115200;
    parameter BIT_PERIOD  = 1_000_000_000 / BAUD_RATE;

    logic        clk;
    logic        btnC;

    logic        RsRx;

    logic  [7:0]   JB_8bit_DAC_re;
    logic  [7:0]   JC_8bit_DAC_im;

    logic Sig_Trigger;

    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    top_fpga_basys3 dut (
        .clk,
        .btnC,
        .RsRx,
        .JB_8bit_DAC_re,
        .JC_8bit_DAC_im,
        .Sig_Trigger
    );

    task uart_send_byte(input [7:0] byte_to_send);
        integer i;
        begin
            // START bit (0)
            RsRx = 0;
            #(BIT_PERIOD);

            // DANE (LSB first)
            for (i = 0; i < 8; i++) begin
                RsRx = byte_to_send[i];
                #(BIT_PERIOD);
            end

            // STOP bit (1)
            RsRx = 1;
            #(BIT_PERIOD);
        end
    endtask

    logic [23:0][7:0] send_data;

    initial begin
        send_data = {
            8'hB7, 8'hB6, 8'hB5, 8'hB4, 8'hB3, 8'hB2, 8'hB1, 8'hB0,
            8'hAF, 8'hAE, 8'hAD, 8'hAC, 8'hAB, 8'hAA, 8'hA9, 8'hA8,
            8'hA7, 8'hA6, 8'hA5, 8'hA4, 8'hA3, 8'hA2, 8'hA1, 8'hA0
        };
    end

    initial begin
        $display("=== Start Testbench ===");

        RsRx = 1;
        btnC = 1;
        #(5 * CLK_PERIOD);

        btnC = 0;
        #(100);

        for (int i = 23; i >= 0; i--) begin
            $display("Sending: 0x%0h", send_data[i]);
            uart_send_byte(send_data[i]);
            #(BIT_PERIOD);
        end

        #(82*CLK_PERIOD_20MHz);
        $finish;

    end

    initial begin
        $monitor($time, ": rst=%0b, data_re=%h, data_im=%h",
                 btnC, JB_8bit_DAC_re, JC_8bit_DAC_im);
    end

endmodule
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
            8'h58, 8'h57, 8'h56, 8'h55, 8'h54, 8'h53, 8'h52, 8'h51,
            8'h50, 8'h4F, 8'h4E, 8'h4D, 8'h4C, 8'h4B, 8'h4A, 8'h49,
            8'h48, 8'h47, 8'h46, 8'h45, 8'h44, 8'h43, 8'h42, 8'h41
        };
    end

    initial begin
        $display("=== Start Testbench ===");

        RsRx = 1;
        btnC = 1;
        #(5 * CLK_PERIOD);

        btnC = 0;
        #(100);

        for (int i = 0; i <= 23; i++) begin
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
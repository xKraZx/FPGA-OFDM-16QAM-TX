`timescale 1ns / 1ps

module top_fpga_basys3_tb;

    parameter CLK_PERIOD = 10;
    parameter BAUD_RATE   = 115200;
    parameter BIT_PERIOD  = 1_000_000_000 / BAUD_RATE;

    logic        clk;
    logic        btnC;

    logic        RsRx;

    logic  [7:0]   JA;
    logic  [7:0]   JXADC;
    logic  [7:0]   JB;
    logic  [7:0]   JC;

    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    top_fpga_basys3 dut (
        .clk,
        .btnC,
        .RsRx,
        .JA,
        .JXADC,
        .JB,
        .JC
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

    logic [23:0][7:0] expected_data;

    initial begin
        expected_data = {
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
            $display("Sending: 0x%0h", expected_data[i]);
            uart_send_byte(expected_data[i]);
            #(BIT_PERIOD);
        end

    end

    initial begin
        $monitor($time, ": rst=%0b, data_re_h=%h, data_re_l=%h, data_im_h=%h, data_im_l=%h",
                 btnC, JA, JXADC, JB, JC);
    end

endmodule
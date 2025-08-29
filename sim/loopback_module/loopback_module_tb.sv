`timescale 1ns/1ps

module loopback_module_tb;

    // sygnały
    logic clk;
    logic rst;
    logic [15:0] data;
    logic valid;
    logic tx;

    localparam CLK_FREQ  = 20_000_000;
    localparam BAUD_RATE = 115200;
    localparam integer BIT_PERIOD = 1_000_000_000 / BAUD_RATE;

    loop_back_module #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) dut (
        .clk(clk),
        .rst(rst),
        .data(data),
        .valid(valid),
        .tx(tx)
    );

    initial clk = 0;
    always #25 clk = ~clk;

    initial begin
        rst   = 1;
        valid = 0;
        data  = 16'h0000;

        #2000;
        rst = 0;
        #100;

        for (int i = 0; i < 80; i++) begin
            @(posedge clk);
            $display(i);
            valid = 1;
            data  = 16'h0000 + i;
        end
        @(posedge clk);
        valid = 0;

        #20_000_000;

        $finish;
    end

    byte rx_byte;

    initial begin
        forever begin
            @(negedge tx);

            #(BIT_PERIOD);

            for (int i = 0; i < 8; i++) begin
                rx_byte[i] = tx;
                #(BIT_PERIOD);
            end

            #(BIT_PERIOD);

            $display("[%0t ns] UART received byte = %02h", $time, rx_byte);
        end
    end

endmodule

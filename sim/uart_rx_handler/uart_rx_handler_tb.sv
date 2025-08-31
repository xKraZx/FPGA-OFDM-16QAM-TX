//Krzysztof Waśko
`timescale 1ns / 1ps

module uart_rx_handler_tb;

    parameter CLK_FREQ_HZ = 100_000_000;    // 100 MHz
    parameter CLK_PERIOD = 10;
    parameter BAUD_RATE   = 115200;
    parameter BIT_PERIOD  = 1_000_000_000 / BAUD_RATE;

    logic clk;
    logic rst;
    logic rx;

    axi4stream_if out();

    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    uart_rx_handler #(
        .BAUD_RATE(BAUD_RATE),
        .CLK_FREQ(CLK_FREQ_HZ)
    )
    uart_inst
    (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .out(out)
    );


    task uart_send_byte(input [7:0] byte_to_send);
        integer i;
        begin
            // START bit (0)
            rx = 0;
            #(BIT_PERIOD);

            // DANE (LSB first)
            for (i = 0; i < 8; i++) begin
                rx = byte_to_send[i];
                #(BIT_PERIOD);
            end

            // STOP bit (1)
            rx = 1;
            #(BIT_PERIOD);
        end
    endtask

    initial begin
        $display("=== Start Testbench ===");

        rx = 1;
        rst = 1;
        out.tready = 0;
        #(5 * CLK_PERIOD);

        rst = 0;
        #(100);

        for (int i = 0; i < 24; i++) begin
            uart_send_byte(8'hA0 + i);
            $display("Byte_send: %0h", 8'hA0 + i);
            #(BIT_PERIOD);
        end

        rx = 1;
        #100

        out.tready = 1;

        for (int i = 0; i < 10; i++) begin
            wait (out.tvalid == 1);
            @(posedge clk);
            $display("Reception");
            $display("data_out = %h", out.tdata[0]);
            #(2*CLK_PERIOD);
        end

        out.tready = 0;

        #(100 * CLK_PERIOD);
        $display("=== End Testbench ===");
        $finish;
    end

endmodule
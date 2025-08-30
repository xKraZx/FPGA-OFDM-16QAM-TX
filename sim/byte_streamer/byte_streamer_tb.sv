`timescale 1ns/1ps

module byte_streamer_tb;

    logic clk;
    logic rst;
    logic data_in_valid;
    logic [15:0] data_in;
    logic data_out_valid;
    logic data_out_ready;
    logic [7:0] data_out;

    byte_streamer #(.NBYTES_IN(2), .NWORDS(3)) dut (
        .clk(clk),
        .rst(rst),
        .data_in_valid(data_in_valid),
        .data_in(data_in),
        .data_out_valid(data_out_valid),
        .data_out_ready(data_out_ready),
        .data_out(data_out)
    );

    initial clk = 0;
    always #25 clk = ~clk; // 20 MHz

    initial begin
        $display("=== Start Testbench ===");
        rst = 1;
        data_in_valid = 0;
        data_in = 16'h0000;
        data_out_ready = 1;

        #200;
        rst = 0;

        @(posedge clk);
        data_in = 16'hA1B2;
        data_in_valid = 1;
        @(posedge clk);
        data_in = 16'hC3D4;
        @(posedge clk);
        data_in = 16'hC3D4;
        @(posedge clk);
        data_in_valid = 0;

        #1000;

        $display("=== End Testbench ===");
        $finish;
    end

    always_ff @(posedge clk) begin
        if (data_out_valid && data_out_ready) begin
            $display("[%0t] data_out = %02h", $time, data_out);
        end
    end

endmodule
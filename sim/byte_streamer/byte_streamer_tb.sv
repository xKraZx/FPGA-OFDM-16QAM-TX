//Krzysztof Waśko
`timescale 1ns/1ps

module byte_streamer_tb;

    logic clk;
    logic rst;
    logic data_in_valid;
    logic [15:0] data_in;

    axi4stream #(.DATA_WIDTH(8)) out();

    byte_streamer #(.NBYTES_IN(2), .NWORDS(3)) dut (
        .clk(clk),
        .rst(rst),
        .data_in_valid(data_in_valid),
        .data_in(data_in),
        .out(out)
    );

    initial clk = 0;
    always #25 clk = ~clk; // 20 MHz

    initial begin
        $display("=== Start Testbench ===");
        rst = 1;
        data_in_valid = 0;
        data_in = 16'h0000;
        out.tready = 1;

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
        if (out.tdata[0] && out.tready) begin
            $display("[%0t] Wyjsciowy tdata = %02h", $time, out.tdata);
        end
    end

endmodule
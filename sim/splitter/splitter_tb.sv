//Krzysztof Waśko
`timescale 1ns/1ps

module splitter_tb;
    logic clk;
    logic rst;

    axi4stream_if #(.DATA_WIDTH(32))  in();
    logic [15:0] data_re;
    logic [15:0] data_im;


    splitter dut (
        .clk(clk),
        .rst(rst),
        .in(in),
        .data_re(data_re),
        .data_im(data_im)
    );

    localparam CLK_PERIOD = 10;

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk; // 100 MHz


    initial begin
        rst = 1;
        in.tvalid = 0;
        in.tdata[0]  = 32'd0;

        #(2 * CLK_PERIOD);
        rst = 0;

        
        #20;
        wait(in.tready);

        // Pierwszy zestaw
        in.tvalid = 1;
        in.tdata[0]  = 32'hABCD1234;
        #10;

        // Drugi zestaw
        in.tdata[0]  = 32'hFACEBEEF;
        #10;

        in.tvalid = 0;
        #20;

        // Trzeci zestaw
        in.tvalid = 1;
        in.tdata[0]  = 32'h11223344;
        #10;

        #50;
        $finish;
    end

    initial begin
        $monitor($time, ": rst=%0b, tvalid=%0b, tdata=%h, data_re=%h, data_im=%h",
                 rst, in.tvalid, in.tdata[0], data_re, data_im);
    end

endmodule

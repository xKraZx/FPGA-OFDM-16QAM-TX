`timescale 1ns/1ps

module splitter_tb;
    logic clk;
    logic rst;

    logic         s_axis_tvalid;
    logic         s_axis_tready;
    logic [31:0]  s_axis_tdata;
    logic         s_axis_tlast;

    logic [15:0] data_re;
    logic [15:0] data_im;


    splitter dut (
        .clk(clk),
        .rst(rst),
        .s_axis_tvalid(s_axis_tvalid),
        .s_axis_tready(s_axis_tready),
        .s_axis_tdata(s_axis_tdata),
        .s_axis_tlast(s_axis_tlast),
        .data_re(data_re),
        .data_im(data_im)
    );

    localparam CLK_PERIOD = 10;

    // Clock generation
    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk; // 100 MHz


    initial begin
        // Init
        rst = 1;
        s_axis_tvalid = 0;
        s_axis_tdata  = 32'd0;
        s_axis_tlast  = 0;

        #(2 * CLK_PERIOD);
        rst = 0;

        
        #20;
        wait(s_axis_tready);

        // Pierwszy zestaw
        s_axis_tvalid = 1;
        s_axis_tdata  = 32'hABCD1234;
        #10;

        // Drugi zestaw
        s_axis_tdata  = 32'hFACEBEEF;
        #10;

        s_axis_tvalid = 0;
        #20;

        // Trzeci zestaw
        s_axis_tvalid = 1;
        s_axis_tdata  = 32'h11223344;
        s_axis_tlast  = 1;
        #10;

        #50;
        $finish;
    end

    // Monitor
    initial begin
        $monitor($time, ": rst=%0b, tvalid=%0b, tdata=%h, data_re=%h, data_im=%h",
                 rst, s_axis_tvalid, s_axis_tdata, data_re, data_im);
    end

endmodule

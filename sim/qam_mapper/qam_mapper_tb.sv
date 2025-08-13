`timescale 1ns / 1ps

module qam_mapper_tb;

    localparam CLK_PERIOD = 10;

    logic clk;
    logic rst;
    logic [3:0] data_in;     
    logic symbols_received;
    logic [15:0] qam_re [0:47];
    logic [15:0] qam_im [0:47];
    logic data_received;
    logic symbols_ready;
    logic [191:0] data_to_map;
    logic data_ready;

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    qam_mapper uut (
        .clk(clk),
        .rst(rst),
        .data_to_map(data_to_map),
        .data_ready(data_ready),
        .qam_re(qam_re),
        .qam_im(qam_im),
        .symbols_ready(symbol_ready),
        .symbols_received(symbols_received),
        .data_received(data_received)
    );

    reg [31:0] i;

    initial begin
        $display("Start testu QAM_MAPPER");
        rst = 1;
        data_to_map = '0;
        data_ready = 0;
        symbols_received = 0;
        #(2*CLK_PERIOD);
        rst = 0;

        for (i = 0; i < 24; i++) begin
            data_to_map[4*i +: 4] = i[3:0];
        end

        data_ready=1;
        @(posedge clk);
        data_ready=0;

        $display("qam_re[0]=%0d qam_im[0]=%0d", qam_re[0], qam_im[0]);
        $display("qam_re[1]=%0d qam_im[1]=%0d", qam_re[1], qam_im[1]);
    
        #(20*CLK_PERIOD);
        $display("Koniec testu QAM_MAPPER");
        $stop;
    end

endmodule

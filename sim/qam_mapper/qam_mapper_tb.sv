`timescale 1ns / 1ps

module qam_mapper_tb;

    localparam CLK_PERIOD = 10;

    logic clk;
    logic rst;
    logic [3:0] data_in;     
    logic valid_in;
    logic signed [15:0] qam_re;
    logic signed [15:0] qam_im;
    logic valid_out;

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    qam_mapper uut (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .valid_in(valid_in),
        .qam_re(qam_re),
        .qam_im(qam_im),
        .valid_out(valid_out)
    );

    initial begin
        $display("Start testu QAM_MAPPER");
        rst = 1;
        valid_in = 0;
        data_in = 4'b0000;
        #(2*CLK_PERIOD);
        rst = 0;


        repeat (16) begin
            @(posedge clk);
            data_in = $random;
            valid_in = 1;
        end

        @(posedge clk);
        valid_in = 0;

        #(10*CLK_PERIOD);
        $display("Koniec testu QAM_MAPPER");
        $stop;
    end

endmodule

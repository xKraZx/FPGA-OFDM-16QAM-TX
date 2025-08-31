//Klaudia Włodarczyk
`timescale 1ns / 1ps

module qam_tb;

    localparam CLK_PERIOD = 10;

    logic clk;
    logic rst; 
    logic [3:0]        bits_in;
    logic signed [15:0] i_out, q_out;

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    qam uut (
        .bits_in (bits_in),
        .i_out   (i_out),
        .q_out   (q_out)
    );

    reg [31:0] k;

    initial begin
        $display("Start testu QAM");

        for (k = 0; k < 16; k++) begin
          @(posedge clk);
          bits_in = k[3:0];
          #(1);
          $display("bits=%b -> I=%0d Q=%0d", bits_in, i_out, q_out);
        end

        #(10*CLK_PERIOD);
        $display("Koniec testu QAM");
        $stop;
    end

endmodule
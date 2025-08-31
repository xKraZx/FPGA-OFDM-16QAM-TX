//Klaudia Włodarczyk
`timescale 1ns / 1ps

function automatic signed [15:0] expected_i(input [3:0] sym);
    case (sym)
        4'b0000: expected_i = -31087;
        4'b0001: expected_i = -31087;
        4'b0011: expected_i = -31087;
        4'b0010: expected_i = -31087;

        4'b0100: expected_i = -10362;
        4'b0101: expected_i = -10362;
        4'b0111: expected_i = -10362;
        4'b0110: expected_i = -10362;

        4'b1100: expected_i =  10362;
        4'b1101: expected_i =  10362;
        4'b1111: expected_i =  10362;
        4'b1110: expected_i =  10362;

        4'b1000: expected_i =  31087;
        4'b1001: expected_i =  31087;
        4'b1011: expected_i =  31087;
        4'b1010: expected_i =  31087;

        default: expected_i = 0;
    endcase
endfunction

function automatic signed [15:0] expected_q(input [3:0] sym);
    case (sym)
        4'b0000: expected_q =  31087;
        4'b0001: expected_q =  10362;
        4'b0011: expected_q = -10362;
        4'b0010: expected_q = -31087;

        4'b0100: expected_q =  31087;
        4'b0101: expected_q =  10362;
        4'b0111: expected_q = -10362;
        4'b0110: expected_q = -31087;

        4'b1100: expected_q =  31087;
        4'b1101: expected_q =  10362;
        4'b1111: expected_q = -10362;
        4'b1110: expected_q = -31087;

        4'b1000: expected_q =  31087;
        4'b1001: expected_q =  10362;
        4'b1011: expected_q = -10362;
        4'b1010: expected_q = -31087;

        default: expected_q = 0;
    endcase
endfunction


module qam_mapper_tb;

    localparam CLK_PERIOD = 10;

    logic clk;
    logic rst;

    axi4stream_if #(.DATA_WIDTH(192)) in();
    axi4stream_if #(.DATA_WIDTH(32), .DATA_DEPTH(48)) out();

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    qam_mapper dut (
        .clk(clk),
        .rst(rst),
        .in(in),
        .out(out)
    );

    logic [31:0] i;

    logic [23:0][7:0] test_data = {
        8'h58, 8'h57, 8'h56, 8'h55, 8'h54, 8'h53, 8'h52, 8'h51,
        8'h50, 8'h4F, 8'h4E, 8'h4D, 8'h4C, 8'h4B, 8'h4A, 8'h49,
        8'h48, 8'h47, 8'h46, 8'h45, 8'h44, 8'h43, 8'h42, 8'h41
    };

    initial begin
        $display("Start testu QAM_MAPPER");
        rst = 1;
        in.tdata[0] = 0;
        in.tvalid = 0;
        out.tready = 0;
        #(2*CLK_PERIOD);
        rst = 0;

        in.tdata[0] = test_data;

        $display("Czekanie na qam_mapper");
        wait(in.tready == 1);

        $display("Wprowadzenie danych");
        in.tvalid=1;
        @(posedge clk);
        #CLK_PERIOD;
        in.tvalid=0;

        $display("Oczekiwanie na symbole");
        wait(out.tvalid == 1);

        for (i = 0; i < 48; i++) begin
            $display("qam_re[%0d]=%0d qam_im[%0d]=%0d", i, out.tdata[i][15:0], i, out.tdata[i][31:16]);
            assert (out.tdata[i][15:0] == expected_i(in.tdata[0][4*i +: 4]) &&
                    out.tdata[i][31:16] == expected_q(in.tdata[0][4*i +: 4]))
                else $error("Error dla symbolu %0d: qam_re=%0d qam_im=%0d",
                            i, out.tdata[i][15:0], out.tdata[i][31:16]);
        end

        out.tready=1;
        @(posedge clk);
        out.tready=0;
    
        #(20*CLK_PERIOD);
        $display("Koniec testu QAM_MAPPER");
        $stop;
    end

endmodule

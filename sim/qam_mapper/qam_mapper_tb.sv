`timescale 1ns / 1ps

module qam_mapper_tb;

    localparam CLK_PERIOD = 10;

    logic clk;
    logic rst;

    logic [191:0]   data_to_map;
    logic         data_valid;
    logic         data_ready; 

    logic signed [15:0]  qam_re [0:47];
    logic signed [15:0]  qam_im [0:47];
    logic         symbols_valid;
    logic         symbols_ready;

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    qam_mapper dut (
        .clk(clk),
        .rst(rst),
        .data_to_map_in_l(data_to_map),
        .data_valid_in_l(data_valid),
        .data_ready_out_l(data_ready), 
    
        .qam_re_out_r(qam_re),
        .qam_im_out_r(qam_im),
        .symbols_valid_out_r(symbols_valid),
        .symbols_ready_in_r(symbols_ready)
    );

    reg [31:0] i;

    initial begin
        $display("Start testu QAM_MAPPER");
        rst = 1;
        data_to_map = '0;
        data_valid = 0;
        symbols_ready = 0;
        #(2*CLK_PERIOD);
        rst = 0;

        for (i = 0; i < 48; i++) begin
            data_to_map[4*i +: 4] = i[3:0];
        end

        $display("Czekanie na qam_mapper");
        wait(data_ready == 1);

        $display("Wprowadzenie danych");
        data_valid=1;
        @(posedge clk);
        #CLK_PERIOD;
        data_valid=0;

        $display("Oczekiwanie na symbole");
        wait(symbols_valid == 1);

        for (i = 0; i < 48; i++) begin
            $display("qam_re[0]=%0d qam_im[0]=%0d", qam_re[i], qam_im[i]);
        end

        symbols_ready=1;
        @(posedge clk);
        symbols_ready=0;
    
        #(20*CLK_PERIOD);
        $display("Koniec testu QAM_MAPPER");
        $stop;
    end

endmodule

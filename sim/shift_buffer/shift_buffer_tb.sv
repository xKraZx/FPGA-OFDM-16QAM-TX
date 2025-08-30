`timescale 1ns / 1ps

module shift_buffer_tb;

    localparam CLK_PERIOD = 10;
    localparam DATA_COUNT = 24;

    logic clk;
    logic rst;
    logic [7:0]  buffer_data_in_l;
    logic        buffer_valid_in_l;
    logic        buffer_ready_out_l;

    logic        frame_ready_in_r;
    logic [DATA_COUNT-1:0][7:0] frame_data_out_r;
    logic        frame_valid_out_r;

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    shift_buffer #(DATA_COUNT) dut (
        .clk(clk),
        .rst(rst),
        .buffer_data_in_l(buffer_data_in_l),
        .buffer_valid_in_l(buffer_valid_in_l),
        .buffer_ready_out_l(buffer_ready_out_l),
        .frame_ready_in_r(frame_ready_in_r),
        .frame_data_out_r(frame_data_out_r),
        .frame_valid_out_r(frame_valid_out_r)
    );

    initial begin
        $display("Start testu SHIFT_BUFFER");

        rst = 1;
        buffer_data_in_l = 0;
        buffer_valid_in_l = 0;
        frame_ready_in_r = 0;
        #(2*CLK_PERIOD);
        rst = 0;

        repeat (DATA_COUNT) begin
            @(posedge clk);
            if (buffer_ready_out_l) begin
                buffer_data_in_l = $random;
                buffer_valid_in_l = 1;
            end else begin
                buffer_valid_in_l = 0;
            end
        end

        wait (frame_valid_out_r == 1);
        $display("Odebrano ramkę: %p", frame_data_out_r);

        @(posedge clk);
        frame_ready_in_r = 1;
        @(posedge clk);
        frame_ready_in_r = 0;

        #(10*CLK_PERIOD);
        $display("Koniec testu SHIFT_BUFFER");
        $stop;
    end

endmodule

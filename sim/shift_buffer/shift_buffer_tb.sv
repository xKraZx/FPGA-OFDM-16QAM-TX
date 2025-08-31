//Klaudia Włodarczyk
`timescale 1ns / 1ps

module shift_buffer_tb;

    localparam CLK_PERIOD = 10;
    localparam DATA_COUNT = 24;

    logic clk;
    logic rst;
    axi4stream_if in();
    axi4stream_if # (.DATA_WIDTH(DATA_COUNT*8)) out();

    logic [DATA_COUNT-1:0][7:0] data;
    assign data = out.tdata[0];

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    shift_buffer #(DATA_COUNT) dut (
        .clk(clk),
        .rst(rst),
        .in(in),
        .out(out)
    );

    initial begin
        $display("Start testu SHIFT_BUFFER");

        rst = 1;
        in.tdata = '{0};
        in.tvalid = 0;
        out.tready = 0;
        #(2*CLK_PERIOD);
        rst = 0;

        repeat (DATA_COUNT) begin
            @(posedge clk);
            if (in.tready) begin
                in.tdata = '{$random};
                in.tvalid = 1;
            end else begin
                in.tvalid = 0;
            end
        end

        wait (out.tvalid == 1);
        $display("Odebrano ramkę: %p", data);

        @(posedge clk);
        out.tready = 1;
        @(posedge clk);
        out.tready = 0;

        #(10*CLK_PERIOD);
        $display("Koniec testu SHIFT_BUFFER");
        $stop;
    end

endmodule

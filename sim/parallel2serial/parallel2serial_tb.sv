`timescale 1ns / 1ps

module parallel2serial_tb;

  localparam int N = 64;
  localparam int W = 32;
  localparam int CLK_PERIOD = 10;

  logic clk;
  logic rst;

  logic                 valid_in_l;
  logic                 ready_out_l;
  logic [W-1:0]         data_in_l [0:N-1];

  logic                 valid_out_r;
  logic                 ready_in_r;
  logic [W-1:0]         data_out_r;
  logic                 last_out_r;

  initial clk = 1'b0;
  always #(CLK_PERIOD/2) clk = ~clk;

  parallel2serial #(
    .N(N),
    .W(W)
  ) dut (
    .clk        (clk),
    .rst        (rst),
    .valid_in_l (valid_in_l),
    .ready_out_l(ready_out_l),
    .data_in_l  (data_in_l),
    .valid_out_r(valid_out_r),
    .ready_in_r (ready_in_r),
    .data_out_r (data_out_r),
    .last_out_r (last_out_r)
  );

  task automatic init_frame();
    int i;
    begin
      for (i = 0; i < N; i++) begin
        logic signed [15:0] re = i;
        logic signed [15:0] im = -i;
        data_in_l[i] = {re[15:0], im[15:0]};
      end
    end
  endtask

  task automatic push_parallel_frame_once();
    begin
      @(posedge clk);
      while (!ready_out_l) @(posedge clk);

      valid_in_l = 1'b1;
      @(posedge clk); 
      valid_in_l = 1'b0;
    end
  endtask

  task automatic drive_ready_with_backpressure();
    int k = 0;
    begin
      ready_in_r = 1'b1;
      forever begin
        @(posedge clk);
        if (valid_out_r && ready_in_r) begin
          k++;
          if ((k % 7) == 0) begin
            ready_in_r = 1'b0;
            repeat (2) @(posedge clk);
            ready_in_r = 1'b1;
          end
        end
      end
    end
  endtask

  int out_count;
  int expect_idx;

  always_ff @(posedge clk) begin
    if (rst) begin
      out_count  <= 0;
      expect_idx <= 0;
    end else begin
      if (valid_out_r && ready_in_r) begin
        if (data_out_r !== data_in_l[expect_idx]) begin
          $error("Nieprawidłowość w bajcie %0d: otrzymano: 0x%08x oczekiwano: 0x%08x",
                  expect_idx, data_out_r, data_in_l[expect_idx]);
        end
        expect_idx <= expect_idx + 1;
        out_count  <= out_count  + 1;
      end
    end
  end

  initial begin
    $display("Start: parallel2serial_tb");

    rst         = 1'b1;
    valid_in_l  = 1'b0;
    ready_in_r  = 1'b1;
    init_frame();
    repeat (5) @(posedge clk);
    rst = 1'b0;

    fork
      drive_ready_with_backpressure();
    join_none

    push_parallel_frame_once();

    wait (last_out_r);
    @(posedge clk);
    #CLK_PERIOD;
    @(posedge clk);

    if (out_count != N) begin
      $error("Odebrano niewłaściwą liczbę bajtów: %0d (oczekiwano %0d)", out_count, N);
    end else begin
      $display("[OK] Odebrano %0d bajtów w poprawnej kolejności.", out_count);
    end

    $display("Koniec: parallel2serial_tb");
    $finish;
  end

endmodule

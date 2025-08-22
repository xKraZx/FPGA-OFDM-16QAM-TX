`timescale 1ns / 1ps

module ifft_wrapper_tb;

  localparam CLK_PERIOD = 10; 

  logic        clk;
  logic        rst;

  logic [31:0] frame_data_in_l;
  logic        frame_valid_in_l;
  logic        frame_ready_out_l;
  logic        frame_last_in_l;

  logic [31:0] ifft_data_out_r;
  logic        ifft_valid_out_r;
  logic        ifft_ready_in_r;
  logic        ifft_last_out_r;

  initial clk = 1'b0;
  always #(CLK_PERIOD/2) clk = ~clk;

  ifft_wrapper dut (
    .clk              (clk),
    .rst              (rst),
    .frame_data_in_l   (frame_data_in_l),
    .frame_ready_out_l (frame_ready_out_l),
    .frame_valid_in_l  (frame_valid_in_l),
    .frame_last_in_l   (frame_last_in_l),
    .ifft_data_out_r   (ifft_data_out_r),
    .ifft_valid_out_r  (ifft_valid_out_r),
    .ifft_ready_in_r   (ifft_ready_in_r),
    .ifft_last_out_r   (ifft_last_out_r)
  );

  logic [31:0] frame_mem [0:63];

  integer in_idx;
  integer out_count;

  task automatic send_axis_frame64();
    begin
      in_idx = 0;
      frame_valid_in_l = 1'b0;
      frame_last_in_l  = 1'b0;

      @(posedge clk);
      wait(frame_ready_out_l == 1'b1);
      $display("Wysyłanie ramki");
      for (in_idx = 0; in_idx < 64; in_idx++) begin
        frame_data_in_l  = frame_mem[in_idx];
        frame_last_in_l  = (in_idx == 63);
        frame_valid_in_l = 1'b1;

        do @(posedge clk);
        while (!(frame_valid_in_l && frame_ready_out_l));

        frame_valid_in_l = 1'b0;
        frame_last_in_l  = 1'b0;

        @(posedge clk); 
      end
      $display("Ramka wysłana");
    end
  endtask

  task automatic drive_output_ready_with_backpressure();
    integer k;
    begin
      k = 0;
      ifft_ready_in_r = 1'b1;
      forever begin
        @(posedge clk);
        if (ifft_valid_out_r && ifft_ready_in_r) begin
          k = k + 1;
          if ((k % 7) == 0) begin
            ifft_ready_in_r = 1'b0;
            repeat (2) @(posedge clk);
            ifft_ready_in_r = 1'b1;
          end
        end
      end
    end
  endtask

  always_ff @(posedge clk) begin
    if (rst) begin
      out_count <= 0;
    end else begin
      if (ifft_valid_out_r && ifft_ready_in_r) begin
        out_count <= out_count + 1;
      end
    end
  end

  task automatic init_frame_mem();
    integer i;
    logic signed [15:0] re, im;
    begin
      for (i = 0; i < 64; i++) begin
        re = i;      
        im = -i;      
        frame_mem[i] = {re[15:0], im[15:0]};
      end
    end
  endtask

  initial begin
    $display("Start: ifft_wrapper_tb");

    rst               = 1'b1;
    frame_data_in_l   = '0;
    frame_valid_in_l  = 1'b0;
    frame_last_in_l   = 1'b0;
    ifft_ready_in_r   = 1'b0;
    #(CLK_PERIOD * 20)
    rst = 1'b0;

    ifft_ready_in_r   = 1'b1;
    init_frame_mem();
    repeat (5) @(posedge clk);

    fork
      drive_output_ready_with_backpressure();
    join_none

    send_axis_frame64();

    wait (ifft_last_out_r == 1'b1);
    repeat (10) @(posedge clk);

    if (out_count < 64) begin
      $error("Odebrano mniej niż 64 bajty na wyjściu: %0d", out_count);
    end else begin
      $display("[OK] Wyjście wygenerowało >=64 bajtów (licznik=%0d) oraz TLAST.", out_count);
    end

    $display("Koniec: ifft_wrapper_tb");
    $finish;
  end

endmodule

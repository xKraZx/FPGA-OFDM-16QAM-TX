//Klaudia Włodarczyk
`timescale 1ns / 1ps

module ifft_wrapper_tb;

  localparam CLK_PERIOD = 10; 

  logic     clk;
  logic     rst;
  logic     ovflo;

  axi4stream_if #(.DATA_WIDTH(32))  in();
  axi4stream_if #(.DATA_WIDTH(32))  out();

  initial clk = 1'b0;
  always #(CLK_PERIOD/2) clk = ~clk;

  ifft_wrapper dut (
    .clk           (clk),
    .rst           (rst),
    .in            (in),
    .out           (out),
    .ifft_overflow (ovflo)
  );

  logic [31:0] frame_mem [0:63];

  integer in_idx;
  integer out_count;

  task automatic send_axis_frame64();
    begin
      in_idx = 0;
      in.tvalid = 1'b0;
      in.tlast  = 1'b0;

      @(posedge clk);
      wait(in.tready == 1'b1);
      $display("Wysyłanie ramki");
      for (in_idx = 0; in_idx < 64; in_idx++) begin
        in.tdata[0]  = frame_mem[in_idx];
        in.tlast  = (in_idx == 63);
        in.tvalid = 1'b1;

        do @(posedge clk);
        while (!(in.tvalid && in.tready));

        in.tvalid = 1'b0;
        in.tlast  = 1'b0;

        @(posedge clk); 
      end
      $display("Ramka wysłana");
    end
  endtask

  task automatic drive_output_ready_with_backpressure();
    integer k;
    begin
      k = 0;
      out.tready = 1'b1;
      forever begin
        @(posedge clk);
        if (out.tvalid && out.tready) begin
          k = k + 1;
          if ((k % 7) == 0) begin
            out.tready = 1'b0;
            repeat (2) @(posedge clk);
            out.tready = 1'b1;
          end
        end
      end
    end
  endtask

  always_ff @(posedge clk) begin
    if (rst) begin
      out_count <= 0;
    end else begin
      if (out.tvalid && out.tready) begin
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
        frame_mem[i] = {im[15:0], re[15:0]};
      end
    end
  endtask

  property overflow;
    @(posedge clk) ovflo == 0;
  endproperty

  assert property (overflow)
      else $error("Overflow!");

  initial begin
    $display("Start: ifft_wrapper_tb");

    rst               = 1'b1;
    in.tdata[0]   = '0;
    in.tvalid  = 1'b0;
    in.tlast   = 1'b0;
    out.tready   = 1'b0;
    #(CLK_PERIOD * 20)
    rst = 1'b0;

    out.tready   = 1'b1;
    init_frame_mem();
    repeat (5) @(posedge clk);

    fork
      drive_output_ready_with_backpressure();
    join_none

    send_axis_frame64();

    wait (out.tlast == 1'b1);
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

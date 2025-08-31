//Klaudia Włodarczyk
`timescale 1ns / 1ps

module ifft_frame_builder_tb;

  localparam CLK_PERIOD     = 10;
  localparam RES            = 16;
  localparam N_DATA         = 48;
  localparam N_GUARDS       = 12;
  localparam N_PILOTS       = 4;
  localparam N_SUBCARRIERS  = 64;
  localparam NUM_FRAMES     = 10;
  localparam TIMEOUT_CYC    = 1000;

  logic clk;
  logic rst;

  axi4stream_if #(.DATA_WIDTH(32), .DATA_DEPTH(48)) in();
  axi4stream_if #(.DATA_WIDTH(32), .DATA_DEPTH(64)) out();

  initial clk = 1'b0;
  always #(CLK_PERIOD/2) clk = ~clk;

  ifft_frame_builder dut (
    .clk   (clk),
    .rst   (rst),
    .in    (in),
    .out   (out)
  );

  localparam int GUARD_NULL_IDX [0:N_GUARDS-1] = '{
     32, 33, 34, 35, 36, 37,   0, 27, 28, 29, 30, 31
  };

  localparam int PILOT_IDX [0:N_PILOTS-1] = '{
     43, 57, 7, 21
  };

  localparam int DATA_IDX [0:47] = '{
    38, 39, 40, 41, 42,           // -26 … -22
    44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56,  // -20 … -8
    58, 59, 60, 61, 62, 63,        // -6 … -1
    1,  2,  3,  4,  5,  6,      // +1 … +6
    8,  9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20,  // +8 … +20
    22, 23, 24, 25, 26           // +22 … +26
};

  property p_symbols_to_frame;
    @(posedge clk) disable iff (rst)
      (in.tvalid && in.tready) |=> ##[1:TIMEOUT_CYC] out.tvalid;
  endproperty
  assert property (p_symbols_to_frame)
    else $fatal(1, "[ASSERT] Brak out.tvalid po valid/ready wejścia (timeout %0d cykli)", TIMEOUT_CYC);

  generate
    genvar gi;
    for (gi = 0; gi < N_GUARDS; gi++) begin : GUARD_ASSERTS
      property guard_zero_p;
        @(posedge clk) disable iff (rst)
          out.tvalid |-> (out.tdata[GUARD_NULL_IDX[gi]] == {2*RES{1'd0}});
      endproperty
      assert property (guard_zero_p)
        else $error("ASSERT: Guard index %0d ≠ 0! Odczytano 0x%08x",
                    GUARD_NULL_IDX[gi], out.tdata[GUARD_NULL_IDX[gi]]);
    end
  endgenerate

  generate
    genvar pi;
    for (pi = 0; pi < N_PILOTS; pi++) begin : PILOT_ASSERTS
      property pilot_nonzero_p;
        @(posedge clk) disable iff (rst)
          out.tvalid |-> (out.tdata[PILOT_IDX[pi]] !== {2*RES{1'd0}});
      endproperty
      assert property (pilot_nonzero_p)
        else $warning("ASSERT: Pilot index %0d ma zero (0x%08x)",
                       PILOT_IDX[pi], out.tdata[PILOT_IDX[pi]]);
    end
  endgenerate

  int error_i = 0;

  generate
    genvar di;
    for (di = 0; di < N_DATA; di++) begin : DATA_ASSERTS
      property data_map_p;
        @(posedge clk) disable iff (rst)
          out.tvalid |-> 
            (out.tdata[DATA_IDX[di]] == in.tdata[di]);
      endproperty
      assert property (data_map_p)
        else begin
          error_i = error_i +1;
          $error("ASSERT: DATA idx=%0d (frame[%0d]) nie pasuje! Odczytano=0x%08x, oczekiwano={0x%04x,0x%04x}",
                    di, DATA_IDX[di], out.tdata[DATA_IDX[di]],
                    in.tdata[di][2*RES-1:RES], in.tdata[di][RES-1:0]);
        end
    end
  endgenerate

  task automatic send_random_frame_and_check(
    input  int frame_no
  );

    int i;
    int k;
    int idx;
    int t;
    bit guards_ok;

    begin
      $display("Frame: %d", frame_no);
      for (i = 0; i < N_DATA; i++) begin
        in.tdata[i] = $urandom;
      end

      in.tvalid = 1'b1;
      @(posedge clk);
      t=0;
      while (in.tready) begin
        @(posedge clk);
        t = t+1;
        if (t > TIMEOUT_CYC) begin
          $fatal(1, "[TIMEOUT] Brak wejsciowego tready przez %0d cykli", TIMEOUT_CYC);
        end
      end
      @(posedge clk);  
      in.tvalid = 1'b0;

      t = 0;
      while (!out.tvalid) begin
        @(posedge clk);
        t = t + 1;
        if (t > TIMEOUT_CYC) begin
          $fatal(1, "[TIMEOUT] Brak wyjsciowego tvalid przez %0d cykli po valid/ready wejścia", TIMEOUT_CYC);
        end
      end

      if (!out.tvalid)
        $fatal(1, "[ASSERT] out.tready nie może być 1 gdy out.tvalid=0");

      out.tready = 1'b1;
      @(posedge clk);
      out.tready = 1'b0;
    end
  endtask
  
  initial begin

    int f;

    $display("Start: ifft_frame_builder_tb");

    rst = 1'b1;
    in.tvalid = 1'b0;
    out.tready   = 1'b0;

    repeat (10) @(posedge clk);
    rst = 1'b0;

    for (f = 0; f < NUM_FRAMES; f = f + 1) begin
      send_random_frame_and_check(f);
    end
    $display("Liczba wszystkich bledow: %d", error_i);
    $display("Koniec: ifft_frame_builder_tb");
    $finish;
  end

endmodule

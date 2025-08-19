`timescale 1ns / 1ps

module ifft_frame_builder_tb;

  localparam CLK_PERIOD = 10;

  logic clk;
  logic rst;

  logic signed [15:0] qam_re_in_l [0:47];
  logic signed [15:0] qam_im_in_l [0:47];

  logic symbols_valid_in_l;
  logic symbols_ready_out_l;

  logic [31:0] frame_out_r [0:63];
  logic        frame_valid_out_r;
  logic        frame_ready_in_r;

  logic [31:0] frame_snap [0:63];

  initial clk = 1'b0;
  always #(CLK_PERIOD/2) clk = ~clk;

  ifft_frame_builder dut (
    .clk                 (clk),
    .rst                 (rst),
    .qam_re_in_l         (qam_re_in_l),
    .qam_im_in_l         (qam_im_in_l),
    .symbols_valid_in_l  (symbols_valid_in_l),
    .symbols_ready_out_l (symbols_ready_out_l),
    .frame_out_r         (frame_out_r),
    .frame_valid_out_r   (frame_valid_out_r),
    .frame_ready_in_r    (frame_ready_in_r)
  );

  localparam int GUARD_NULL_IDX [0:11] = '{
     32, 33, 34, 35, 36, 37,   0, 27, 28, 29, 30, 31
  };
  localparam int PILOT_IDX [0:3] = '{
     43, 57, 7, 21
  };
  localparam int DATA_IDX [0:47] = '{
            38, 39, 40, 41, 42,           // -26 … -22
            44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56,  // -20 … -8
            58, 59, 60, 61, 62, 63,        // -6 … -1
            1,  2,  3,  4,  5,  6,         // +1 … +6
            8,  9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20,  // +8 … +20
            22, 23, 24, 25, 26             // +22 … +26
  };

  task automatic load_qam_input();
    integer i;
    begin
      for (i = 0; i < 48; i++) begin
        qam_re_in_l[i] = 16'sd1000 + i;
        qam_im_in_l[i] = -(16'sd1000 + i);
      end
    end
  endtask

  task automatic handshake_symbols();
    begin
      symbols_valid_in_l = 1'b1;
      @(posedge clk);
      wait (symbols_ready_out_l == 1'b1);
      #CLK_PERIOD
      @(posedge clk);
      symbols_valid_in_l = 1'b0;
    end
  endtask

  task automatic snap_and_check_frame();
    integer i, j;
    bit guard_ok;
    begin
      $display("Odbior ramki");
      wait (frame_valid_out_r == 1'b1);

      for (i = 0; i < 64; i++) frame_snap[i] = frame_out_r[i];

      guard_ok = 1'b1;
      for (j = 0; j < 12; j++) begin
        if (frame_snap[GUARD_NULL_IDX[j]] !== 32'd0) begin
          $error("Guard index %0d nie jest zerem! Wartość = 0x%08x",
                  GUARD_NULL_IDX[j], frame_snap[GUARD_NULL_IDX[j]]);
          guard_ok = 1'b0;
        end
      end
      if (guard_ok) $display("[OK] Wszystkie pozycje guard są wyzerowane.");

      $display("Piloty (nie muszą być zerem): idx=%0d 0x%08x | idx=%0d 0x%08x | idx=%0d 0x%08x | idx=%0d 0x%08x",
                PILOT_IDX[0], frame_snap[PILOT_IDX[0]],
                PILOT_IDX[1], frame_snap[PILOT_IDX[1]],
                PILOT_IDX[2], frame_snap[PILOT_IDX[2]],
                PILOT_IDX[3], frame_snap[PILOT_IDX[3]]);

      $display("Przykładowe dane: idx=10 0x%08x, idx=20 0x%08x, idx=40 0x%08x, idx=50 0x%08x",
                frame_snap[10], frame_snap[20], frame_snap[40], frame_snap[50]);

      frame_ready_in_r = 1'b1;
      @(posedge clk);
      #CLK_PERIOD
      frame_ready_in_r = 1'b0;
    end
  endtask

  // Sprawdzenie poprawność ramki

  // 1. Guardy
  generate
    genvar gi;
    for (gi = 0; gi < 12; gi++) begin : GUARD_ASSERTS
      property guard_zero_p;
        @(posedge clk) disable iff (rst)
          frame_valid_out_r |-> (frame_out_r[GUARD_NULL_IDX[gi]] == 32'd0);
      endproperty
      assert property (guard_zero_p)
        else $error("ASSERT: Guard index %0d ≠ 0! Odczytano 0x%08x",
                    GUARD_NULL_IDX[gi], frame_out_r[GUARD_NULL_IDX[gi]]);
    end
  endgenerate

  // 2. Piloty
  generate
    genvar pi;
    for (pi = 0; pi < 4; pi++) begin : PILOT_ASSERTS
      property pilot_nonzero_p;
        @(posedge clk) disable iff (rst)
          frame_valid_out_r |-> (frame_out_r[PILOT_IDX[pi]] !== 32'd0);
      endproperty
      assert property (pilot_nonzero_p)
        else $warning("ASSERT: Pilot index %0d ma zero (0x%08x)",
                       PILOT_IDX[pi], frame_out_r[PILOT_IDX[pi]]);
    end
  endgenerate

  // 3. Mapowanie danych
  generate
    genvar di;
    for (di = 0; di < 48; di++) begin : DATA_ASSERTS
      property data_map_p;
        @(posedge clk) disable iff (rst)
          frame_valid_out_r |-> 
            (frame_out_r[DATA_IDX[di]] == { qam_re_in_l[di][15:0], qam_im_in_l[di][15:0] });
      endproperty
      assert property (data_map_p)
        else $error("ASSERT: DATA idx=%0d (frame[%0d]) nie pasuje! Odczytano=0x%08x, oczekiwano={0x%04x,0x%04x}",
                    di, DATA_IDX[di], frame_out_r[DATA_IDX[di]],
                    qam_re_in_l[di], qam_im_in_l[di]);
    end
  endgenerate
  
  initial begin
    $display("Start: ifft_frame_builder_tb");

    rst = 1'b1;
    symbols_valid_in_l = 1'b0;
    frame_ready_in_r   = 1'b0;

    $display("Pierwsza ramka");
    load_qam_input();
    #(5*CLK_PERIOD);
    rst = 1'b0;

    handshake_symbols();
    snap_and_check_frame();
    
    $display("Druga ramka");
    load_qam_input();
    qam_re_in_l[0] = 16'sd2000;
    qam_im_in_l[0] = -16'sd2000;
    handshake_symbols();
    snap_and_check_frame();

    #(20*CLK_PERIOD);
    $display("Koniec: ifft_frame_builder_tb");
    $finish;
  end

endmodule

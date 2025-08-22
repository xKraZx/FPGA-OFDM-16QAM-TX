`timescale 1ns / 1ps

module ifft_frame_builder_tb;

  localparam CLK_PERIOD = 10;
  localparam int N_SYMS       = 48;     
  localparam int N_POINTS     = 64;     
  localparam int AMP          = 8191;   
  localparam int NUM_FRAMES   = 10;      
  localparam int SEED0        = 32'hC0FFEE;
  localparam int TIMEOUT_CYC  = 1000;

  logic clk;
  logic rst;

  logic signed [15:0] qam_re_in_l [0:N_SYMS-1];
  logic signed [15:0] qam_im_in_l [0:N_SYMS-1];

  logic symbols_valid_in_l;
  logic symbols_ready_out_l;

  logic [31:0] frame_out_r [0:N_POINTS-1];
  logic        frame_valid_out_r;
  logic        frame_ready_in_r;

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

  localparam int N_GUARDS = 12;
  localparam int GUARD_NULL_IDX [0:N_GUARDS-1] = '{
     32, 33, 34, 35, 36, 37,   0, 27, 28, 29, 30, 31
  };

  localparam int N_PILOTS = 4;
  localparam int PILOT_IDX [0:N_PILOTS-1] = '{
     43, 57, 7, 21
  };

  localparam int DATA_IDX [0:47] = '{
    1,2,3,4,5,6,
    8,9,10,11,12,13,14,15,16,17,18,19,20,
    22,23,24,25,26,
    38,39,40,41,42,
    44,45,46,47,48,49,50,51,52,53,54,55,56,
    58,59,60,61,62,63
  };

  property p_symbols_to_frame;
    @(posedge clk) disable iff (rst)
      (symbols_valid_in_l && symbols_ready_out_l) |=> ##[1:TIMEOUT_CYC] frame_valid_out_r;
  endproperty
  assert property (p_symbols_to_frame)
    else $fatal(1, "[ASSERT] Brak frame_valid_out_r po valid/ready wejścia (timeout %0d cykli)", TIMEOUT_CYC);

  generate
    genvar gi;
    for (gi = 0; gi < N_GUARDS; gi++) begin : GUARD_ASSERTS
      property guard_zero_p;
        @(posedge clk) disable iff (rst)
          frame_valid_out_r |-> (frame_out_r[GUARD_NULL_IDX[gi]] == 32'd0);
      endproperty
      assert property (guard_zero_p)
        else $error("ASSERT: Guard index %0d ≠ 0! Odczytano 0x%08x",
                    GUARD_NULL_IDX[gi], frame_out_r[GUARD_NULL_IDX[gi]]);
    end
  endgenerate

  generate
    genvar pi;
    for (pi = 0; pi < N_PILOTS; pi++) begin : PILOT_ASSERTS
      property pilot_nonzero_p;
        @(posedge clk) disable iff (rst)
          frame_valid_out_r |-> (frame_out_r[PILOT_IDX[pi]] !== 32'd0);
      endproperty
      assert property (pilot_nonzero_p)
        else $warning("ASSERT: Pilot index %0d ma zero (0x%08x)",
                       PILOT_IDX[pi], frame_out_r[PILOT_IDX[pi]]);
    end
  endgenerate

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

  function automatic shortint rand_s16_from_random(ref int seed, input int amp);
    int r;
    int pos;
    begin
      r   = $random(seed);                   
      pos = (r < 0) ? -r : r;                 
      pos = pos % (2*amp + 1);                
      rand_s16_from_random = shortint'(pos - amp);
    end
  endfunction

  task automatic send_random_frame_and_check(
    inout int seed,     
    input  int amp,
    input  int frame_no
  );

    int i;
    int k;
    int idx;
    int t;
    bit guards_ok;

    begin
      for (i = 0; i < N_SYMS; i++) begin
        qam_re_in_l[i] = rand_s16_from_random(seed, amp);
        qam_im_in_l[i] = rand_s16_from_random(seed, amp);
      end


      symbols_valid_in_l = 1'b1;
      @(posedge clk);
      t=0;
      while (!symbols_ready_out_l);
        @(posedge clk);
        t = t+1;
        if (t > TIMEOUT_CYC) begin
          $fatal(1, "[TIMEOUT] Brak symbols_ready_out_l przez %0d cykli", TIMEOUT_CYC);
        end
      @(posedge clk);  
      symbols_valid_in_l = 1'b0;

      t = 0;
      while (!frame_valid_out_r) begin
        @(posedge clk);
        t = t + 1;
        if (t > TIMEOUT_CYC) begin
          $fatal(1, "[TIMEOUT] Brak frame_valid_out_r przez %0d cykli po valid/ready wejścia", TIMEOUT_CYC);
        end
      end

      if (!frame_valid_out_r)
        $fatal(1, "[ASSERT] frame_ready_in_r nie może być 1 gdy frame_valid_out_r=0");

      frame_ready_in_r = 1'b1;
      @(posedge clk);
      frame_ready_in_r = 1'b0;
    end
  endtask
  
  initial begin

    int f;
    int seed;

    $display("Start: ifft_frame_builder_tb");

    rst = 1'b1;
    symbols_valid_in_l = 1'b0;
    frame_ready_in_r   = 1'b0;
    seed = SEED0;

    repeat (10) @(posedge clk);
    rst = 1'b0;

    for (f = 0; f < NUM_FRAMES; f = f + 1) begin
      send_random_frame_and_check(seed, AMP, f);
    end
    
    $display("Koniec: ifft_frame_builder_tb");
    $finish;
  end

endmodule

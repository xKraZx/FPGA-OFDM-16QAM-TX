
module ofdm_module_tb;

  localparam int CLK_PERIOD   = 10;   
  localparam int BYTES_IN_FRM = 24;

  logic clk;
  logic rst;

  logic [191:0] module_data_in;
  logic         module_data_valid_in;
  logic         module_data_ready_out;

  logic  [7:0]  ofdm_out;
  logic         ofdm_valid;
  logic         ofdm_accepted;

  initial clk = 1'b0;
  always #(CLK_PERIOD/2) clk = ~clk;

  ofdm_module uut (
    .clk                   (clk),
    .rst                   (rst),
    .module_data_in        (module_data_in),
    .module_data_valid_in  (module_data_valid_in),
    .module_data_ready_out (module_data_ready_out),
    .ofdm_out              (ofdm_out),
    .ofdm_valid            (ofdm_valid),
    .ofdm_accepted         (ofdm_accepted)
  );

  logic [7:0] frame_bytes [0:BYTES_IN_FRM-1];

  int unsigned sample_cnt;
  byte         ofdm_samples [0:127];

  function automatic [191:0] pack24(input logic [7:0] b [0:23]);
    int i;
    reg [191:0] tmp;
    begin
      tmp = '0;
      for (i = 0; i < 24; i++) begin
        tmp[8*i +: 8] = b[i];
      end
      return tmp;
    end
  endfunction

  task automatic init_frame_bytes();
    int i;
    begin
      for (i = 0; i < BYTES_IN_FRM; i++) begin
        frame_bytes[i] = i[7:0];
      end
    end
  endtask

  task automatic send_frame_24B(input logic [7:0] bytes [0:23]);
    begin
      @(posedge clk);
      while (!module_data_ready_out) @(posedge clk);

      module_data_in       = pack24(bytes);
      module_data_valid_in = 1'b1;
      @(posedge clk);     
      module_data_valid_in = 1'b0;

      $display("[%0t] Wysłano ramkę 24B do ofdm_module.", $time);
    end
  endtask

  task automatic drive_ofdm_sink_with_backpressure();
    int k = 0;
    begin
      ofdm_accepted = 1'b1;
      forever begin
        @(posedge clk);
        if (ofdm_valid && ofdm_accepted) begin
          k++;
          if ((k % 13) == 0) begin
            ofdm_accepted = 1'b0;
            repeat (2) @(posedge clk);
            ofdm_accepted = 1'b1;
          end
        end
      end
    end
  endtask

  always_ff @(posedge clk) begin
    if (rst) begin
      sample_cnt <= 0;
    end else begin
      if (ofdm_valid && ofdm_accepted && (sample_cnt < ofdm_samples.size())) begin
        ofdm_samples[sample_cnt] <= ofdm_out;
        sample_cnt               <= sample_cnt + 1;
      end
    end
  end

  initial begin
    $display("Start: top_ofdm_module_tb");

    rst                   = 1'b1;
    module_data_in        = '0;
    module_data_valid_in  = 1'b0;
    ofdm_accepted         = 1'b1;
    sample_cnt            = 0;
    init_frame_bytes();

    repeat (5) @(posedge clk);
    rst = 1'b0;

    fork
      drive_ofdm_sink_with_backpressure();
    join_none

    send_frame_24B(frame_bytes);

    repeat (2000) @(posedge clk); 

    int i;
    int to_print = (sample_cnt < 16) ? sample_cnt : 16;
    for (i = 0; i < to_print; i++) begin
      $display("ofdm_samples[%0d] = 0x%02x", i, ofdm_samples[i]);
    end
    $display("Zebrano próbek: %0d", sample_cnt);

    if (sample_cnt == 0)
      $error("Brak danych na wyjściu ofdm_out/ofdm_valid.");
    else
      $display("[OK] Dane OFDM pojawiły się na wyjściu.");

    $display("Koniec: top_ofdm_module_tb");
    $stop;
  end

endmodule

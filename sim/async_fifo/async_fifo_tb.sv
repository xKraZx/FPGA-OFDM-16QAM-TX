//Krzysztof Waśko
`timescale 1ns/1ps

module async_fifo_tb;

  localparam DATA_WIDTH = 32;
  localparam NWORDS     = 64;

  localparam CLK_PERIOD_S = 10;
  localparam CLK_PERIOD_M = 50;

  logic s_clk = 0;
  logic m_clk = 0;
  logic rstn = 0;

  always #(CLK_PERIOD_S/2)  s_clk = ~s_clk;   // 100 MHz
  always #(CLK_PERIOD_M/2) m_clk = ~m_clk;   // 20 MHz

  logic                  s_axis_tvalid;
  logic                  s_axis_tready;
  logic [DATA_WIDTH-1:0] s_axis_tdata;
  logic                  s_axis_tlast;

  logic                  m_axis_tvalid;
  logic                  m_axis_tready;
  logic [DATA_WIDTH-1:0] m_axis_tdata;
  logic                  m_axis_tlast;

  async_fifo dut (
    .s_axis_aresetn (rstn),
    .s_axis_aclk    (s_clk),
    .s_axis_tvalid  (s_axis_tvalid),
    .s_axis_tready  (s_axis_tready),
    .s_axis_tdata   (s_axis_tdata),
    .s_axis_tlast   (s_axis_tlast),

    .m_axis_aclk    (m_clk),
    .m_axis_tvalid  (m_axis_tvalid),
    .m_axis_tready  (m_axis_tready),
    .m_axis_tdata   (m_axis_tdata),
    .m_axis_tlast   (m_axis_tlast)
  );

  int count = 0;

  initial begin
    #2000;
    rstn = 0;
    m_axis_tready = 0;
    s_axis_tvalid = 0;
    s_axis_tdata = 0;
    s_axis_tlast = 0;
    #CLK_PERIOD_S;
    rstn = 1;

    for (int i = 0; i < NWORDS; i++) begin
        s_axis_tvalid <= 1;
        s_axis_tdata  <= i;
        s_axis_tlast  <= (i == NWORDS-1);
        wait(s_axis_tready);
        #(CLK_PERIOD_S-1);
        @(posedge s_clk);
    end

    s_axis_tvalid = 0;

    forever begin
        @(posedge m_clk);
        m_axis_tready <= 1;
        if (m_axis_tvalid) begin
          count++;
          $display("%0t READ DATA = %h, LAST = %b", $time, m_axis_tdata, m_axis_tlast);
        end
        if (m_axis_tlast) begin
          $display("Data count: %d", count);
          $finish;
        end
      end

  end

endmodule

module splitter #(
    parameter bit        FORWARD_TLAST = 1'b1 
) (
    input  logic         clk,
    input  logic         rst,       

    input  logic         s_axis_tvalid,
    output logic         s_axis_tready,
    input  logic [31:0]  s_axis_tdata,
    input  logic         s_axis_tlast,

    output logic         m0_axis_tvalid,
    input  logic         m0_axis_tready,
    output logic [15:0]  m0_axis_tdata,
    output logic         m0_axis_tlast,

    output logic         m1_axis_tvalid,
    input  logic         m1_axis_tready,
    output logic [15:0]  m1_axis_tdata,
    output logic         m1_axis_tlast
);

    logic        hold_valid;
    logic [31:0] hold_data;
    logic        hold_last;

    wire [15:0] lo16 = hold_data[15:0];
    wire [15:0] hi16 = hold_data[31:16];

    assign s_axis_tready = (~hold_valid) || (m0_axis_tready && m1_axis_tready);

    assign m0_axis_tvalid = hold_valid;
    assign m1_axis_tvalid = hold_valid;

    assign m0_axis_tdata  = lo16;
    assign m1_axis_tdata  = hi16;

    assign m0_axis_tlast  = FORWARD_TLAST ? hold_last : 1'b0;
    assign m1_axis_tlast  = FORWARD_TLAST ? hold_last : 1'b0;

    always_ff @(posedge clk) begin
        if (rst) begin
            hold_valid <= 1'b0;
            hold_data  <= '0;
            hold_last  <= 1'b0;
        end else begin
            logic consumed = hold_valid && m0_axis_tready && m1_axis_tready;

            logic accept_in = s_axis_tvalid && s_axis_tready;

            unique case ({accept_in, consumed})
                2'b00: begin
                end
                2'b01: begin
                    hold_valid <= 1'b0;
                end
                2'b10: begin
                    hold_valid <= 1'b1;
                    hold_data  <= s_axis_tdata;
                    hold_last  <= s_axis_tlast;
                end
                2'b11: begin
                    hold_valid <= 1'b1;
                    hold_data  <= s_axis_tdata;
                    hold_last  <= s_axis_tlast;
                end
            endcase
        end
    end

endmodule

module ifft_wrapper #(
    parameter RES = 16
)(
    input  logic        clk,
    input  logic        rst,

    input  logic [(2*RES)-1:0] frame_data_in_l,
    output logic        frame_ready_out_l,
    input  logic        frame_valid_in_l,
    input logic         frame_last_in_l,

    output logic [(2*RES)-1:0] ifft_data_out_r,
    output logic        ifft_valid_out_r,
    input  logic        ifft_ready_in_r,
    output logic        ifft_last_out_r,
    output logic        ifft_overflow
);

    localparam W = RES * 2;

    localparam logic [5:0] CP_LEN = 6'd16;

    localparam logic FWD_INV = 1'b0;
    localparam logic [5:0] SCALE_SCH = 6'b001110;


    typedef enum logic [1:0] {STARTUP, ALLOW_TRANSACTION, RST} state_t;
    state_t state;
    
    logic s_axis_config_tvalid, s_axis_config_tready;
    logic [15:0] s_axis_config_tdata;

    logic s_axis_data_tvalid, s_axis_data_tready, s_axis_data_tlast;
    logic [W-1:0] s_axis_data_tdata;

    logic m_axis_data_tvalid, m_axis_data_tready, m_axis_data_tlast;
    logic [W-1:0] m_axis_data_tdata;

    logic rst_2cycles;
    logic [1:0] shreg;
    
    always_comb begin

        s_axis_config_tvalid = 1'b0;
        s_axis_config_tdata = 0;
        
        s_axis_data_tvalid = 1'b0;
        s_axis_data_tdata = 32'b0;
        s_axis_data_tlast = 1'b0;

        m_axis_data_tready = 1'b0;
        rst_2cycles = 1'b1;

        frame_ready_out_l = 1'b0;

        ifft_valid_out_r = 1'b0;
        ifft_data_out_r = 0;
        ifft_last_out_r = 1'b0;

        case (state)
            RST:
                rst_2cycles = 1'b0;
            STARTUP: begin
                s_axis_config_tvalid = 1'b1;
                s_axis_config_tdata = {1'b0, SCALE_SCH, FWD_INV, 2'b0, CP_LEN};
            end
            ALLOW_TRANSACTION: begin
                frame_ready_out_l = s_axis_data_tready;
                s_axis_data_tvalid = frame_valid_in_l;
                s_axis_data_tdata = frame_data_in_l;
                s_axis_data_tlast = frame_last_in_l;

                ifft_valid_out_r = m_axis_data_tvalid;
                m_axis_data_tready = ifft_ready_in_r;
                ifft_data_out_r = m_axis_data_tdata;
                ifft_last_out_r = m_axis_data_tlast;
            end
        endcase
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            shreg <= 2'b11;
            state <= RST;
        end else begin
            case (state)
                RST: begin
                    shreg <= {shreg[0], 1'b0};
                    state <= |shreg == 1 ? RST : STARTUP;
                end
                STARTUP: begin
                    if(s_axis_config_tvalid && s_axis_config_tready) begin
                        state <= ALLOW_TRANSACTION;
                    end
                end
            endcase
        end
    end

    ifft u_ifft (
        .aclk(clk),
        .aresetn(rst_2cycles),
        .s_axis_config_tdata(s_axis_config_tdata),
        .s_axis_config_tvalid(s_axis_config_tvalid),
        .s_axis_config_tready(s_axis_config_tready),
        .s_axis_data_tdata(s_axis_data_tdata),
        .s_axis_data_tvalid(s_axis_data_tvalid),
        .s_axis_data_tready(s_axis_data_tready),
        .s_axis_data_tlast(s_axis_data_tlast),
        .m_axis_data_tdata(m_axis_data_tdata),
        .m_axis_data_tvalid(m_axis_data_tvalid),
        .m_axis_data_tready(m_axis_data_tready),
        .m_axis_data_tlast(m_axis_data_tlast),
        .m_axis_status_tready(1'b1),
        .m_axis_data_tuser(),
        .m_axis_status_tdata(),
        .m_axis_status_tvalid(),
        .event_fft_overflow(ifft_overflow)
    );
    
endmodule
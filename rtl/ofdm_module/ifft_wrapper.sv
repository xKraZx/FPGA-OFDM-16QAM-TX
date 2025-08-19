
module ifft_wrapper
(
    input  logic        clk,
    input  logic        rst,

    input  logic [31:0] frame_data_in_l [0:63],
    output logic        frame_ready_out_l,
    input  logic        frame_valid_in_l,

    output logic [31:0] ifft_data_out_r [0:63],
    output logic        ifft_valid_out_r,
    input  logic        ifft_ready_in_r
);

    localparam logic [5:0] CP_LEN = 6'b100000;

    localparam logic FWD_INV = 1'b1;
    localparam logic [5:0] SCALE_SCH = 6'b101010;

    localparam logic [1:0] PADDING = 2'b00;


    typedef enum logic [1:0] {STARTUP, ALLOW_TRANSACTION} state_t;
    state_t state;
    
    logic s_axis_config_tvalid, s_axis_config_tready;
    logic [15:0] s_axis_config_tdata;

    logic s_axis_data_tvalid, s_axis_data_tready, s_axis_data_tlast;
    logic [31:0] s_axis_data_tdata;

    logic m_axis_data_tvalid, m_axis_data_tready, m_axis_data_tlast;
    logic [31:0] m_axis_data_tdata;

    
    always_comb begin
        s_axis_config_tvalid = 1'b0;
        s_axis_data_tready = 1'b0;
        ifft_valid_out_r = 1'b0;

        case (state)
            STARTUP: begin
                s_axis_config_tvalid = 1'b1;
                s_axis_config_tdata = '{PADDING, SCALE_SCH, FWD_INV, PADDING, CP_LEN}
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
            state <= STARTUP;
        end else begin
            case (state)
                STARTUP: begin
                    if(s_axis_config_tvalid && s_axis_config_tready) begin
                        state <= ALLOW_TRANSACTION;
                    end
                end
                ALLOW_TRANSACTION:
            endcase
        end
    end

    ifft u_ifft (
        .aclk(aclk),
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
        .m_axis_data_tlast(m_axis_data_tlast)
    );
    
endmodule
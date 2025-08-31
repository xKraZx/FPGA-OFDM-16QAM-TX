//Krzysztof Waśko
module ifft_wrapper #(
    parameter RES = 16
)(
    input  logic        clk,
    input  logic        rst,

    axi4stream_if.slave in,
    axi4stream_if.master out,
    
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

        in.tready = 1'b0;

        out.tvalid = 1'b0;
        out.tdata[0] = 0;
        out.tlast = 1'b0;

        case (state)
            RST:
                rst_2cycles = 1'b0;
            STARTUP: begin
                s_axis_config_tvalid = 1'b1;
                s_axis_config_tdata = {1'b0, SCALE_SCH, FWD_INV, 2'b0, CP_LEN};
            end
            ALLOW_TRANSACTION: begin
                in.tready = s_axis_data_tready;
                s_axis_data_tvalid = in.tvalid;
                s_axis_data_tdata = in.tdata[0];
                s_axis_data_tlast = in.tlast;

                out.tvalid = m_axis_data_tvalid;
                m_axis_data_tready = out.tready;
                out.tdata[0] = m_axis_data_tdata;
                out.tlast = m_axis_data_tlast;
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
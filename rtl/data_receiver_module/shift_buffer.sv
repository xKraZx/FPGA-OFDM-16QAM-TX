//Krzysztof Waśko, Klaudia Włodarczyk
module shift_buffer #(
    parameter DATA_COUNT = 24
)(
    input  wire        clk,
    input  wire        rst,
    axi4stream_if.slave    in,
    axi4stream_if.master  out
);
    logic frame_valid_nxt, buffer_ready_nxt;
    logic [DATA_COUNT-1:0][7:0] shift_reg, shift_reg_nxt;
    logic [$clog2(DATA_COUNT):0]   count, count_nxt;

    typedef enum logic [1:0] {
        IDLE,
        FILLING,
        FRAME_READY
    } state_t;
    
    state_t state, state_nxt;

    assign out.tdata[0] = shift_reg;

    always @(posedge clk) begin
        if (rst) begin
            state  <= IDLE;
            out.tvalid  <= 0;
            in.tready <= 0;
            count <= 0;
        end else begin
            state <= state_nxt;
            out.tvalid <= frame_valid_nxt;
            in.tready <= buffer_ready_nxt;
            count <= count_nxt;
            shift_reg <= shift_reg_nxt;
        end
    end

    always_comb begin
        frame_valid_nxt  = 0;
        buffer_ready_nxt = 0;
        shift_reg_nxt    = shift_reg;
        count_nxt        = count;
        state_nxt        = state;
        case (state)
            IDLE: begin
                if (in.tvalid && in.tready) begin
                    shift_reg_nxt = {{shift_reg[DATA_COUNT-2:0]}, in.tdata[0]};
                    count_nxt = 1;
                    state_nxt = FILLING;
                end
                buffer_ready_nxt = 1;
            end

            FILLING: begin
                buffer_ready_nxt = 1;

                if (count == DATA_COUNT) begin
                    state_nxt = FRAME_READY;
                    buffer_ready_nxt = 0;
                end else if (in.tvalid && in.tready) begin
                    shift_reg_nxt = {{shift_reg[DATA_COUNT-2:0]}, in.tdata[0]};
                    count_nxt = count + 1;
                end
            end

            FRAME_READY: begin
                frame_valid_nxt = 1;
                if (out.tready && out.tvalid) begin
                    shift_reg_nxt = '{default:0};
                    count_nxt = 0;
                    buffer_ready_nxt = 0;
                    frame_valid_nxt = 0;
                    state_nxt = IDLE;
                end
            end

            default: state_nxt = IDLE;
        endcase
    end
endmodule

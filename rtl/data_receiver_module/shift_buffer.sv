module shift_buffer #(
    parameter DATA_COUNT = 24
)(
    input  wire        clk,
    input  wire        rst,
    input  wire [7:0]  buffer_data_in_l,
    input  wire        buffer_valid_in_l,
    output logic    buffer_ready_out_l,

    input logic     frame_ready_in_r,
    output wire [DATA_COUNT*8-1:0] frame_data_out_r,
    output logic         frame_valid_out_r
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

    assign frame_data_out_r = shift_reg;

    always @(posedge clk) begin
        if (rst) begin
            state  <= IDLE;
            frame_valid_out_r  <= 0;
            buffer_ready_out_l <= 0;
            count <= 0;
        end else begin
            state <= state_nxt;
            frame_valid_out_r <= frame_valid_nxt;
            buffer_ready_out_l <= buffer_ready_nxt;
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
                if (buffer_valid_in_l && buffer_ready_out_l) begin
                    shift_reg_nxt = {{shift_reg[DATA_COUNT-2:0]}, buffer_data_in_l};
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
                end else if (buffer_valid_in_l && buffer_ready_out_l) begin
                    shift_reg_nxt = {{shift_reg[DATA_COUNT-2:0]}, buffer_data_in_l};
                    count_nxt = count + 1;
                end
            end

            FRAME_READY: begin
                frame_valid_nxt = 1;
                if (frame_ready_in_r && frame_valid_out_r) begin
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

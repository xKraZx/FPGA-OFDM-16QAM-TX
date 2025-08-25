module shift_buffer (
    input  wire        clk,
    input  wire        rst,
    input  wire [7:0]  buffer_data_in_l,
    input  wire        buffer_valid_in_l,
    output logic    buffer_ready_out_l,

    input logic     frame_ready_in_r,
    output wire [23:0][7:0] frame_data_out_r,
    output logic         frame_valid_out_r
);
    logic frame_valid_nxt, buffer_ready_nxt;
    logic [23:0][7:0] shift_reg;
    logic [4:0]   count, count_nxt;

    typedef enum logic [1:0] {
        IDLE,
        FILLING,
        FRAME_READY
    } state_t;
    
    state_t state, state_nxt;

    assign frame_data_out_r = shift_reg;

    always @(posedge clk or posedge rst) begin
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
        end
    end

    always_comb begin
        frame_valid_nxt  = 0;
        buffer_ready_nxt = 0;
        case (state)
            IDLE: begin
                if (buffer_valid_in_l && buffer_ready_out_l) begin
                    shift_reg = {{shift_reg[22:0]}, buffer_data_in_l};
                    count_nxt = 1;
                    state_nxt = FILLING;
                end

                buffer_ready_nxt = 1;
            end

            FILLING: begin
                if (buffer_valid_in_l && buffer_ready_out_l) begin
                    shift_reg = {{shift_reg[22:0]}, buffer_data_in_l};
                    count_nxt = count_nxt + 1;
                end
                else if (count == 24) begin
                    state_nxt = FRAME_READY;
                end else begin
                    buffer_ready_nxt = 1;
                end
            end

            FRAME_READY: begin
                frame_valid_nxt = 1;
                if (frame_ready_in_r && frame_valid_out_r) begin
                    shift_reg = '{default:0};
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

module shift_buffer (
    input  wire        clk,
    input  wire        rst,
    input  wire [7:0]  data_in,
    input  wire        valid_in,
    input logic     frame_received,
    output logic    buffer_ready,
    output wire [23:0][7:0] frame_out,
    output logic         frame_ready
);
    logic frame_ready_nxt, buffer_ready_nxt;
    logic [23:0][7:0] shift_reg;
    logic [4:0]   count, count_nxt;

    typedef enum logic [1:0] {
        IDLE,
        FILLING,
        FRAME_READY
    } state_t;
    
    state_t state, state_nxt;

    assign frame_out = shift_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state  <= IDLE;
            frame_ready  <= 0;
            buffer_ready <= 0;
            count <= 0;
        end else begin
            state <= state_nxt;
            frame_ready <= frame_ready_nxt;
            buffer_ready <= buffer_ready_nxt;
            count <= count_nxt;
        end
    end

    always_comb begin
        frame_ready_nxt  = 0;
        buffer_ready_nxt = 0;
        case (state)
            IDLE: begin
                if (valid_in && buffer_ready) begin
                    shift_reg = {{shift_reg[22:0]}, data_in};
                    count_nxt = 1;
                    state_nxt = FILLING;
                end

                buffer_ready_nxt = 1;
            end

            FILLING: begin
                if (valid_in && buffer_ready) begin
                    shift_reg = {{shift_reg[22:0]}, data_in};
                    count_nxt = count_nxt + 1;
                end
                else if (count == 24) begin
                    state_nxt = FRAME_READY;
                end else begin
                    buffer_ready_nxt = 1;
                end
            end

            FRAME_READY: begin
                frame_ready_nxt = 1;
                if (frame_received) begin
                    shift_reg = '{default:0};
                    count_nxt = 0;
                    buffer_ready_nxt = 0;
                    frame_ready_nxt = 0;
                    state_nxt = IDLE;
                end
            end

            default: state_nxt = IDLE;
        endcase
    end
endmodule

module shift_buffer (
    input  wire        clk,
    input  wire        rst,
    input  wire [7:0]  data_in,
    input  wire        valid_in,
    input logic frame_received,
    output logic buffer_ready,
    output wire [191:0] frame_out,
    output logic         frame_ready
);

    bit [191:0] shift_reg;
    bit [4:0]   count;

    typedef enum logic [1:0] {
        IDLE,
        FILLING,
        FRAME_READY
    } state_t;
    
    state_t state;

    assign frame_out = shift_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            shift_reg    <= 0;
            count        <= 0;
            frame_ready  <= 0;
            buffer_ready <= 0;
            state        <= IDLE;
        end else begin
            case (state)
                IDLE: begin
                    if (valid_in) begin
                        shift_reg <= {shift_reg[183:0], data_in};
                        count <= 1;
                        buffer_ready <= 1;
                        frame_ready <= 0;
                        state <= FILLING;
                    end else begin
                        buffer_ready <= 1;
                        frame_ready <= 0;
                    end
                end

                FILLING: begin
                    if (valid_in) begin
                        shift_reg <= {shift_reg[183:0], data_in};
                        count <= count + 1;

                        if (count == 23) begin
                            frame_ready <= 1;
                            buffer_ready <= 0;
                            state <= FRAME_READY;
                        end else begin
                            buffer_ready <= 1;
                        end
                    end
                end

                FRAME_READY: begin
                    buffer_ready <= 0;
                    frame_ready <= 1;
                    if (frame_received) begin
                        shift_reg <= 0;
                        count <= 0;
                        frame_ready <= 0;
                        buffer_ready <= 1;
                        state <= IDLE;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule

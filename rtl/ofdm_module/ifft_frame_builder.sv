
module ifft_frame_builder #(
    RES = 16
)(
    input  logic        clk,
    input  logic        rst,

    input  logic signed [RES-1:0] qam_re_in_l [0:47],   
    input  logic signed [RES-1:0] qam_im_in_l [0:47],
    input  logic        symbols_valid_in_l,
    output logic        symbols_ready_out_l,

    output logic [(RES * 2)-1:0] frame_out_r [0:63],
    output logic        frame_valid_out_r, 
    input  logic        frame_ready_in_r 
);

    localparam int DATA_IDX [0:47] = '{
            38, 39, 40, 41, 42,           // -26 … -22
            44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56,  // -20 … -8
            58, 59, 60, 61, 62, 63,        // -6 … -1
            1,  2,  3,  4,  5,  6,      // +1 … +6
            8,  9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20,  // +8 … +20
            22, 23, 24, 25, 26           // +22 … +26
    };

    localparam int PILOT_IDX [0:3] = '{
            43, 57, 7, 21
    };

    localparam int GUARD_NULL_IDX [0:11] = '{
            32, 33, 34, 35, 36, 37, 0, 27, 28, 29, 30, 31
    };

    localparam logic [RES-1:0] pilots_im = 16'b0;

    logic signed [RES-1:0] pilots_re [3:0];

    logic frame_valid_nxt, symbols_ready_nxt;

    logic [(RES * 2)-1:0] frame_nxt [0:63];

    // --- PN generator do pilotów (7-bit LFSR) ---
    logic [6:0] lfsr;

    always_ff @(posedge clk) begin
        if (rst) begin
            pilots_re <= '{default:0};
            lfsr <= 7'b1111111;
        end else begin
            lfsr <= {lfsr[5:0], lfsr[6] ^ lfsr[5]};
            pilots_re[0] <= lfsr[0] ? 16'sd1 : -16'sd1;
            pilots_re[1] <= lfsr[1] ? 16'sd1 : -16'sd1;
            pilots_re[2] <= lfsr[2] ? 16'sd1 : -16'sd1;
            pilots_re[3] <= lfsr[3] ? 16'sd1 : -16'sd1;
        end
    end

    // FSM
    typedef enum logic [1:0] {IDLE, BUSY} state_t;
    state_t state, state_nxt;

    integer IDX_ctr, i;

    always_ff @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;
            frame_valid_out_r <= 0;
            symbols_ready_out_l <= 0;
            for (i = 0; i < 12; i=i+1) begin
                frame_out_r[GUARD_NULL_IDX[i]] <= 0;
            end
            //frame_out_r <= '{default:0};
        end else begin
            state <= state_nxt;
            frame_valid_out_r <= frame_valid_nxt;
            symbols_ready_out_l <= symbols_ready_nxt;
            frame_out_r <= frame_nxt;
        end
    end

    always_comb begin
        frame_valid_nxt = 1'b0;
        symbols_ready_nxt = 1'b0;
        frame_nxt = frame_out_r;
        state_nxt = state;

        case(state)
            IDLE: begin
                symbols_ready_nxt = 1'b1;
                if (symbols_valid_in_l && symbols_ready_out_l) begin

                    for (IDX_ctr = 0; IDX_ctr < 48; IDX_ctr=IDX_ctr+1) begin
                        frame_nxt[DATA_IDX[IDX_ctr]] = {qam_re_in_l[IDX_ctr], qam_im_in_l[IDX_ctr]};
                    end

                    frame_nxt[PILOT_IDX[0]] = {pilots_re[0], pilots_im};
                    frame_nxt[PILOT_IDX[1]] = {pilots_re[1], pilots_im};
                    frame_nxt[PILOT_IDX[2]] = {pilots_re[2], pilots_im};
                    frame_nxt[PILOT_IDX[3]] = {pilots_re[3], pilots_im};

                    symbols_ready_nxt = 1'b0;
                    state_nxt = BUSY;
                end
            end

            BUSY: begin
                frame_valid_nxt = 1'b1;
                if (frame_ready_in_r && frame_valid_out_r) begin
                    state_nxt = IDLE;
                    frame_valid_nxt = 1'b0;
                    frame_nxt = '{default:0};
                end
            end
        endcase
    end

endmodule
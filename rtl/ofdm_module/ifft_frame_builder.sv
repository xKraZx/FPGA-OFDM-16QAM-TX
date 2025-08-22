
module ifft_frame_builder 
(
    input  logic        clk,
    input  logic        rst,

    input  logic signed [15:0] qam_re_in_l [0:47],   
    input  logic signed [15:0] qam_im_in_l [0:47],
    input  logic        symbols_valid_in_l,
    output logic        symbols_ready_out_l,

    output logic [31:0] frame_out_r [0:63],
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


    // wewnętrzne bufory
    logic signed [15:0] internal_re [0:63];
    logic signed [15:0] internal_im [0:63];

    logic signed [15:0] pilots_re [3:0];
    logic signed [15:0] pilots_im [3:0];

    // --- PN generator do pilotów (7-bit LFSR) ---
    logic [6:0] lfsr;

    always_ff @(posedge clk) begin
        if (rst) begin
            pilots_re <= '{default:0};
            pilots_im <= '{default:0};
            lfsr <= 7'b1111111;
        end else begin
            if (symbols_valid_in_l && symbols_ready_out_l) begin
                lfsr <= {lfsr[5:0], lfsr[6] ^ lfsr[5]};
                pilots_re[0] <= lfsr[0] ? 16'sd1 : -16'sd1;
                pilots_re[1] <= lfsr[1] ? 16'sd1 : -16'sd1;
                pilots_re[2] <= lfsr[2] ? 16'sd1 : -16'sd1;
                pilots_re[3] <= lfsr[3] ? 16'sd1 : -16'sd1;
            end
        end
    end

    // FSM
    typedef enum logic [1:0] {IDLE, BUSY} state_t;
    state_t state;

    integer IDX_ctr1, IDX_ctr2, IDX_ctr3;

    always_comb begin
        case(state)
            IDLE: begin
                symbols_ready_out_l = 1'b1;
                frame_valid_out_r = 1'b0;
            end
            BUSY: begin
                symbols_ready_out_l = 1'b0;
                frame_valid_out_r = 1'b1;
                // przygotowanie 32-bitowych słów
                for (IDX_ctr1 = 0; IDX_ctr1 < 64; IDX_ctr1=IDX_ctr1+1) begin
                    frame_out_r[IDX_ctr1] = {internal_re[IDX_ctr1], internal_im[IDX_ctr1]};
                end
                // wstawienie pilotów
                frame_out_r[PILOT_IDX[0]] = {pilots_re[0], pilots_im[0]};
                frame_out_r[PILOT_IDX[1]] = {pilots_re[1], pilots_im[1]};
                frame_out_r[PILOT_IDX[2]] = {pilots_re[2], pilots_im[2]};
                frame_out_r[PILOT_IDX[3]] = {pilots_re[3], pilots_im[3]};
            end
        endcase
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;

            for (IDX_ctr2 = 0; IDX_ctr2 < 12; IDX_ctr2=IDX_ctr2+1) begin
                internal_re[GUARD_NULL_IDX[IDX_ctr2]] <= 0;
                internal_im[GUARD_NULL_IDX[IDX_ctr2]] <= 0;
            end

        end else begin
            case(state)
                IDLE: begin
                    if (symbols_valid_in_l && symbols_ready_out_l) begin

                        // wstawienie danych z mappera
                        for (IDX_ctr3 = 0; IDX_ctr3 < 48; IDX_ctr3=IDX_ctr3+1) begin
                            internal_re[DATA_IDX[IDX_ctr3]] <= qam_re_in_l[IDX_ctr3];
                            internal_im[DATA_IDX[IDX_ctr3]] <= qam_im_in_l[IDX_ctr3];
                        end

                        state <= BUSY;
                    end
                end

                BUSY: begin
                    if (frame_ready_in_r && frame_valid_out_r) begin
                        state <= IDLE;
                    end
                end
            endcase
        end
    end

endmodule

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

    localparam int PIL_IDX [0:3] = '{
            43, 57, 7, 21
    };

    localparam int GUARD_NULL_IDX [0:11] = '{
            32, 33, 34, 35, 36, 37, 0, 27, 28, 29, 30, 31
    }

endmodule
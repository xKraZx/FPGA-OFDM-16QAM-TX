
module byte_streamer #(
    parameter int NBYTES_IN   = 2,
    parameter int NWORDS      = 80,
    parameter int BUFFER_SIZE = NBYTES_IN * NWORDS
)(
    input  logic                 clk,
    input  logic                 rst,

    input  logic                 data_in_valid,
    input  logic [8*NBYTES_IN-1:0] data_in,

    output logic                 data_out_valid,
    input  logic                 data_out_ready,
    output logic [7:0]           data_out
);

    logic [7:0] buffer [0:BUFFER_SIZE-1];
    logic [$clog2(BUFFER_SIZE):0] r_ptr;
    logic [$clog2(NWORDS):0]      w_cnt;
    logic       reading_flag;

    always_ff @(posedge clk) begin
        if (rst) begin
            reading_flag <= 0;
            w_cnt   <= 0;
            r_ptr   <= 0;
        end else begin
            if (data_in_valid && !reading_flag) begin

                for (int i = 0; i < NBYTES_IN; i++) begin
                    buffer[w_cnt*NBYTES_IN + i] <= data_in[8*(NBYTES_IN-1-i) +: 8];
                end
                

                w_cnt <= w_cnt + 1;
                if (w_cnt == NWORDS-1) begin
                    reading_flag <= 1;
                    w_cnt   <= 0;
                    r_ptr   <= 0;
                end
            end

            if (reading_flag && data_out_ready) begin
                r_ptr <= r_ptr + 1;
                if (r_ptr == BUFFER_SIZE-1)
                    reading_flag <= 0;
            end
        end
    end

    assign data_out       = reading_flag ? buffer[r_ptr] : 0;
    assign data_out_valid = reading_flag;

endmodule
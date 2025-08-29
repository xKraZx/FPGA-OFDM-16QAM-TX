module byte_streamer (
    input  logic        clk,
    input  logic        rst,

    input  logic        data_in_valid,
    input  logic [15:0] data_in,

    output logic        data_out_valid,
    input  logic        data_out_ready,
    output logic [7:0]  data_out
);

    logic [7:0] buffer [0:159];
    logic [8:0] r_ptr;
    logic [6:0] w_cnt;
    logic       writing, reading;


    always_ff @(posedge clk) begin
        if (rst) begin
            writing <= 0;
            reading <= 0;
            w_cnt   <= 0;
            r_ptr   <= 0;
        end else begin
            if (data_in_valid && !writing && !reading) begin
                writing <= 1;
                w_cnt   <= 0;
            end

            if (writing) begin
                buffer[w_cnt*2 + 0] <= data_in[15:8];
                buffer[w_cnt*2 + 1] <= data_in[7:0];

                w_cnt <= w_cnt + 1;
                if (w_cnt == 79) begin
                    writing <= 0;
                    reading <= 1;
                    r_ptr   <= 0;
                end
            end

            if (reading && data_out_ready) begin
                r_ptr <= r_ptr + 1;
                if (r_ptr == 319)
                    reading <= 0;
            end
        end
    end

    assign data_out       = buffer[r_ptr];
    assign data_out_valid = reading;

endmodule
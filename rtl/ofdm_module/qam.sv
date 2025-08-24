module qam (
    input  wire [3:0] bits_in,
    output logic  signed [15:0] i_out,
    output logic  signed [15:0] q_out
);

always_comb begin
    case (bits_in)
        4'b0000: begin i_out = -17328; q_out =  17328; end
        4'b0001: begin i_out = -17328; q_out =   5776; end
        4'b0010: begin i_out = -17328; q_out = -17328; end
        4'b0011: begin i_out = -17328; q_out =  -5776; end

        4'b0100: begin i_out =  -5776; q_out =  17328; end
        4'b0101: begin i_out =  -5776; q_out =   5776; end
        4'b0110: begin i_out =  -5776; q_out = -17328; end
        4'b0111: begin i_out =  -5776; q_out =  -5776; end

        4'b1000: begin i_out =  17328; q_out =  17328; end
        4'b1001: begin i_out =  17328; q_out =   5776; end
        4'b1010: begin i_out =  17328; q_out = -17328; end
        4'b1011: begin i_out =  17328; q_out =  -5776; end

        4'b1100: begin i_out =   5776; q_out =  17328; end
        4'b1101: begin i_out =   5776; q_out =   5776; end
        4'b1110: begin i_out =   5776; q_out = -17328; end
        4'b1111: begin i_out =   5776; q_out =  -5776; end

        default: begin i_out = 0; q_out = 0; end
    endcase
end

endmodule
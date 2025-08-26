module qam #(
    parameter RES = 16
)(
    input  wire [3:0] bits_in,
    output logic  signed [RES-1:0] i_out,
    output logic  signed [RES-1:0] q_out
);

    always_comb begin
        case (bits_in)
            4'b0000: begin i_out = -3; q_out =  3; end
            4'b0001: begin i_out = -3; q_out =  1; end
            4'b0011: begin i_out = -3; q_out = -1; end
            4'b0010: begin i_out = -3; q_out = -3; end
            
            4'b0100: begin i_out = -1; q_out =  3; end
            4'b0101: begin i_out = -1; q_out =  1; end
            4'b0111: begin i_out = -1; q_out = -1; end
            4'b0110: begin i_out = -1; q_out = -3; end
            
            4'b1100: begin i_out =  1; q_out =  3; end
            4'b1101: begin i_out =  1; q_out =  1; end
            4'b1111: begin i_out =  1; q_out = -1; end
            4'b1110: begin i_out =  1; q_out = -3; end
            
            4'b1000: begin i_out =  3; q_out =  3; end
            4'b1001: begin i_out =  3; q_out =  1; end
            4'b1011: begin i_out =  3; q_out = -1; end
            4'b1010: begin i_out =  3; q_out = -3; end
            
            default: begin i_out = 0; q_out = 0; end
        endcase
    end

endmodule
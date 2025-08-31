//Krzysztof Waśko
module dac_scaler #(
    RES = 16,
    DAC = 8
)(
    re_im_data_if.in_if    in,
    re_im_data_if.out_if   out
);

localparam Signed2Unsigned = 16'sh8000;

always_comb begin
    out.data_re = (in.data_re + Signed2Unsigned) >> DAC;
    out.data_im = (in.data_im + Signed2Unsigned) >> DAC;
end


endmodule
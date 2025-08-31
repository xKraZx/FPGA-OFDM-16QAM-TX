//Krzysztof Waśko
module dac_scaler #(
    RES = 16,
    DAC = 8
)(
    input logic [RES-1:0] re_data_in,
    input logic [RES-1:0] im_data_in,
    output logic [DAC-1:0] dac_re_data_out,
    output logic [DAC-1:0] dac_im_data_out
);

localparam Signed2Unsigned = 16'sh8000;

always_comb begin
    dac_re_data_out = (re_data_in + Signed2Unsigned) >> DAC;
    dac_im_data_out = (im_data_in + Signed2Unsigned) >> DAC;
end


endmodule
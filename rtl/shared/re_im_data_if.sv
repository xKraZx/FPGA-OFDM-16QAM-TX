
interface re_im_data_if #(parameter DATA_WIDTH = 8);
    logic [DATA_WIDTH-1:0] data_re;
    logic [DATA_WIDTH-1:0] data_im;

    modport out_if(
        output data_re,
        output data_im
    );

    modport in_if(
        input data_re,
        input data_im
    );

endinterface
//Krzysztof Waśko
interface axi4stream_if #(parameter DATA_WIDTH = 8, DATA_DEPTH = 1);
    logic tvalid, tready, tlast;
    logic [DATA_WIDTH-1:0] tdata [0:DATA_DEPTH-1];

    modport master (
        output tvalid, tlast,
        output tdata,
        input tready
    );

    modport slave (
        input tvalid, tlast,
        input tdata,
        output tready
    );

endinterface
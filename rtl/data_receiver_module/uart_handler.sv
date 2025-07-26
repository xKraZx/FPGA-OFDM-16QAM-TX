module uart_handler (
    input  logic clk,
    input  logic rst,
    input  logic rx,
    output wire        byte_flag_out,
    output wire [7:0]  received_byte_out
);

    timeunit 1ns;
    timeprecision 1ps;

    // FSM states
    enum bit [1:0] {
        IDLE = 2'b00,
        RECEIVE_PREPARE = 2'b01,
        RECEIVE = 2'b10
    } state, state_next;

    logic [7:0] uart_received_data;
    logic [7:0] received_byte;

    logic rd_uart, rd_next;
    wire rx_empty;

    logic byte_flag, byte_flag_next;

    assign byte_flag_out = byte_flag;
    assign received_byte_out = received_byte;

    // FSM state register and control logic
    always_ff @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            rd_uart <= 0;
            byte_flag <= 0;
        end else begin
            state <= state_next;
            rd_uart <= rd_next;
            byte_flag <= byte_flag_next;
        end
    end

    // Byte capture logic
    always_ff @(posedge clk) begin
        if (state_next == RECEIVE)
            received_byte <= uart_received_data;
    end

    // FSM next state and output logic
    always_comb begin
        state_next = state;
        rd_next = 1'b0;
        byte_flag_next = 1'b0;

        case (state)
            IDLE: begin
                if (!rx_empty) begin
                    rd_next = 1'b1;
                    state_next = RECEIVE_PREPARE;
                end
            end

            RECEIVE_PREPARE: state_next = RECEIVE;

            RECEIVE: begin
                byte_flag_next = 1'b1;
                state_next = IDLE;
            end

            default: state_next = IDLE;
        endcase
    end

    // UART instance (RX only)
    uart #(
        .DBIT(8),
        .SB_TICK(16),
        .DVSR(54),
        .DVSR_BIT(6),
        .FIFO_W(2)
    ) u_uart (
        .clk(clk),
        .reset(rst),
        .rx(rx),
        .tx(),              // nieużywane
        .rd_uart(rd_uart),
        .wr_uart(1'b0),     // transmisja wyłączona
        .r_data(uart_received_data),
        .w_data(8'd0),
        .tx_full(),         // nieużywane
        .rx_empty(rx_empty)
    );

endmodule

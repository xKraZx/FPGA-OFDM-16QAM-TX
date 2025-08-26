module uart_handler
#(
    parameter CLK_FREQ   = 100_000_000,
    parameter BAUD_RATE  = 115200
)
(
    input  logic clk,
    input  logic rst,
    input  logic rx,
    input logic byte_ready_in,
    output logic        byte_valid_out,
    output logic [7:0]  byte_data_out
);

    timeunit 1ns;
    timeprecision 1ps;
    
    localparam OVERSAMPLING = 16;
    localparam DVSR = CLK_FREQ / (BAUD_RATE * OVERSAMPLING);  

    // FSM states
    enum bit [1:0] {
        IDLE = 2'b00,
        RECEIVE_PREPARE = 2'b01,
        RECEIVE = 2'b10
    } state, state_next;

    logic [7:0] uart_received_data;

    logic rd_uart, rd_next;
    wire rx_empty;

    logic byte_valid_next;

    // FSM state register and control logic
    always_ff @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            rd_uart <= 0;
            byte_valid_out <= 0;
        end else begin
            state <= state_next;
            rd_uart <= rd_next;
            byte_valid_out <= byte_valid_next;
        end
    end

    // Byte capture logic
    always_ff @(posedge clk) begin
        if (state_next == RECEIVE && state == RECEIVE_PREPARE) begin
            byte_data_out <= uart_received_data;
        end
    end

    // FSM next state and output logic
    always_comb begin
        state_next = state;
        rd_next = 1'b0;
        byte_valid_next = 1'b0;

        case (state)
            IDLE: begin
                if (!rx_empty) begin
                    rd_next = 1'b1;
                    state_next = RECEIVE_PREPARE;
                end
            end

            RECEIVE_PREPARE: state_next = RECEIVE;

            RECEIVE: begin
                byte_valid_next = 1'b1;

                if (byte_ready_in) begin
                    if (!rx_empty) begin
                        rd_next = 1'b1;
                        state_next = RECEIVE_PREPARE;
                    end else begin
                        state_next = IDLE;
                    end
                end else begin
                    state_next = RECEIVE;
                end
            end

            default: state_next = IDLE;
        endcase
    end

    // UART instance (RX only)
    uart #(
        .DBIT(8),
        .SB_TICK(16),
        .DVSR(DVSR),
        .DVSR_BIT(6),
        .FIFO_W(5)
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

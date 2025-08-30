
`timescale 1ns / 1ps

module uart_rx_handler_tb;

        // Parametry UART
    parameter CLK_FREQ_HZ = 100_000_000;    // 100 MHz
    parameter CLK_PERIOD = 10;
    parameter BAUD_RATE   = 115200;
    parameter BIT_PERIOD  = 1_000_000_000 / BAUD_RATE; // w ns

    // Sygnały testbenchowe
     // Sygnały
    logic clk;
    logic rst;
    logic rx;

    logic [7:0] byte_data;
    logic       byte_valid;
    logic       buffer_ready;

    // Generacja zegara
    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end


    // UART Handler instancja
    uart_rx_handler #(
        .BAUD_RATE(BAUD_RATE),
        .CLK_FREQ(CLK_FREQ_HZ)
    )
    uart_inst 
    (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .byte_ready_in(buffer_ready),
        .byte_data_out(byte_data),
        .byte_valid_out(byte_valid)
    );


        // Zadanie: wysłanie bajtu przez linię rx
    task uart_send_byte(input [7:0] byte_to_send);
        integer i;
        begin
            // START bit (0)
            rx = 0;
            #(BIT_PERIOD);

            // DANE (LSB first)
            for (i = 0; i < 8; i++) begin
                rx = byte_to_send[i];
                #(BIT_PERIOD);
            end

            // STOP bit (1)
            rx = 1;
            #(BIT_PERIOD);
        end
    endtask

        // Sekwencja testowa
    initial begin
        $display("=== Start Testbench ===");

        // Inicjalizacja
        rx = 1;
        rst = 1;
        buffer_ready = 0;
        #(5 * CLK_PERIOD);

        // Zwolnienie resetu
        rst = 0;
        #(100);

        // Wyślij 24 bajty (pełna ramka 192 bity)

        for (int i = 0; i < 24; i++) begin
            uart_send_byte(8'hA0 + i); // np. 0xA0, 0xA1, ..., 0xB7
            $display("Byte_send: %0h", 8'hA0 + i);
            #(BIT_PERIOD); // niewielka przerwa między bajtami
        end

        rx = 1;
        #100

        // Czekaj aż dane zostaną zbuforowane
        buffer_ready = 1;

        for (int i = 0; i < 10; i++) begin
            wait (byte_valid == 1);
            @(posedge clk);
            $display("Reception");
            $display("data_out = %h", byte_data);
            #(2*CLK_PERIOD);
        end

        buffer_ready = 0;

        // Poczekaj chwilę na zakończenie
        #(100 * CLK_PERIOD);
        $display("=== End Testbench ===");
        $finish;
    end

endmodule
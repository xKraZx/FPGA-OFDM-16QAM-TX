
`timescale 1ns / 1ps

module data_receiver_module_tb;
    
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

    logic data_received;
    logic [23:0][7:0] data_out;
    logic data_ready;

    // Instancja modułu
    data_receiver_module
    #(
        .CLK_FREQ(CLK_FREQ_HZ),
        .BAUD_RATE(BAUD_RATE)
    )
    dut (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .data_received(data_received),
        .data_out(data_out),
        .data_ready(data_ready)
    );

    // Generacja zegara
    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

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

    logic [23:0][7:0] expected_data;

    initial begin
        expected_data = {
            8'hB7, 8'hB6, 8'hB5, 8'hB4, 8'hB3, 8'hB2, 8'hB1, 8'hB0,
            8'hAF, 8'hAE, 8'hAD, 8'hAC, 8'hAB, 8'hAA, 8'hA9, 8'hA8,
            8'hA7, 8'hA6, 8'hA5, 8'hA4, 8'hA3, 8'hA2, 8'hA1, 8'hA0
        };
    end

    // Sekwencja testowa
    initial begin
        $display("=== Start Testbench ===");

        // Inicjalizacja
        rx = 1;
        rst = 1;
        data_received = 0;
        #(5 * CLK_PERIOD);

        // Zwolnienie resetu
        rst = 0;
        #(100);

        // Wyślij 24 bajty (pełna ramka 192 bity)

        for (int i = 23; i >= 0; i--) begin
            $display("Sending: 0x%0h", expected_data[i]);
            uart_send_byte(expected_data[i]); // np. 0xA0, 0xA1, ..., 0xB7
            #(BIT_PERIOD); // niewielka przerwa między bajtami
        end

        // Czekaj aż dane zostaną zbuforowane
        $display("Waiting for data");
        //wait (data_ready == 1);

        $display("Frame received:");
        $display("data_out = %h", data_out);

        assert (expected_data == data_out)
            else $error("Błąd: expected_data=%0h nie równa się data_out=%0h", expected_data, data_out);
        
        #CLK_PERIOD;
        // Zasymuluj odczyt danych przez blok OFDM
        data_received = 1;
        #(CLK_PERIOD);
        data_received = 0;

        // Poczekaj chwilę na zakończenie
        #(10 * CLK_PERIOD);
        $display("=== End Testbench ===");
        $finish;
    end

    assert property (@(posedge clk) disable iff (rst) 
        data_ready |-> $past(data_ready,1) || $stable(data_out));
    
    
endmodule
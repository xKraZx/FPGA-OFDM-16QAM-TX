import serial
import time
import numpy as np
import matplotlib.pyplot as plt
from scipy.interpolate import interp1d

def main():
    # === Parametry UART ===
    BAUDRATE = 115200
    TIMEOUT = 1
    SAMPLES = 80

    PORT = input("Wpisz port COM:")
    if len(PORT) == 0:
        PORT = 'COM6'
        print("Domyslny COM")
    message = input("Wpisz wiadomosc: ")

    # Sprawdzenie długości wiadomości
    if len(message) != 24:
        print("Błąd: wiadomość musi mieć dokładnie 24 znaki.")
        print("Wysylam wiadomosc domyslna: ABCDEFGHIJKLMNOPQRSTUVWX")
        message = "ABCDEFGHIJKLMNOPQRSTUVWX"

    print("Otwieram port")
    try:
        ser = serial.Serial(PORT, BAUDRATE, timeout=TIMEOUT)
        time.sleep(2)
        print("Port otwarty")
    except Exception as e:
        print(f"Bląd otwarcia portu: {e}")
        return 1

    try:
        ser.reset_input_buffer()

        ser.write(message.encode())
        print(f"Wyslano: {message.strip()}")

        # Odbiór danych
        print("Oczekiwanie na dane przez UART...")

        raw_bytes = bytearray()
        target_len = 2 * SAMPLES
        while len(raw_bytes) < target_len:
            if ser.in_waiting > 0:
                incoming = ser.read(target_len - len(raw_bytes))
                raw_bytes.extend(incoming)
                print(f"Dostalem {len(incoming)} bajtów.")

    finally:
        ser.close()

    # === Konwersja bajtów do listy par (hex) ===
    data = []
    for i in range(0, len(raw_bytes), 2):
        re_hex = format(raw_bytes[i], '02x')
        im_hex = format(raw_bytes[i+1], '02x')
        data.append((re_hex, im_hex))

    # === Przetwarzanie i wykres ===

    def hex_to_unsigned(h):
        return int(h, 16)

    re_u = np.array([hex_to_unsigned(r) for r, _ in data], dtype=float)
    im_u = np.array([hex_to_unsigned(i) for _, i in data], dtype=float)

    addr0 = 2280945
    step_ns = 50
    n = len(data)
    addrs = addr0 + step_ns * np.arange(n)

    times_us = (addrs - addrs[0]) * 1e-3

    # Interpolacja
    interp_re = interp1d(times_us, re_u, kind='cubic')
    interp_im = interp1d(times_us, im_u, kind='cubic')
    times_dense_us = np.linspace(times_us[0], times_us[-1], 5000)
    re_smooth = interp_re(times_dense_us)
    im_smooth = interp_im(times_dense_us)

    plt.figure(figsize=(12, 6))

    # Pierwszy wykres - Re (oryginalne i wygładzone)
    plt.subplot(1, 2, 1)
    plt.plot(times_us, re_u, 'o', label='Re (oryginalne)')
    plt.plot(times_dense_us, re_smooth, '-', label='Re (cubic interp)')
    plt.xlabel("Czas [µs]")
    plt.ylabel("Wartości (unsigned)")
    plt.ylim(0, 256)
    plt.axhline(y=128, color='black', linestyle='-')
    plt.title("Re (oryginalne vs cubic interp)")
    plt.legend()
    plt.grid(True)

    # Drugi wykres - Im (oryginalne i wygładzone)
    plt.subplot(1, 2, 2)
    plt.plot(times_us, im_u, 'o', label='Im (oryginalne)')
    plt.plot(times_dense_us, im_smooth, '-', label='Im (cubic interp)')
    plt.xlabel("Czas [µs]")
    plt.ylabel("Wartości (unsigned)")
    plt.ylim(0, 256)
    plt.axhline(y=128, color='black', linestyle='-')
    plt.title("Im (oryginalne vs cubic interp)")
    plt.legend()
    plt.grid(True)

    # Pokazanie wykresów
    plt.tight_layout()
    plt.show()


if __name__ == "__main__":
    main()
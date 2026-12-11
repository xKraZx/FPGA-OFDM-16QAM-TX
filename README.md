# FPGA OFDM 16-QAM TX

> **EN:** OFDM 16-QAM baseband transmitter for the Digilent Basys3 FPGA (Artix-7), written in SystemVerilog and following IEEE 802.11a PHY parameters (64 subcarriers, 48 data, 4 pilots, IFFT with cyclic prefix, 20 MHz sampling). Data is received over UART and 8-bit I/Q samples are output for DACs. The documentation below is in Polish.

**Datapath nadajnika OFDM z modulacją 16-QAM, zgodny z parametrami warstwy fizycznej IEEE 802.11a, zaimplementowany na płytce Digilent Basys3 (Artix-7).**

Układ odbiera dane z komputera przez UART, buduje z nich symbol OFDM w paśmie podstawowym (I/Q) i wystawia próbki na złącza Pmod jako dwa 8-bitowe słowa (Re i Im), przeznaczone dla przetworników DAC. Te same próbki są równolegle odsyłane przez UART, co pozwala zweryfikować wynik na komputerze.

Możliwe zastosowania: demonstrator dydaktyczny DSP i telekomunikacji, prototyp toru nadawczego SDR, generator testowych wzorców I/Q.

Projekt powstał w ramach przedmiotu UEC2 (AGH). Skrypty budowania i symulacji pochodzą z szablonu prowadzącego.

---

## Zakres projektu

Zaimplementowana jest część OFDM toru nadawczego 802.11a:

| Parametr | Wartość |
|---|---|
| Modulacja | 16-QAM, mapowanie Graya, normalizacja 1/√10, format Q15 |
| Liczba podnośnych (IFFT) | 64 |
| Podnośne danych | 48 (−26…−1, +1…+26 z pominięciem pilotów) |
| Piloty | 4, podnośne −21, −7, +7, +21, wartość ±1,0 (w Q15: ±32767) |
| Podnośne zerowe | DC oraz pasma ochronne (±27…±32) |
| Skalowanie IFFT | 1/64 (1/N) |
| Cyclic prefix | 16 próbek (0,8 µs) |
| Długość symbolu | 80 próbek = 4 µs |
| Częstotliwość próbkowania | 20 MHz |
| Dane na symbol | 24 bajty = 192 bity |

**Czego projekt nie zawiera** (elementy wymagane przez pełny nadajnik PHY 802.11a):

- scramblera, kodera splotowego, puncturingu i interleavera, czyli bity trafiają do mappera QAM bez kodowania kanałowego,
- preambuły (STF, LTF) i symbolu SIGNAL,
- pól SERVICE, tail i pad,
- sekwencji polaryzacji pilotów p_n zgodnej ze standardem (znaki pilotów pochodzą z własnego LFSR),
- okienkowania, interpolacji i filtracji przed DAC.

Z tego powodu sygnał wyjściowy ma parametry OFDM 802.11a, ale nie zdekoduje go standardowy odbiornik Wi-Fi.

---

## Architektura

![Połączenia między modułami w top_fpga_basys3](img/top_fpga_basys3.svg)

Moduły komunikują się przez interfejsy SystemVerilog: `axi4stream_if` (handshake `tvalid`/`tready`, sygnał `tlast`) oraz `re_im_data_if` (para Re/Im). Zegary 100 MHz i 20 MHz generuje IP `clk_wiz` z zegara płytki.

Próbka zespolona w strumieniu ma format zgodny z IP xFFT: część rzeczywista w bitach `[15:0]`, urojona w `[31:16]`.

### Tor OFDM

`ofdm_module` zamienia ramkę 24 bajtów w jeden symbol OFDM. Wszystko do `async_fifo` działa w domenie 100 MHz, `splitter` już w 20 MHz.

![Wnętrze ofdm_module: od mappera QAM do rozdzielenia Re/Im](img/ofdm_module.svg)

### Odbiór i odsyłanie przez UART

![Wnętrze data_receiver_module i loopback_module](img/uart_moduly.svg)

### Moduły

| Moduł | Plik | Opis |
|---|---|---|
| `top_fpga_basys3` | [fpga/rtl/top_fpga_basys3.sv](fpga/rtl/top_fpga_basys3.sv) | Top level: zegary, reset, połączenie bloków |
| `data_receiver_module` | [rtl/data_receiver_module/](rtl/data_receiver_module/) | Odbiornik UART 115200 bodów i `shift_buffer` składający 24 bajty w ramkę |
| `ofdm_module` | [rtl/ofdm_module/ofdm_module.sv](rtl/ofdm_module/ofdm_module.sv) | Cały tor OFDM, od mappera do rozdzielenia Re/Im |
| `qam_mapper`, `qam` | [rtl/ofdm_module/](rtl/ofdm_module/) | 192 bity → 48 symboli 16-QAM (I/Q, 16 bitów ze znakiem) |
| `ifft_frame_builder` | [rtl/ofdm_module/ifft_frame_builder.sv](rtl/ofdm_module/ifft_frame_builder.sv) | Rozmieszczenie danych, pilotów i zer na 64 podnośnych |
| `parallel2serial` | [rtl/ofdm_module/parallel2serial.sv](rtl/ofdm_module/parallel2serial.sv) | Zamiana ramki na strumień próbek z sygnałem `tlast` |
| `ifft_wrapper` | [rtl/ofdm_module/ifft_wrapper.sv](rtl/ofdm_module/ifft_wrapper.sv) | Konfiguracja i obsługa IP xFFT: IFFT 64, skalowanie 1/64, wstawianie CP |
| `splitter` | [rtl/ofdm_module/splitter.sv](rtl/ofdm_module/splitter.sv) | Rozdzielenie próbki zespolonej na Re i Im w domenie 20 MHz |
| `dac_scaler` | [rtl/dac_scaler.sv](rtl/dac_scaler.sv) | Konwersja 16 bitów ze znakiem na 8 bitów bez znaku dla DAC |
| `loopback_module` | [rtl/loopback_module/](rtl/loopback_module/) | `byte_streamer` buforuje jeden symbol (80 próbek), `uart_tx` odsyła go do PC |
| interfejsy, moduły wspólne | [rtl/shared/](rtl/shared/) | `axi4stream_if`, `re_im_data_if`, UART, FIFO, licznik mod-m |

### Bloki IP Xilinx

Generowane skryptem z definicji w [fpga/scripts/project_details.tcl](fpga/scripts/project_details.tcl):

- `clk_gen` (Clocking Wizard 6.0): 100 MHz i 20 MHz,
- `ifft` (Fast Fourier Transform 9.1): 64 punkty, cyclic prefix, wyjście overflow,
- `async_fifo` (AXI4-Stream Data FIFO 2.0): przejście 100 MHz → 20 MHz, głębokość 64.

---

## Sprzęt i wyprowadzenia

Płytka: **Digilent Basys3**, układ `xc7a35tcpg236-1`.

| Sygnał | Wyprowadzenie | Opis |
|---|---|---|
| `clk` | W5 | Zegar 100 MHz z płytki |
| `btnC` | U18 | Reset (przycisk środkowy) |
| `RsRx` / `RsTx` | B18 / A18 | UART przez USB (115200 8N1) |
| `JB_8bit_DAC_re[7:0]` | Pmod JB | Część rzeczywista, 8-bitowy DAC |
| `JC_8bit_DAC_im[7:0]` | Pmod JC | Część urojona, 8-bitowy DAC |
| `Sig_Trigger` | Pmod JA, pin 1 | Wysoki, gdy na wyjściach są ważne próbki; do wyzwalania pomiaru |

Pełne przypisanie pinów: [fpga/constraints/top_fpga_basys3.xdc](fpga/constraints/top_fpga_basys3.xdc).

### Konfiguracja testowa

Płytka jest zasilana i komunikuje się z komputerem przez USB-UART. W testach wyjścia odczytywano analizatorem stanów logicznych:

- Pmod JB (`JB_8bit_DAC_re[7:0]`, część rzeczywista) → kanały 0–7 analizatora,
- `Sig_Trigger` (Pmod JA, pin 1) → kanał 15 analizatora.

---

## Uruchomienie

Wymagany jest Vivado w `PATH`. Wszystkie polecenia wykonuje się z katalogu głównego repozytorium.

```bash
source env.sh                 # zmienne środowiskowe, katalog results/, glbl.v do symulacji
ip_generator.sh               # jednorazowo: wygenerowanie bloków IP do katalogu ip/
```

### Symulacja

Każdy moduł ma testbench w `sim/<moduł>/`. Symulacje działają w trybie wsadowym (`xelab`/`xsim`).

Symulacje `async_fifo`, `ifft_wrapper`, `ofdm_module` i `top_fpga_basys3` korzystają z bloków IP, więc przed pierwszym uruchomieniem trzeba wywołać `ip_generator.sh`, także jeśli bitstream nie będzie generowany.

```bash
run_simulation.sh -l          # lista testów
run_simulation.sh -t ofdm_module
run_simulation.sh -t ofdm_module -g   # z GUI
run_simulation.sh -a          # wszystkie testy
```

### Synteza i programowanie

```bash
generate_bitstream.sh         # bitstream w results/, podsumowanie ostrzeżeń w results/warning_summary.log
program_fpga.sh               # wgranie bitstreamu z results/ na płytkę
clean.sh                      # usunięcie plików generowanych (wg .gitignore)
```

---

## Test na płytce

Do testu służy skrypt [fpga/scripts/dac_data_capture.py](fpga/scripts/dac_data_capture.py) (wymaga `pyserial`, `numpy`, `scipy`, `matplotlib`):

```bash
python fpga/scripts/dac_data_capture.py
```

1. Skrypt pyta o port szeregowy i o wiadomość. Wiadomość musi mieć **dokładnie 24 znaki**; w przeciwnym razie wysyłana jest domyślna `ABCDEFGHIJKLMNOPQRSTUVWX`.
2. Układ generuje z niej jeden symbol OFDM (80 próbek, 4 µs) na wyjściach Pmod. `Sig_Trigger` wskazuje czas jego trwania.
3. `loopback_module` odsyła **160 bajtów**: dla każdej próbki najpierw bajt Re, potem Im (8 bitów bez znaku, 0x80 = 0).
4. Skrypt rysuje przebiegi Re i Im w funkcji czasu (krok 50 ns).

---

## Struktura repozytorium

```
fpga/
  constraints/     plik .xdc dla Basys3
  rtl/             moduł top level
  scripts/         skrypty Tcl (IP, bitstream, programowanie) i dac_data_capture.py
img/               schematy połączeń modułów (SVG) do README
results/           bitstream i raport ostrzeżeń (tworzone przez generate_bitstream.sh)
rtl/
  data_receiver_module/   odbiór UART i składanie ramki
  ofdm_module/            tor OFDM
  loopback_module/        odsyłanie próbek przez UART
  shared/                 interfejsy, UART, FIFO, licznik mod-m
  dac_scaler.sv
sim/               testbenche i pliki .prj dla każdego modułu
tools/             skrypty powłoki: symulacja, bitstream, programowanie, sprzątanie
env.sh             inicjalizacja środowiska
```

---

## Znane ograniczenia

- Brak scramblera: dane o regularnej strukturze (np. same zera) dają na wszystkich podnośnych ten sam symbol i wysoki szczyt sygnału. Skalowanie IFFT 1/64 dobrano tak, aby nawet wtedy nie było przepełnienia, kosztem wykorzystania ok. połowy zakresu DAC dla typowych danych.
- Symbole są przetwarzane pojedynczo, a odbiór 24 bajtów przez UART trwa ok. 2 ms. Na wyjściach pojawia się więc pojedynczy symbol 4 µs, a nie ciągły strumień symboli jak w pakiecie 802.11.
- Podczas odsyłania 160 bajtów (ok. 14 ms) `loopback_module` nie przyjmuje nowych próbek.

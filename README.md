# 🛠 Contributing Workflow – GitHub

Witamy! Ten plik opisuje standardowy workflow pracy nad projektem w zespole 2-osobowym. Przestrzeganie tych zasad zapewnia porządek, spójność i łatwe przeglądanie zmian.

---

## 🔧 Główne założenia

- Główna gałąź to main.
- Wszystkie zmiany powstają w osobnych gałęziach.
- Każdy Pull Request (PR) jest przeglądany przez drugą osobę.
- Nie commitujemy bezpośrednio do main.

---

## ✅ Codzienny workflow

### 1. Stwórz nowe zadanie (issue) (opcjonalnie)

- Ustal co robisz.
- Stwórz issue z opisem i przypisz siebie.

### 2. Utwórz nową gałąź od main

git checkout main
git pull origin main
git checkout -b feat/nazwa-funkcji

### 3. Wprowadzaj zmiany i commituj

git add .
git commit -m "Krótki, opisowy komunikat"

### 4. Wypchnij gałąź i otwórz Pull Request

git push origin feat/nazwa-funkcji

- Na GitHubie kliknij *"Compare & pull request"*.
- Opisz zmiany (np. Closes #12).
- Przypisz drugą osobę do code review.

### 5. Code review i merge

- Druga osoba przegląda zmiany.
- Po zatwierdzeniu PR jest mergowany do main.
- Usuń gałąź po mergu (Delete branch).

### 6. Zaktualizuj swoją kopię main

git checkout main
git pull origin main

---

## 🔁 Jeśli ktoś zmergował PR do main, a Ty nadal pracujesz

Aby zsynchronizować swoją gałąź z nowym main:

git checkout main
git pull origin main
git checkout feat/twoja-galaz
git merge main

Lub (jeśli znasz rebase):

git fetch origin
git rebase origin/main

Następnie rozwiąż konflikty, jeśli się pojawią, i wypchnij zmiany:

git push origin feat/twoja-galaz

---

## 📌 Dobre praktyki

- Czytelne nazwy gałęzi: feat/, fix/, refactor/, np. feat/rejestracja-uzytkownika
- Częste małe PR-y są lepsze niż jeden ogromny.
- Nie commituj plików tymczasowych, logów, IDE (.env, .DS_Store, itp.).
- Po każdym mergu zawsze rób git pull origin main.

#########################################################################################

Informacje o projekcie: #TO_REEDIT

QAM16, 64 podnośnych (48 - transmisja, 4 pilot, 12 guard bands), pasmo bazowe 20MHz (-10Mhz +10MHz) z podnośnymi ortogonalnymi, standard 802.11a lub g (5G lub 2,4G)
ramka składa się z 256 bitów (kodowanie 16-QAM przy 64 nośnych) z czego 192 bitów jest danymi (kodowanie 16-QAM przy 48 nośnych), czas trwania symbolu 4 µs (3.2 µs + 0.8 µs GI)
piloty - indeksy podnośnych: -21, -7, 7, 21 ; convolution codeinmg?, guard bands - indeksy <-26 i >26, preambuła?, cyclic prefix

# Wygląd i zasady UX aplikacji

Aplikacja stosuje księgę komponentów Bidy z projektu ICK: motyw „Niebo o świcie”, font JetBrains Mono, wyłącznie ciemny. Ten plik mówi, gdzie co leży w kodzie i w czym aplikacja świadomie odbiega od księgi.

## Gdzie co leży (`apps/mobile/lib`)

| Co | Plik |
|---|---|
| Kolory marki, nieba, nocy i kategorii | `theme/app_colors.dart` |
| Skala typograficzna | `theme/app_type.dart` |
| Promienie, cienie, marginesy, progi ekranów | `theme/app_dimens.dart` |
| Czasy i krzywe animacji | `theme/app_motion.dart` |
| Ikony (Material Symbols Rounded) | `theme/app_icons.dart` |
| Kolory i ikony kopert | `theme/envelope_visuals.dart` |
| Tło nocy i nieba, gwiazdy, logo | `widgets/backdrop.dart` |
| Ekran na nocy, dolna strefa akcji | `widgets/app_scaffold.dart` |
| Duży tytuł zakładki, pasek górny | `widgets/screen_header.dart` |
| Ekran na niebie i jego elementy | `widgets/sky_screen.dart`, `widgets/sky_widgets.dart` |
| Przyciski, karty, chipy, pola | `widgets/app_button.dart`, `surface_card.dart`, `pill_chip.dart`, `labeled_field.dart`, `select_field.dart`, `date_field.dart` |
| Arkusze, dialogi, komunikaty | `widgets/app_sheet.dart`, `app_dialog.dart`, `messages.dart` |
| Klawiatura kwoty i jej reguły | `widgets/amount_keypad.dart`, `util/amount_entry.dart` |
| Zapis i odczyt kwot, daty | `util/money_format.dart`, `util/dates.dart` |

Koloru, rozmiaru tekstu ani promienia nie wpisuje się na ekranie z palca. Brakuje wartości, to najpierw trafia do `theme/`.

## Zasady, o których łatwo zapomnieć

- **Noc czy niebo.** Dane i formularze leżą na nocy (`AppScaffold`, `TabPage`). Start, logowanie, kod, blokada i zachęta do konfiguracji leżą na niebie (`SkyScreen`). Na niebie nie ma powierzchni `surface*`, a na nocy nie ma szkła.
- **Jeden przycisk główny na ekranie.** Na zakładkach jest nim „Dodaj” w pasku, więc reszta akcji jest tonalna.
- **Cofnij zamiast pytania.** Usunięcie wydatku działa od razu i daje „Cofnij”. Dialog jest tylko przy tym, czego nie da się cofnąć, i przy porzucaniu wpisanych danych.
- **Dwa zapisy kwoty.** `formatMinor` i `formatShort` szanują ukryte kwoty, więc służą do pokazywania. `formatExact` pokazuje kwotę zawsze i służy tam, gdzie użytkownik podejmuje decyzję: w dialogach, arkuszach i przy wpisywaniu.
- **Kolor nigdy sam.** Ostrzeżenie i przekroczenie mają ikonę oraz słowo.
- **`Pressable` ma stałe drzewo widżetów.** Wciśnięcie i fokus nie mogą dokładać ani zdejmować widżetów nad `InkWell`, bo wtedy gubi się gest. Pilnuje tego `test/widgets/pressable_test.dart`.

## Odstępstwa od księgi

| Księga | Aplikacja | Dlaczego |
|---|---|---|
| Kategorie z limitami i konta | Koperty z planem, portfel, gospodarstwa | Księga zostawia to jako otwartą kwestię O3. Model aplikacji opisuje [MONEY_MODEL.md](MONEY_MODEL.md). Wiersz budżetu z księgi to wiersz koperty |
| „Konto”, „Budżet” | „Portfel”, „Plan” | To nazwy z modelu aplikacji. „Konto” oznacza tu konto użytkownika |
| Zakładki Start, Transakcje, Budżet, Raporty | Pulpit, Historia, Cykliczne, Koperty | Takie miejsca ma aplikacja |
| Kroki konfiguracji na niebie | Kreator na nocy, tylko zachęta do niego na niebie | Kreator to formularze, które się przewijają, a treść na niebie ma się mieścić bez przewijania |
| Pasek kart widoczny także na ekranach głębszych | Ekrany głębsze go zasłaniają | Wymaga osobnego nawigatora w każdej zakładce |
| Licznik prób PIN-u | Brak | Aplikacja nie ogranicza liczby prób |
| Przesuwanie wierszy, menu po przytrzymaniu wiersza | Brak | Te same akcje są w szczegółach wpisu |

W interfejsie jest „przychód”, a w API i w pozostałych dokumentach „wpływ” (`income`). To ta sama rzecz.

## PIN

Nowy PIN ma 6 cyfr i sprawdza się po wpisaniu ostatniej. Starszy PIN mógł być dłuższy, a jego długości nie zapisywaliśmy. Wtedy pod klawiaturą pojawia się „Odblokuj”.

## Zasoby

| Plik | Skąd | Licencja |
|---|---|---|
| `assets/fonts/JetBrainsMonoNL-*.ttf` | JetBrains Mono 2.304, odmiana bez ligatur | OFL 1.1, `JetBrainsMono-OFL.txt` |
| `assets/fonts/GoogleSans-Medium.ttf` | Google Sans, grubość 500, znaki łacińskie i polskie. Tylko przycisk Google | OFL 1.1, `GoogleSans-OFL.txt` |
| `assets/fonts/MaterialSymbolsRounded.ttf` | Material Symbols Rounded, tylko ikony z `app_icons.dart` | Apache 2.0, `MaterialSymbols-LICENSE.txt` |
| `assets/brand/logo.svg` | Logo z Figmy projektu, obrysowane do wektora | własne |
| `assets/brand/stars.webp` | Gwiazdy z Figmy projektu | własne |

Nowa ikona wymaga dwóch kroków: dopisania do `app_icons.dart` i ponownego wycięcia fontu z pełnego Material Symbols Rounded (`pyftsubset --unicodes=… --layout-features=''`), z zachowaniem osi `FILL`, `wght`, `GRAD` i `opsz`.

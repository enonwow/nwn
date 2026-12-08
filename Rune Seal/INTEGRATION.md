# Rune Seal — Integration Guide

## Co to robi
Stare skrzynie i drzwi zamknięte są Pieczęcią — układanką pipe-puzzle 3×3.
Gracz klika kafelki, obracając je o 90°, aż wszystkie 12 krawędzi sąsiednich
pól połączy się w spójną sieć. Wygrana zapisuje się w SQLite (campaign db `rseal`),
kontener odblokowany, postać dostaje 100 PD.

## Mechanika
- 9 kafelków (siatka 3×3), każdy przechowuje bitmaskę otwartych krawędzi (N=1,E=2,S=4,W=8).
- Kliknięcie obraca kafelek o 90° zgodnie z ruchem wskazówek zegara.
- Wygrana: wszystkie 12 sąsiednich par krawędzi musi się zgadzać (oba otwarte lub oba zamknięte).
- 5 ręcznie zaprojektowanych układanek (prostokąt, wąż, krzyż, podkowa, zygzak).
- SQL: `rseal_solved(char_uuid, seal_uuid, puzzle_idx, solved_at)` w kampanii "rseal".

## Pliki
| Plik | Rola |
|---|---|
| `sql_rseal.nss`     | Schemat bazy + zapytania (create, isSolved, markSolved, getSolveCount) |
| `lib_rseal_def.nss` | Stałe UI, dane łamigłówek, logika rotacji/sąsiedztwa, inicjalizacja kafelków |
| `lib_rseal.nss`     | DrawList (amber runes), układ okna NUI, FeedGrid, Unlock |
| `lib_rseal_ev.nss`  | Handler eventów NUI (`main()`) — klik kafelka → obrót → sprawdzenie wygranej |
| `sys_on_load.nss`   | OnModuleLoad: `RsealCreateTables()` |
| `test_rseal.nss`    | OnUsed dla przykładowego placeabla z pieczęcią |
| `lib_nui.nss`       | Wspólna biblioteka NUI (kopia z Mailbox) |
| `lib_nui_utility.nss` | Wspólna biblioteka utility (kopia z Mailbox) |

## Zależności
- **NWN:EE 8193+** (NUI DrawList, NuiVec2, Json*)
- **Brak NWNX** — czysty NWScript + wbudowane API
- **SQLite**: campaign database "rseal" (tworzona automatycznie przy OnModuleLoad)

## Jak włączyć w istniejącym module
1. **Scripts**: skopiuj wszystkie `.nss` z folderu `scripts/` do katalogu skryptów modułu.
2. **OnModuleLoad**: dodaj wywołanie `ExecuteScript("sys_on_load", GetModule())` lub
   wklej `RsealCreateTables()` bezpośrednio do istniejącego OnModuleLoad.
3. **Sealed placeable**: stwórz skrzynię (lub drzwi) i ustaw jej skrypt OnUsed na `test_rseal`.
   Ustaw `RSEAL_SOLVED = 0` oraz `RSEAL_PUZZLE_OVERRIDE = 1-5` (opcjonalnie, domyślnie losowa).
4. **Zablokuj skrzynię**: zaznacz opcję Locked w edytorze, żeby gracz nie mógł jej otworzyć
   przed rozwiązaniem pieczęci.

## Nadpisania przez DM
| Local int na placeablu | Wartość | Efekt |
|---|---|---|
| `RSEAL_PUZZLE_OVERRIDE` | 1–5 | Wymusza konkretną łamigłówkę (1=prostokąt…5=zygzak) |
| `RSEAL_PUZZLE` | 1–5 | Ustawiane automatycznie przy pierwszym użyciu; nie zmieniaj ręcznie |

## Co celowo pominięto
- Dźwięki/efekty cząsteczkowe przy rozwiązaniu (łatwo dodać: `PlaySound`/`ApplyEffectToObject`).
- Tryb wieloosobowy z synchronizacją stanu pieczęci między graczami (wymagałby NWNX Chat lub
  heartbeat na kontenerze; obecna logika działa per-PC).
- Generowanie proceduralnych łamigłówek (ograniczenia NWScript; 5 ręcznie zweryfikowanych
  układanek zapewnia kompletność i poprawność).
- Obraz tła okna / niestandardowa tekstura HAK (moduł jest w pełni self-contained bez HAK).

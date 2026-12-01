# Wild Hunt — Integration Guide

## Co to robi

Dziki Gon to periodyczne, narastające wydarzenie modułowe. Co ~1 godzinę (konfigurowalne) widmowi Myśliwi wkraczają do obszaru. Każdy gracz gromadzi licznik **zapachu** (scent 0–100) rosnący w walce i przez czary; gdy przekroczy 70, ryzykuje schwytanie. Ochronę dają oznaczone jako `WH_HOLY` ołtarze i kaplice oraz obiekty `WH_WATER` (bieżąca woda). Przeżycie całego Gonu bez schwytania nagradzane jest Trofeum Łowieckim (SQL). Pełny UI w NUI.

## Pliki

| Plik | Rola |
|---|---|
| `sql_wh.nss` | Schemat SQLite + zapytania |
| `lib_wh_def.nss` | Stałe, ID bindów, deklaracje |
| `lib_wh.nss` | Rdzeń logiki + UI (NUI) |
| `lib_wh_ev.nss` | Handler eventów NUI |
| `sys_on_load.nss` | Init przy starcie modułu |
| `sys_on_enter.nss` | Nowy gracz wchodzi |
| `sys_on_hb.nss` | Tik heartbeat (co ~6s) |
| `sys_on_spellcast.nss` | Opcjonalny hook rzucania czarów |
| `test_wh.nss` | Placeable do testowania |

## Jak włączyć w istniejącym module

### 1. Hooki modułu

Podepnij skrypty w toolsecie NWN (zakładka Module Properties → Events):

| Zdarzenie modułu | Skrypt do wywołania |
|---|---|
| OnModuleLoad | `sys_on_load` (lub wywołaj `WHSqlCreateTables()` z własnego OnLoad) |
| OnClientEnter | `sys_on_enter` (lub wywołaj zawartość z własnego OnClientEnter) |
| OnHeartbeat | `sys_on_hb` (lub wywołaj `WHTickHunt()` z własnego OnHeartbeat) |

Opcjonalnie, dla lepszej reakcji na czary:

| Zdarzenie PC | Skrypt |
|---|---|
| OnSpellCastAt (na postaci PC) | `sys_on_spellcast` |

### 2. Obiekty schronienia (sanctuary)

Aby obszary chroniły przed Gonem:

- Ustaw tag dowolnego placeable/trigger na `WH_HOLY` — działa jako święta ziemia (redukcja zapachu –12/tick, promień 10m).
- Ustaw tag na `WH_WATER` — bieżąca woda (redukcja –5/tick, promień 10m).
- Możesz mieć wiele obiektów z tymi tagami w module.

### 3. Waypoint do teleportacji

Opcjonalnie: stwórz waypoint z tagiem `WH_WAYPOINT`. Schwytany gracz zostanie do niego przeteleportowany. Bez waypointu teleportacja jest pomijana (gracz zostaje w miejscu).

### 4. Testowanie

Umieść placeable z `test_wh.nss` jako OnUsed. Kliknij jako gracz, żeby:
- Uruchomić Gon (jeśli DORMANT)
- Wyświetlić status Gonu (jeśli aktywny)

Kliknij jako DM, żeby wymusić natychmiastowe przejście fazy (szybkie testowanie sekwencji faz).

### 5. Konfiguracja

W `lib_wh_def.nss` możesz zmienić:

```nss
const int WH_AUTO_TICKS = 600; // co ile ticków (~1h real time) odpala się Gon
const int WH_TICKS_ACTIVE = 100; // czas trwania fazy ACTIVE
const int WH_SCENT_CHASE = 70; // próg zapachu przy którym gracz jest łapany
```

## Zależności NWNX

Brak. Moduł używa wyłącznie NWScript + NUI + wbudowanego SQLite (campaign DB).

## Co celowo pominięto

- **Fizyczne stworzenia Myśliwych** — wymagałoby blueprintów w hak-paku; zamiast tego Myśliwi są "niewidoczni" — zaznaczani efektami i komunikatami. Integrator może dodać `CreateObject(OBJECT_TYPE_CREATURE, "wh_hunter_bp", ...)` w `WHAdvancePhaseIfDue()` we własnym zakresie.
- **System nagród za Trofea** — `WHSqlGetTrophies(oPC)` zwraca liczbę trofeów; wymiana u sprzedawcy to zakres modułu docelowego.
- **Pełna lokalizacja** — stringi gracza są po polsku; komunikaty debugowe po angielsku.
- **Mapa schronień** — NUI pokazuje odległość do najbliższego obiektu `WH_HOLY`/`WH_WATER`, ale nie rysuje mapy.

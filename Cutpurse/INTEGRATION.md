# Bractwo Szarych Palcow - integracja

Zero zaleznosci od NWNX. Wymagany NWN:EE z SQLite (`SqlPrepareQueryObject` / `SqlPrepareQueryCampaign`) i NUI.
Brak HAK-a: okno rysuje sie wbudowanymi prymitywami NUI (`NuiDrawListRect`).
Teksty dla gracza sa celowo bez polskich znakow diakrytycznych (bezpieczne kodowanie skryptow NWN).
Skrypty `lib_nui` i `lib_nui_utility` to kopie z `Mailbox/Scripts`.

## Hooki

| Event modulu    | Skrypt          |
|-----------------|-----------------|
| OnModuleLoad    | `sys_on_load`   |
| OnClientEnter   | `sys_on_enter`  |
| OnPlayerTarget  | `sys_on_target` |

Jesli masz juz te skrypty, dolacz `#include "lib_cut"` i wywolania:
`CutCreateWorldTables()`, `CutCreateCharTables(oPC)`, `CutOnPlayerTarget(oPC)`
(w OnPlayerTarget, gdy `NuiFindWindow(oPC, CUT_WINDOW) != 0`).
NUI event script okna: `lib_cut_ev`.

## Placeable

- Tablica Bractwa: OnUsed -> `test_cut` (widok ulicy: wybor ofiary + minigra).
- Paser: OnUsed -> `test_cut_fence` (widok pasera: skup lupu).
- Straznik miasta: ustaw na stworzeniu local int `CUT_IS_GUARD` = 1 (reaguje na zlapanego zlodzieja w promieniu 25 m).

## Dane

- Per postac (baza gracza): `cut_char` (kradzieze, wpadki, zar/heat, zloto), `cut_victim` (cooldown ofiar po UUID).
- Swiat (kampania `cut`): `cut_alarm` - poziom alarmu dzielnicy (tag obszaru), zanika z czasem.
- Lup z kieszeni to przedmioty z tagiem `CUT_LOOT_<tier>` i local int `CUT_LOOT_VALUE`; blueprint `CUT_LOOT_BLUEPRINT` w `lib_cut_def.nss`.

## Test

1. Wstaw tablice i pasera, podepnij skrypty jak wyzej, postaw w poblizu neutralnego NPC.
2. Uzyj tablicy -> "Wybierz ofiare" -> kliknij NPC z odleglosci <= 3.5 m.
3. Klikaj "Teraz!", gdy kursor (jasny) jest w czerwonej strefie. Trzy trafienia = lup; dwa chybienia = zlapany.
4. Uzyj pasera i sprzedaj fanty. Przy zarze >= 70 paser odmowi.

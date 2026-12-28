# Tygiel Alchemika - integracja

Zero zaleznosci od NWNX. Wymagany NWN:EE z SQLite (`SqlPrepareQueryObject` / `SqlPrepareQueryCampaign`) i NUI.
Teksty dla gracza sa celowo bez polskich znakow diakrytycznych (bezpieczne kodowanie skryptow NWN).

## Hooki

| Event modulu       | Skrypt             |
|--------------------|--------------------|
| OnModuleLoad       | `sys_on_load`      |
| OnClientEnter      | `sys_on_enter`     |
| OnActivateItem     | `sys_on_activate` |

Jesli masz juz te skrypty, dolacz `#include "lib_alc"` i wywolania:
`AlcCreateWorldTables()`, `AlcCreateCharTables(oPC)`, `AlcDrinkPotion(oPC, GetItemActivated())`.

## Placeable

- Tygiel: OnUsed -> `test_alc` (otwiera okno, przy pierwszej wizycie daje zestaw skladnikow).
- Grzadka z ziolami: OnUsed -> `test_alc_herbs` (opcjonalny local int `ALC_HERB_ID` = id skladnika + 1; respawn 5 min).

## Dane

- Per postac (baza gracza): `alc_char` (ranga, toksyny, statystyki), `alc_known` (odkryte receptury).
- Swiat (kampania `alc`): `alc_world_discovery` - kto pierwszy odkryl recepture.
- Skladniki to przedmioty z tagiem `ALC_ING_<id>`; mikstury maja tag `ALC_POTION_<receptura>_<jakosc>`.
  Blueprinty bazowe sa w `ALC_ING_BLUEPRINT` / `ALC_POTION_BLUEPRINT` (`lib_alc_def.nss`) - podmien na wlasne.

## Test

1. Wstaw tygiel i grzadke, podepnij skrypty jak wyzej.
2. Uzyj tygla: dostajesz po 3 sztuki kazdego skladnika.
3. Dodaj np. 2x Bladolist (Zywot 6) -> "Cos nieznanego zaczyna sie w niej rodzic" -> Warz.
4. Wypij miksture z radialnego menu (unique power) i obserwuj pasek toksyn.

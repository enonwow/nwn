# Alchemy

Tygiel alchemika: gracz wrzuca 2-3 skladniki, ustawia ogien i warzy. Receptury sa ukryte, odkrywa sie je eksperymentem; zle dobrany ogien lub niestabilne skladniki konczy sie wybuchem.

## Hooki

| Zdarzenie modulu | Skrypt |
|---|---|
| OnModuleLoad | `sys_on_load` |
| OnClientEnter | `sys_on_enter` |
| OnPlayerTarget | `sys_on_target` |
| OnUsed placeable (tygiel) | `test_alc` |

Skrypt NUI: `lib_alc_ev` (rejestrowany automatycznie przez `NuiCreate`).

## Zaleznosci

- Brak NWNX i brak haka: okno uzywa tylko standardowych widgetow NUI.
- SQLite: baza kampanii `alchemy` (skladniki, receptury) oraz tabele per postac w `.bic` (`alc_book`, `alc_known`, `alc_meta`).
- Teksty sa ASCII bez polskich znakow diakrytycznych (kodowanie skryptow).

## Itemy do utworzenia w toolsecie

Skladniki (resref -> nazwa): `alc_nightshade`, `alc_bloodmoss`, `alc_ashroot`, `alc_gravemold`, `alc_spiderfang`, `alc_embercap`, `alc_wraithdust`, `alc_trollsweat`, `alc_sulfur`, `alc_saintsalt`, `alc_ravenbone`, `alc_dragonscale` (stackowalne).

Produkty: `alc_p_heal`, `alc_p_venom`, `alc_p_fire`, `alc_p_shadow`, `alc_p_regen`, `alc_p_wraith` oraz `alc_p_sludge` (breja). Jakosc zapisana jest w zmiennej `ALC_QUALITY` na itemie - skrypty wlasciwosci miksturki moga ja odczytac.

Nowe skladniki i receptury dodaje sie wierszem w `AlcCreateTables` (`INSERT OR IGNORE`).

## Test

Postaw placeable z OnUsed = `test_alc`, daj sobie np. `alc_trollsweat` + `alc_bloodmoss` i ogien 20-45% (Wywar Krzepy).

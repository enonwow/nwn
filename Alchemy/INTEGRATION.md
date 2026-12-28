# Alchemia - Kocioł Alchemika

Brak NWNX. Wymaga NWN:EE (NUI, SQLite, JSON). `lib_nui` i `lib_nui_utility` są kopiami współdzielonymi z innymi modułami.

## Hooki
| Event modułu | Skrypt |
|---|---|
| OnModuleLoad | `sys_on_load` (tabela kampanii `alc`) |
| OnClientEnter | `sys_on_enter` (tabele per postać, start rozkładu toksyczności) |
| OnActivateItem | `sys_on_activate` (picie eliksirów z tagiem `ALC_POTION`) |

NUI event script: `lib_alc_ev` (ustawiany przy `NuiCreate`).

## Blueprinty do dodania w module / hak
- Kocioł: placeable, OnUsed = `test_alc`.
- Półka demo: placeable, OnUsed = `test_alc_stock` (2 szt. każdego składnika).
- Składniki: resrefy `alc_ing_nightshade`, `alc_ing_gravemoss`, `alc_ing_trollblood`, `alc_ing_boneash`, `alc_ing_toadgall`, `alc_ing_brimstone`, `alc_ing_raveneye`, `alc_ing_wyrmscale`. Tag każdego = resref wielkimi literami (stackowalne).
- `alc_potion`: potion, tag `ALC_POTION`, z unique power self-only (żeby odpalał OnActivateItem). Nazwa i opis są ustawiane w runtime.
- `alc_sludge`: item bez właściwości - "cuchnąca breja".

## Test
1. Użyj półki, potem kotła.
2. Wrzuć Krew Trolla + Grobowy Mech + Żółć Ropuchy, ogień ~50, Warz - odkrywasz Wywar Krwi Trolla.
3. Spróbuj dwóch dobrych składników + jednego złego: komunikat o "dobrym tropie".
4. Wypij kilka eliksirów pod rząd, żeby przekroczyć toksyczność 100.

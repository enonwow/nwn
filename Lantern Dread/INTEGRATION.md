# Lantern & Dread (Latarnia i Trwoga)

Źródła światła ze skończonym paliwem + licznik Trwogi (0–100) zależny od ciemności w strefie. Brak NWNX — tylko NUI i SQLite (NWN:EE 8193.35+).

## Hooki modułu

| Event modułu | Skrypt |
|---|---|
| OnModuleLoad | `sys_on_load` |
| OnClientEnter | `sys_on_enter` |
| OnClientLeave | `sys_on_leave` |
| OnHeartbeat | `sys_module_hb` |
| OnActivateItem | `sys_on_activate` |

Okno NUI obsługuje `lib_ldr_ev` (podawany w `NuiCreate`). Jeśli moduł ma już własne handlery, wywołaj z nich `LdrOnEnter`, `LdrOnLeave`, `LdrTick`, `LdrOnActivateItem`.

## Blueprinty (do utworzenia w toolsecie)

| Resref / Tag | Typ | Uwagi |
|---|---|---|
| `ldr_torch` | item | Unique Power: Self Only; spala się bezpowrotnie (300 tików = 30 min) |
| `ldr_lamp` | item | Unique Power: Self Only; 600 tików, uzupełniana olejem |
| `ldr_lantern` | item | Unique Power: Self Only; 1200 tików, uzupełniana olejem |
| `ldr_oil` | item (stackowalny) | Unique Power: Self Only; +300 tików paliwa na fiolkę |
| `ldr_brazier` | placeable | Tag `ldr_brazier`; w promieniu 8 m obniża Trwogę |

## Ciemność stref

Domyślnie: podziemia = 2 (mrok), noc na powierzchni = 1, dzień = 0. Nadpisanie: zmienna lokalna `ldr_dark` (0–2) + `ldr_dark_set` = 1 na obszarze, albo zapis w bazie kampanii przez `LdrAreaDarkSave(tagObszaru, poziom)` (wczytywany przy pierwszym ticku w obszarze).

## Test

Postaw placeable z OnUsed = `test_ldr`. Użycie rozdaje zestaw startowy (pochodnia, lampa, olej) i otwiera okno. Aby zapisać preset ciemności obszaru, ustaw na placeable `ldr_test_dark_set` = 1 i `ldr_test_dark` = 0–2.

## Dane

- Per postać (`SqlPrepareQueryObject`): `ldr_state` (dread, peak, breakdowns, last_seen), `ldr_journal` (20 ostatnich wpisów).
- Globalnie (kampania `lantern_dread`): `ldr_area_dark`.

# Alchemy - integracja

Zaleznosci: tylko vanilla NWScript + NUI + SQLite (EE 8193.36+). Brak NWNX, brak hak/assetow.
Stringi gracza sa celowo ASCII (bez polskich znakow) - jak w `Plague/`, kompilator czyta cp1252.

## Hooki
| Event modulu | Skrypt |
|---|---|
| OnModuleLoad | `sys_on_load` (tworzy i seeduje `alc_reagents` / `alc_recipes` w campaign DB `alchemy`) |
| OnClientEnter | `sys_on_enter` (tabele postaci, petla toksyn, czyszczenie stanu kotla) |

NUI event script okna: `lib_alc_ev` (ustawiane automatycznie w `CreateAlchemyWindow`).
Skopiuj `lib_nui.nss` / `lib_nui_utility.nss` tylko jesli modul ich jeszcze nie ma.

## Placeable'y do testu
- Kociol: OnUsed = `test_alc`
- Miejsca zbioru: OnUsed = `test_alc_forage`, unikalny tag + local string `ALC_SOURCE` = `herb` | `grave` | `ember`
- Skrzynia debug: OnUsed = `test_alc_kit` (po 4 sztuki kazdego skladnika)

## Dane
- Globalne: campaign DB `alchemy` (skladniki, receptury; edytuj seed w `sql_alc.nss`, `INSERT OR REPLACE`).
- Per postac: DB na obiekcie PC (`alc_pouch`, `alc_flasks`, `alc_known`, `alc_stats`) - zapisuje sie w .bic.

## Test
1. Uzyj skrzyni debug, potem kotla.
2. Dodaj `Krwawnik Polny` x2 -> `Warz` -> odkrywasz `Wywar Krwawnika`.
3. Wypij flakon z prawej kolumny; obserwuj pasek toksyn.

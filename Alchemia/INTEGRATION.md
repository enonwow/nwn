# Alchemia - integracja

Brak NWNX. Wymaga NWN:EE z NUI i SQLite (`SqlPrepareQueryObject` / `SqlPrepareQueryCampaign`).
Nie dołączono `DEMO-Alchemia.mod` - w środowisku autora nie dało się spakować modułu.

## Hooki
| Zdarzenie modułu | Skrypt |
|---|---|
| OnModuleLoad | `sys_on_load` (tabele globalne, baza kampanii `alc`) |
| OnClientEnter | `sys_on_enter` (tabele postaci w bazie obiektu) |
| OnUsed placeable "kociol" | `test_alc` |

Skrypt zdarzeń NUI: `lib_alc_ev` (stała `ALC_EV_SCRIPT`).

## Składniki
Przedmioty z tagiem `alc_ing_<nazwa>` (lista tagów: `AlcIngTag` w `lib_alc_data.nss`).
`test_alc` wydaje zestaw startowy ze zwykłego blueprintu (`ALC_DEMO_BLUEPRINT`) i ustawia tag. W prawdziwym module
zrób osobne blueprinty i wrzuć je do lootu lub sklepów.

## Test
1. Postaw placeable z OnUsed = `test_alc`.
2. Użyj go: dostajesz 15 składników x3 i otwiera się okno.
3. "Zbadaj" odsłania esencje składnika. Przykład: Serce jelenia x2 daje Wywar Krwawnika (Vitae x4).

## Uwagi
- Teksty widoczne dla gracza są po polsku bez ogonków (spójnie z `Mailbox`, unika problemów z kodowaniem).
- NWScript nie pozwala na `switch` po stringu, więc `lib_alc_ev` rozpoznaje zdarzenia łańcuchem `if`, jak pozostałe moduły.
- Skryptów nie skompilowano (brak `nwnsc` w środowisku); przed użyciem przepuść je przez kompilator.

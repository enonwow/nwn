# Alchemia — Pracownia alchemiczna

Brak NWNX. Wymaga NWN:EE (NUI + SQLite). Nie spakowano DEMO .mod — poniżej instrukcja integracji.

## Hooki
| Zdarzenie | Skrypt |
|---|---|
| Module OnModuleLoad | `sys_on_load` (tworzy tabele kampanii `alchemy`, seeduje składniki i receptury) |
| Module OnClientEnter | `sys_on_enter` (tabele postaci, przepis startowy) |
| Module OnPlayerTarget | `sys_on_target` (wybór składnika z plecaka) |
| Kocioł (placeable) OnUsed | `test_alc` |
| Skrzynia ze składnikami (placeable) OnUsed | `test_alc_kit` (tylko demo) |

Jeśli moduł ma już własne handlery, wywołaj odpowiednio `AlcCreateGlobalTables()`, `AlcOnClientEnter(oPC)`, `AlcOnPlayerTarget(oPC)`, `AlcOpenWindow(oPC)` z `lib_alc`. Skrypt `lib_alc_ev` jest skryptem eventów NUI okna.

## Blueprinty przedmiotów (do utworzenia w toolsecie)
Składniki (stackowalne, dowolny typ bazowy): `alc_ing_bloodmoss`, `alc_ing_silverleaf`, `alc_ing_nightshade`, `alc_ing_widowvenom`, `alc_ing_gravedust`, `alc_ing_ravenfeather`, `alc_ing_emberroot`, `alc_ing_sulfur`, `alc_ing_ghoulfat`, `alc_ing_wyrmscale`.

Produkty: `alc_pot_blood`, `alc_pot_antidote`, `alc_oil_fire`, `alc_pot_venom`, `alc_pot_shadow`, `alc_pot_vigil`, `alc_pot_dread`, `alc_pot_wyrmfire`. Efekty mikstur (item properties) ustawia projektant — moduł tylko je tworzy.

## Dodawanie własnych składników i receptur
Edytuj `AlcCreateGlobalTables()` w `sql_alc.nss` (seed to `INSERT OR REPLACE`, więc zmiany balansu wchodzą po restarcie). Receptury powinny różnić się od siebie o co najmniej 3 punkty esencji (dystans L1), inaczej podpowiedź „prawie” będzie dwuznaczna.

## Test
1. Postaw kocioł z `test_alc` i skrzynię z `test_alc_kit`, wejdź jako gracz.
2. Weź zestaw, otwórz kocioł, wskaż 2 × Krwawy mech, żar „Słaby” → Warz = Krwawa Esencja (znana od startu).
3. Krwawy mech + Pokrzyk-bez-pokrzyku: np. 2 × Srebrnolist, słaby żar → Antidotum Wdowy.
4. Siarka + Jad czarnej wdowy, żar „Piekielny” → odkrycie Płynnego Ognia Łowcy (test Wiedzy DC 20).

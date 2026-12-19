# Alchemy Lab — integracja

Brak NWNX. Wymaga NWN:EE (NUI, SQLite, `GetObjectByUUID`). Brak pliku DEMO-*.mod — pakowanie .mod nie jest możliwe w środowisku generującym ten moduł.

## Hooki
- `sys_on_load` → OnModuleLoad (tworzy tabele kampanii `alchemy`, seeduje składniki i receptury, buduje cache).
- `sys_on_enter` → OnClientEnter (tabele per-postać: `alc_known`, `alc_stats`).
- `test_alc` → OnUsed na placeable „stół alchemiczny”.
- `test_alc_stock` → OnUsed na placeable „skrzynia” (daje po 3 sztuki każdego składnika).

## Składniki
Item z tagiem `ALC_R_*` jest składnikiem, jeśli jego tag istnieje w tabeli `alc_reagents`. Własne składniki i receptury dodaj przez `AlcSeedReagent` / `AlcSeedRecipe` w `sql_alc.nss`.

## Do dopasowania do modułu
Resrefy w `AlcSeedRecipe` (`nw_it_mpotion001-004`) oraz bazowy resref składnika w `test_alc_stock` (`nw_it_msmlmisc22`) to standardowe przedmioty — podmień na własne blueprinty, jeśli któryś nie istnieje w twoim module.

## Test
1. Użyj skrzyni, potem stołu. Wybierz składniki z listy, kliknij „Warz”.
2. Receptury startowe (sumy esencji): Krwawy Mech x2 (Kr4) · Krwawy Mech + Popiół Grobowy (Kr2 Po2) · Krew Trolla + Siarka Piekielna (Si3 Kr2) · Krew Trolla + Siarka Piekielna + Szpik Kostny (Si3 Rt1 Kr3 Po1). Inne kombinacje dają szlam.
3. Podczas warzenia kliknij „Dodaj ognia”/„Przygaś”, by utrzymać żar w strefie.

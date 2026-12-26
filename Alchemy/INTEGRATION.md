# Alchemia - Kociol Alchemika

Brak NWNX. Dane per postac w SQLite obiektu (`SqlPrepareQueryObject`), tabele tworzone idempotentnie przy otwarciu kotla.

## Hooki
- `sys_on_target` -> Module OnPlayerTarget
- `sys_on_activate` -> Module OnActivateItem (mikstury uzywaja `UNIQUE POWER SELF ONLY`)
- `lib_alc_ev` -> skrypt zdarzen NUI (ustawiany automatycznie w `NuiCreate`)
- `test_alc` -> OnUsed placeable (kociol); przy pierwszym uzyciu daje zestaw skladnikow

## Skladniki
Dowolny item o tagu `ALC_R_BLOODWORT`, `ALC_R_MANDRAKE`, `ALC_R_GRAVEMOSS`, `ALC_R_BONEDUST`,
`ALC_R_BRIMSTONE`, `ALC_R_EMBERSCALE`, `ALC_R_BATWING`, `ALC_R_NIGHTIVY`.
`AlcCreateReagent(oPC, sTag, nCount)` tworzy je z `nw_it_gem001`; do loot-tabel mozna uzyc wlasnych blueprintow.
Mikstury powstaja z `nw_it_mpotion001` (nadpisywane tag, nazwa, wlasciwosci).

## Test
Postaw placeable z OnUsed = `test_alc`, uzyj go, wskaz skladniki, ustaw ogien i kliknij "Warz".
Przyklady: 2x Krwawnik + ogien 40-60 = Wywar Zywej Krwi; Krwawnik + Siarka + ogien 60-80 = Krew Zelaza.

Kod nie byl kompilowany w srodowisku autora (brak nwnsc) - skompiluj przed uzyciem.
Nie dolaczono DEMO .mod.

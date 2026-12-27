# Alchemy — Kocioł Alchemika

Bez NWNX i bez haka (UI korzysta wyłącznie z wbudowanych elementów NUI). Wymaga NWN:EE z SQLite (campaign + object DB).

## Hooki
| Event modułu | Skrypt |
|---|---|
| OnModuleLoad | `sys_on_load` |
| OnActivateItem | `sys_on_activate` (albo wywołaj `AlcDrinkFlask(oPC, oItem)` z własnego dispatchera) |

## Blueprinty w toolsecie
- 8 składników, resref = tag: `alc_grave_salt`, `alc_brimstone`, `alc_quicksilver`, `alc_bloodmoss`, `alc_nightshade`, `alc_ashroot`, `alc_wraith_dust`, `alc_ghoul_marrow` (najlepiej stackowalne).
- `alc_flask` — fiolka z tagiem `alc_flask`, item property *Cast Spell: Unique Power Self Only*. Nazwę i recepturę ustawia skrypt (`ALC_RECIPE` na przedmiocie).
- Placeable „kocioł” z OnUsed = `test_alc`; placeable „skrzynia zapasów” z OnUsed = `test_alc_stock` (demo).

## Test
1. Użyj skrzyni → 4 sztuki każdego składnika.
2. Użyj kotła, wrzuć 2x `Sól grobowa`, ustaw żar 20–50, „Warz” → Eliksir Kamiennej Skóry.
3. Żar ≥ 85 przy złych proporcjach → eksplozja kotła.
4. Wypij kilka fiolek pod rząd, by zobaczyć progi toksyn (60 / 100).

Receptury: tabela `alc_recipes` (baza kampanii `alchemy`), nowe dodasz przez `AlcSeedRecipe` w `sql_alc.nss`.

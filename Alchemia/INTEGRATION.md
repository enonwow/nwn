# Alchemia — integracja

Moduł bez NWNX. Wymaga NWN:EE z NUI i SQLite (`SqlPrepareQueryCampaign` / `SqlPrepareQueryObject`).

## Blueprinty do utworzenia w toolsecie
- `alc_ing` — zwykły item (Miscellaneous, stackowalny). Tag i nazwa ustawiane skryptem (`AlcGiveIngredient`).
- `alc_vial` — item z własnością *Cast Spell: Unique Power Self Only* (1 użycie/ładunek niepotrzebny — fiolka niszczy się po użyciu).

## Hooki modułu
| Event | Skrypt |
|---|---|
| OnModuleLoad | `sys_on_load` |
| OnClientEnter | `sys_on_enter` |
| OnActivateItem | `sys_on_activate` |
| NUI event script | `lib_alc_ev` (ustawiony w `NuiCreate`) |

## Test
1. Placeable „Kociołek” → OnUsed `test_alc`.
2. Placeable „Półka z ziołami” → OnUsed `test_alc_give` (daje po 3 sztuki każdego składnika).
3. Wybierz składniki, ustaw suwak ognia i naciśnij **Warz**. Na start sprawdź parę „Srebrokorzeń + Grobowy Mech” (żar ~40).

Receptury (campaign DB `alc`, tabela `alc_recipes`) są seedowane idempotentnie przy starcie modułu; wiedza i stopień sztuki gracza leżą w DB postaci (`alc_known`, `alc_skill`).

Źródła składników w świecie: `AlcGiveIngredient(oPC, nIng, nQty)` z `lib_alc` — wołaj z lootu, zbieractwa, sklepów.

# Karawana — integracja

Brak zależności od NWNX i brak nowych assetów w haku (UI to czyste widgety NUI). Wymaga NWN:EE z SQLite (`SqlPrepareQueryCampaign` / `SqlPrepareQueryObject`).

## Hooki
- `sys_on_load` → OnModuleLoad (tabela globalnego popytu w bazie kampanii `cvn`).
- `sys_on_enter` → OnClientEnter (tabele w bazie postaci, migracja kolumny `tolls`, wieści o czekających karawanach). Jeśli moduł ma już te skrypty, dopisz ich ciała do swoich.
- `test_cvn` → OnUsed dowolnego placeable (np. lada faktora); otwiera okno „Kantor Karawan”.
- `lib_cvn_ev` → skrypt zdarzeń NUI, ustawiany automatycznie przez `NuiCreate`.
- `lib_nui` / `lib_nui_utility` to kopie z reszty repo.

## Test
1. Skompiluj wszystkie `.nss` z `Scripts/`.
2. Postaw placeable, w OnUsed wpisz `test_cvn`, nadaj postaci złoto.
3. „Nowa wyprawa” → wybierz ładunek, szlak, ilość i straż → „Wyślij karawanę”.
4. Do testów zmniejsz `CVN_LEG_SECONDS` i `CVN_GRACE_SECONDS` w `lib_cvn_def.nss`.

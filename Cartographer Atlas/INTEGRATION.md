# Cartographer Atlas - integracja

Brak NWNX. Wymaga NWN:EE z NUI i SQLite (`SqlPrepareQueryObject` / `SqlPrepareQueryCampaign`).
Nie dolaczono `DEMO-Atlas.mod` - w srodowisku autora nie dalo sie spakowac modulu.
Skryptow nie skompilowano (brak `nwnsc`); przed uzyciem przepusc je przez kompilator.
Teksty dla gracza sa bez ogonkow (jak w `Alchemia`/`Mailbox`), zeby uniknac problemow z kodowaniem.

## Hooki
| Zdarzenie modulu | Skrypt |
|---|---|
| OnModuleLoad | `sys_on_load` (tabela `atl_areas` w bazie kampanii `atl`, rejestr wszystkich obszarow) |
| OnClientEnter | `sys_on_enter` (tabele postaci, start tickera rysowania mapy) |
| OnPlayerTarget | `sys_on_target` (pinezki, kopiowanie mapy, dolewanie atramentu) |
| OnUsed placeable | `test_atl` |

Skrypt zdarzen NUI: `lib_atl_ev` (stala `ATL_EV_SCRIPT`).

## Przedmioty
- Kalamarz: tag `atl_inkwell`, zmienna int `atl_ink` (0-250). Bez niego mapa sie nie rysuje.
- Flakonik: tag `atl_ink_vial`, dodaje 60 atramentu (przycisk "Dolej atramentu").
`test_atl` wydaje oba ze zwyklego blueprintu (`ATL_DEMO_BLUEPRINT`); w prawdziwym module zrob osobne blueprinty.

## Test
1. Postaw placeable z OnUsed = `test_atl` i uzyj go - dostajesz kalamarz (150) oraz flakonik, otwiera sie Atlas.
2. Chodz po obszarze: co 6 s pioro nanosi pola w promieniu ~2 kratek (1 atrament za nowe pole).
3. "Zaznacz miejsce" wybiera pinezke z listy, wpisuje notatke i wskazuje punkt na ziemi.
4. Przy 25% / 55% / 85% pokrycia dostajesz bonusy znajomosci terenu (Spot/Listen, +Search/Move Silently, +1 dodge AC).
5. Pola nieodwiedzone przez 3 dni czasu rzeczywistego blakna i nie licza sie do bonusu - trzeba je odswiezyc.

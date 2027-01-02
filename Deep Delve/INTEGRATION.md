# Deep Delve (Kopalnia)

Minigra gornicza w NUI: siatka 5x5 skaly, w ktorej kilofem odslaniasz ruda i zagrozenia, a belkami rozbrajasz to, co ukryte. Im glebiej, tym wiecej srebra i kamieni, ale tez gazu i slabych stropow. Brak NWNX.

## Hooki

| Skrypt | Gdzie podpiac |
|---|---|
| `sys_on_load` | OnModuleLoad (tworzy tabele kampanii `deep_delve`) |
| `sys_on_enter` | OnClientEnter (tworzy tabele `mine_skill` na postaci, czysci stan sesji) |
| `test_mine` | OnUsed placeable'a-zyly |
| `lib_mine_ev` | skrypt zdarzen NUI (`MINE_EV_SCRIPT`), nic nie trzeba podpinac recznie |

## Blueprinty do przygotowania w module

- przedmiot o tagu `mine_pickaxe` (kilof, wymagany w ekwipunku)
- stackowalne: `mine_ore_iron`, `mine_ore_silver`, `mine_gem_raw` (resrefy w `lib_mine_def.nss`)
- placeable zyly z **unikalnym tagiem** (tag to klucz cooldownu w bazie) i zmiennymi lokalnymi:
  `MINE_TIER` (1-3), opcjonalnie `MINE_VEIN_NAME`, oraz `MINE_GIVE_PICKAXE` = 1 tylko dla dema

## Test

Postaw placeable z `test_mine` w OnUsed i `MINE_GIVE_PICKAXE` = 1, uzyj go. Kucie ujawnia pole; liczba w polu to zagrozenia wokol (jak w saperze). Zawal 100% zabiera polowe zelaza i rani. Dane: `deep_delve` (kampania: wyczerpanie zyl), `mine_skill` (postac: xp, statystyki).

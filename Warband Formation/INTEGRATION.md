# Warband Formation — Integration Guide

## Opis

System formacji bojowych dla grup graczy. Lider otwiera okno NUI, wybiera
formację spośród czterech dostępnych i aplikuje bufory/kary dla całego oddziału.
Formacja jest sprawdzana co 6 sekund — gdy gracze się rozejdą lub stracą
wymagany ekwipunek, formacja automatycznie pęka.

## Wymagania

| Zależność     | Wymagana | Uwagi                                |
|---------------|----------|--------------------------------------|
| NWN:EE patch  | 8193.36+ | NuiList, TagEffect, GetEffectTag     |
| NWNX          | Nie      | Brak zależności NWNX                 |
| SQLite        | Tak      | Wbudowane w NWN:EE (`SqlPrepareQueryCampaign`) |

## Instalacja

### 1. Skrypty do HAK

Skopiuj wszystkie pliki z `Warband Formation/Scripts/` do folderu HAK modułu:

```
lib_nui.nss
lib_nui_utility.nss
sql_wbf.nss
lib_wbf_def.nss
lib_wbf.nss
lib_wbf_ev.nss
sys_on_load.nss
sys_on_hb.nss
test_wbf.nss
```

### 2. Hooki modułu

**OnModuleLoad** — dodaj wywołanie:
```nss
#include "lib_wbf_def"
// ...
WbfCreateTables();
```
Lub jeśli korzystasz z `sys_on_load.nss` bezpośrednio, ustaw go jako skrypt
OnModuleLoad (lub wywołaj z istniejącego OnModuleLoad).

**OnModuleHeartbeat** — dodaj wywołanie co 6 sekund:
```nss
#include "lib_wbf"
// ...
WbfOnModuleHeartbeat();
```
Lub ustaw `sys_on_hb.nss` jako skrypt OnModuleHeartbeat (jeśli slot jest wolny).

### 3. Placeable — punkt otwierania UI

Utwórz placeable (np. tablica rozkazów, stół dowódcy) z:
- `Tag`: dowolny
- `OnUsed`: `test_wbf`

Gracze używają placeabla, by otworzyć okno formacji.

### 4. Otwieranie UI z innych miejsc

Aby otworzyć okno bezpośrednio z innego skryptu:
```nss
#include "lib_wbf"
WbfOpenWindow(oPC);
```

## Formacje

| ID | Nazwa            | Wymagania               | Efekty                               |
|----|------------------|-------------------------|--------------------------------------|
|  1 | Zelazna Linia    | 2+ graczy, min. 2 tarcze| +2 PZ pancerza (unik), −15% ruchu    |
|  2 | Szpica Wilkow    | 3+ graczy               | +2 do trafienia, +10% ruchu          |
|  3 | Zolw             | 3+ graczy, wszyscy tarcze| +4 PZ pancerza (unik), odp. na oglusenie, −30% ruchu |
|  4 | Sfora Lowiecka   | 4+ graczy               | +3 do trafienia, odpornosc na strach |

## SQL

Dane logowane w kampanii `wbf`, tabela `wbf_sessions`:
```sql
CREATE TABLE IF NOT EXISTS wbf_sessions (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    leader_uuid  TEXT    NOT NULL,
    formation_id INTEGER NOT NULL,
    member_count INTEGER NOT NULL DEFAULT 1,
    activated_at INTEGER NOT NULL DEFAULT 0,
    duration_sec INTEGER NOT NULL DEFAULT 0
);
```

## Co celowo pominięto

- Interfejs wyboru konkretnych uczestników — system bierze pierwszych dostępnych
  spełniających warunki, bez możliwości ręcznego wskazania kto wchodzi w skład.
- Efekty wizualne (particle VFX, animacje) — można dodać przez `PlayAnimation`
  lub NWNX_Effect w `WbfApplyFormationEffects`.
- Powiadomienia dźwiękowe (PlaySound) — trywialne do dodania w WbfActivate.
- Formacje dla NPC-ów — system obsługuje wyłącznie graczy (GetIsPC).
- Więcej niż 4 formacje — schema jest rozszerzalna przez dodanie nowego
  `WBF_FORM_*` i obsługi w switch-ach w `lib_wbf.nss`.

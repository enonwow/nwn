# Hunter's Lament — Integracja

## Zależności

- **NWN:EE** (testuję na 8193.36.9) — wymaga `nw_inc_nui` z wbudowanej biblioteki NUI.
- Brak wymagań NWNX.
- SQLite persistence: kampania o nazwie `hunt` (parametr `SqlPrepareQueryCampaign`).

## Pliki do skryptów modułu

Skopiuj wszystkie pliki z `Hunter's Lament/Scripts/` do folderu `scripts/` swojego modułu.

## Hooki modułu

| Zdarzenie      | Skrypt               | Co robi                                     |
|---------------|----------------------|---------------------------------------------|
| OnModuleLoad  | `sys_on_load`        | Tworzy tabele SQL, czyści stare pułapki     |
| OnClientEnter | `sys_on_enter`       | Informuje gracza o nieukończonym ćwiartowaniu |

Jeśli masz już własne skrypty dla tych eventów, dołącz wywołanie przez `ExecuteScript`:

```nss
// w swoim on_load.nss:
ExecuteScript("sys_on_load", GetModule());

// w swoim on_enter.nss:
ExecuteScript("sys_on_enter", GetEnteringObject());
```

## Demo placeable

1. Stwórz dowolny Placeable w toolsecie (np. kamień, skrzynka, drewniana tablica).
2. Ustaw `OnUsed` → `test_hunt`.
3. Opcjonalnie dodaj lokalne zmienne na placeablu:
   - `HUNT_DEMO_MODE` (Int) = `1` → wejście w tryb demo (symuluje zabitą zwierzynę)
   - `HUNT_DEMO_ANIMAL` (Int) = 1–5 → typ zwierzęcia (1=wilk, 2=dzik, 3=jeleń, 4=niedźwiedź, 5=mroczny wilk)

## Integracja z walką — OnCreatureDeath

Aby pułapka "Tropienie" faktycznie spawnowała zwierzynę i wywoływała ćwiartowanie automatycznie po walce, dodaj do hooka `OnCreatureDeath` modułu:

```nss
#include "lib_hunt"

// w module OnCreatureDeath:
object oKiller = GetLastKiller();
object oDead   = OBJECT_SELF;
if(GetIsPC(oKiller) && GetLocalInt(oKiller, "HUNT_PENDING_KILL") > 0)
    HuntOnAnimalKilled(oKiller, oDead);
```

Spawnowanie zwierzyny po "Tropię": dodaj do logiki `HuntDoStalk` wywołanie `CreateCreature` z tagiem `hunt_<numer_typu>` (np. `hunt_1` = wilk). Możesz użyć resrefów wbudowanych NWN lub własnych z HAK.

## HAK — wymagane resrefy przedmiotów

Poniższe resrefy muszą istnieć w HAK modułu (lub być zastąpione własnymi w `lib_hunt_def.nss`):

| Stała               | ResRef         | Opis                   |
|--------------------|----------------|------------------------|
| `HUNT_ITEM_HIDE`   | `hunt_hide`    | Skóra zwierzęca        |
| `HUNT_ITEM_MEAT`   | `hunt_meat`    | Surowe mięso           |
| `HUNT_ITEM_BONE`   | `hunt_bone`    | Kość                   |
| `HUNT_ITEM_SINEW`  | `hunt_sinew`   | Ścięgno                |
| `HUNT_ITEM_FANG`   | `hunt_fang`    | Kieł                   |
| `HUNT_ITEM_TUSK`   | `hunt_tusk`    | Ciosowy dzika          |
| `HUNT_ITEM_ANTLER` | `hunt_antler`  | Poroże                 |
| `HUNT_ITEM_CLAW`   | `hunt_claw`    | Szpon niedźwiedzia     |
| `HUNT_ITEM_DIRE_HEART` | `hunt_direhrt` | Mroczne serce      |

Możesz użyć istniejących resrefów z bazy NWN zamiast tworzyć nowe — wystarczy podmienić stałe w `lib_hunt_def.nss`.

## Opcjonalne: lokalna zmienna obszaru dla stronniczości zwierzyny

Na każdym obszarze możesz ustawić:
- `HUNT_AREA_ANIMAL` (Int) = 1–5 → typ zwierzyny preferowany w tym obszarze (70% szans na ten typ)

Np. obszar bagna → `HUNT_AREA_ANIMAL = 4` (niedźwiedź).

## Parametry do dostrojenia

W `lib_hunt_def.nss`:
- `HUNT_MAX_TRAPS` (domyślnie 5) — max aktywnych pułapek na gracza
- `HUNT_TRAP_WAIT_MINUTES` (domyślnie 30) — czas oczekiwania na sprawdzenie pułapki
- `HUNT_TRAP_CATCH_CHANCE` (domyślnie 60%) — bazowa szansa złapania czegoś
- `HUNT_HARVEST_DC_BASE` (domyślnie 12) — podstawowy poziom trudności ćwiartowania
- `HUNT_TRACK_COOLDOWN_S` (domyślnie 120) — cooldown w sekundach między szukaniem tropów

## Co celowo pominięto

- Spawnowanie zwierzyny (zależy od zasobów HAK i struktury modułu).
- Receptury craftingowe korzystające z komponentów (do integracji z alchemią/kowalstwem).
- System handlu trofeami z NPC kupcem.
- Specjalne efekty buff/debuff z komponentów (przeznaczone do rozszerzenia przez autora modułu).

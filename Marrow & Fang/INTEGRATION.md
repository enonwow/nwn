# Marrow & Fang — Instrukcja integracji

## Co to robi

System zbierania części z trupów potworów i wytwarzania z nich przedmiotów na **Stole Rzeźnika**.
Gracz klika truchło, otwiera panel NUI z listą dostępnych części (skóra, kości, organy, łuski itd.),
wykonuje rzut na **Przeżycie** i zbiera części do magazynu. Przy Stole Rzeźnika
otwiera panel receptur — zielone = do wykonania, szare = brak składników — i wytwarza
nowe przedmioty.

## Wymagane hooki

### OnModuleLoad
Dołącz `sys_on_load.nss` lub wywołaj `MfCreateTables()` z istniejącego skryptu OnLoad.

### Śmierć stworów (jeden z dwóch sposobów)

**Wariant A — NWNX_Events (zalecany):**
```nss
#include "nwnx_events"
// W istniejącym sys_on_load:
NWNX_Events_SubscribeEvent("NWNX_ON_CREATURE_DEATH_AFTER", "sys_on_death");
```

**Wariant B — ręcznie w toolsecie:**
Ustaw `sys_on_death` jako skrypt OnDeath na każdym stworzeniu, które ma być harvestowalne.

### Stół Rzeźnika (placeable warsztat)
1. Umieść dowolny placeable (zalecany: stół roboczy lub blok rzeźniczy z HAK).
2. W toolsecie **nie ustawiaj** żadnych local intów `MF_RACIAL_TYPE` / `MF_CR`.
3. Ustaw `test_mf` jako jego skrypt **OnUsed**.

## Zależności NWNX

| Moduł NWNX           | Wymagany | Uwagi                                                        |
|----------------------|----------|--------------------------------------------------------------|
| NWNX_Events          | Wariant A| Automatyczne truchła po śmierci stwora                       |
| NWNX_Object          | Nie      | Nieużywany                                                   |

Bez NWNX działają wyłącznie warsztaty (Stół Rzeźnika). Truchła muszą być tworzone ręcznie.

## Resrefy HAK

| Stała w kodzie   | Zalecany resref w HAK | Fallback NWN vanilla |
|------------------|-----------------------|----------------------|
| `MF_CORPSE_RESREF` | `mf_corpse`         | `plc_boneleg`        |
| Wytwarzane itemy | `mf_fur_lining` itd. | Różne vanilla resrefy|

## Schemat SQL

Baza: `nwn_marrow` (plik `nwn_marrow.db` obok modułu).

```sql
mf_parts   (id, player_uuid, part_type, quality, quantity)
mf_crafted (id, player_uuid, recipe_id, quality, crafted_at)
```

## Testowanie bez NWNX

1. W toolsecie stwórz placeable z `OnUsed = test_mf`.
2. Ustaw na nim local int `MF_RACIAL_TYPE` = np. `4` (RACIAL_TYPE_DRAGON = 4)
   i `MF_CR` = np. `10`.
3. Uruchom serwer, podejdź do placeable i użyj go — otworzy się okno zbierania.
4. Po zebraniu, podejdź do Stołu Rzeźnika (bez local intów MF_*) — otworzy się warsztat.

## Co celowo pominięto

- Degradacja świeżości składników — uproszczono do trwałego magazynu.
- Specjalne efekty mechaniczne wytwarzanych przedmiotów (odporność na ogień, bonus AC itd.)
  wymagają ustawienia itemproperties przez NWNX_Item lub dodatkowego skryptu OnEquip;
  obecna implementacja tworzy przedmiot z opisem — właściwości zostaw serwerowym skryptom.
- Animacje (klękanie przy truchle) — możliwe przez `PlayAnimation`.
- Ochrona przed AFK-farmingiem (cooldown między zbieraniami) — do dodania w `MfAttemptHarvest`.

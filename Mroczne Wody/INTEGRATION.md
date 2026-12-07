# Mroczne Wody — Integration Guide

## Overview

A fishing minigame for dark-fantasy NWN modules. Players interact with water-side
placeables to open an NUI panel, cast their line, and attempt to catch one of 13
fish types spread across four cursed water zones.

## Hooks to wire up

| Event              | Script                    |
|--------------------|---------------------------|
| Module → OnLoad    | `sys_on_load`             |
| Placeable → OnUsed | `test_fish` (or custom)   |

The `OnClientEnter` hook (`sys_on_enter`) is included as a stub; wire it up if
you extend the module with per-player registration (starter rod grant, etc.).

## Creating fishing spots

1. Place any placeable in the Toolset near water.
2. Set its **OnUsed** script to `test_fish` (or your own wrapper).
3. Set the local integer **`FISH_ZONE_TYPE`** on the placeable:

| Value | Zone name          | Fish available                              |
|-------|--------------------|---------------------------------------------|
| 1     | Spokojny Staw      | Płoć, Okoń, Leszcz, Szczupak, Sum          |
| 2     | Nurt Rzeki         | Płoć, Okoń, Leszcz, Szczupak, Pstrąg, Łosoś Popiołu |
| 3     | Przeklęte Jezioro  | Płoć, Okoń, Leszcz, Szczupak, Sum, Zatruty Sum, Karp Nocy, Rekin Czarnych Wód |
| 4     | Mroczna Sadzawka   | Płoć, Okoń, Węgorz Błędny, Żyjące Oko, Srebrzysty Duch |

Leave `FISH_ZONE_TYPE` at 0 or unset to default to zone 1 (pond).

## Fish items

Catches are created as renamed `nw_it_food001` items. If you add custom blueprints
to your HAK, change the `item_resref` entries in `lib_fish_def.nss → FishBuildCatalogue()`.

Each fish item carries three local integers:

| Variable        | Meaning                                               |
|-----------------|-------------------------------------------------------|
| `FISH_FOOD_HP`  | HP healed (negative = damage) if used as food        |
| `FISH_CORRUPTED`| 1 = apply Constitution drain on use                  |
| `FISH_ID`       | Catalogue ID for scripted interactions               |

Wire up an **OnActivateItem** script reading these locals to implement actual
eating effects. A minimal example:

```nss
void main()
{
    object oItem = GetItemActivated();
    object oPC   = GetItemActivator();
    int nHP      = GetLocalInt(oItem, "FISH_FOOD_HP");
    int nCorrupt = GetLocalInt(oItem, "FISH_CORRUPTED");
    if(nHP > 0)   ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectHeal(nHP), oPC);
    if(nHP < 0)   ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(-nHP, DAMAGE_TYPE_MAGICAL), oPC);
    if(nCorrupt)  ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                      EffectAbilityDecrease(ABILITY_CONSTITUTION, 2), oPC, 60.0);
    DestroyObject(oItem);
}
```

## Persistence

The module uses a campaign database named **`fish`** (two tables):

- `fish_log` — full catch history per player UUID.
- `fish_records` — personal best per zone per player UUID.

No external tools (NWNX, etc.) are required.

## Deliberately omitted

- **Bait / rod items** — no item prerequisites; any player can fish anywhere.
  Add inventory checks in `test_fish.nss` to gate access behind a rod item.
- **Day/night modifiers** — all zones fish the same regardless of time.
  Add a `GetIsNight()` check in `FishRollCatch` to bias toward rarer fish.
- **Party sharing** — catches go only to the activating PC.
- **Fishing skill check** — success is always guaranteed once the player
  clicks in time; add a `d20 + GetSkillRank(SKILL_SET_TRAP, oPC)` roll in
  `FishResolveReel` to gate success behind a skill.

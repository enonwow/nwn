# Absolution — Integration Guide

## Hooks to wire in

### 1. OnModuleLoad
```nss
#include "sys_on_load"
// or inline:
AbsCreateTables();
```

### 2. OnClientEnter
```nss
#include "sys_on_enter"
// or inline:
AbsRefreshAllEffects(GetEnteringObject());
```

### 3. OnCreatureDeath (optional — for service penance)
```nss
#include "lib_abs"
// inside your existing OnCreatureDeath script:
if(GetTag(OBJECT_SELF) == "abs_enemy")
    AbsOnKillEnemy(GetLastDamager());
```
Tag any creature(s) you want to count toward blood-penance service with the tag `abs_enemy`.

### 4. Shrine placeables (optional — for prayer penance)
On any holy-site placeable's OnUsed event:
```nss
#include "lib_abs"
AbsOnShrineUse(GetLastUsedBy());
```
Tag the placeable with `abs_shrine` for documentary clarity (not required by the script).

### 5. Opening the confessional UI
Add any placeable (e.g. ResRef `abs_confessor`) and set its OnUsed to `test_abs` for
a quick demo, or call `AbsCreateWindow(oPC)` from your own NPC dialogue / area event.

---

## Adding sin marks from your own systems

```nss
#include "lib_abs"
// When a PC commits a relevant transgression:
AbsAddMarks(GetObjectUUID(oPC), ABS_SIN_BLOOD,    1);  // e.g. killing a neutral
AbsAddMarks(GetObjectUUID(oPC), ABS_SIN_GREED,    1);  // e.g. stealing
AbsAddMarks(GetObjectUUID(oPC), ABS_SIN_DARKNESS, 1);  // e.g. casting a necromancy spell

// Re-apply tiered effects immediately so the PC feels the change:
AbsRefreshAllEffects(oPC);
```

---

## NWNX dependencies

None. The module uses only vanilla NWN:EE functions (NUI, SQLite, TagEffect).

---

## SQL campaign database

Name: `absolution`
Tables: `abs_sins`, `abs_penances`
Created idempotently on module load — safe to call multiple times.

---

## What is intentionally omitted

- **HAK / visual assets** — no custom background image or icons required; the window
  uses the engine default NUI styling.  Add `abs_confess_bg` to your HAK to get a
  custom gothic backdrop (reference it in `AbsBuildMainView` with NuiDrawListImage).
- **Automated sin detection** — sin marks are not auto-wired to OnSpellCast or
  OnItemAcquired to keep the system non-invasive.  Wire them explicitly from your
  existing event scripts as shown above.
- **Sin caps** — marks can grow without bound; there is no upper limit enforced.
  Tier 3 activates at 8+ marks and stays there, so the system is forgiving of
  accumulated sins after a long offline gap.

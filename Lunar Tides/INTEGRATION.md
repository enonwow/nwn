# Lunar Tides — integracja z modułem NWN

## Co to robi

Lunar Tides śledzi 28-dniowy cykl księżycowy i nakłada na graczy efekty
mechaniczne zmieniające się wraz z fazą. Każda z 8 faz daje inne bonusy
do umiejętności lub ataku oraz ustawia flagi kampanii dla innych systemów
(wilkołaki, nieumarli, nekromancja). Gracz może otworzyć **Almanach Lunarny**
(NUI) aby sprawdzić fazę, 28-dniowy kalendarz i aktywne efekty.

## Podpięcie hooków

### Minimum (bez NWNX)

| Zdarzenie modułu | Skrypt                              |
|-----------------|-------------------------------------|
| OnModuleLoad    | `sys_on_load` (lub dodać `LunCreateTables()` i `LunAdvanceMoon()` do istniejącego) |
| OnClientEnter   | `sys_on_enter` (lub wywołać `LunAdvanceMoon(); LunApplyEffects(GetEnteringObject());`) |

### Zalecane

Ustaw `test_lun` jako `OnUsed` na placeable (np. teleskop lub kamienny krąg).

## Stałe konfiguracyjne

W `lib_lun_def.nss`:

```nss
const float LUN_HOURS_PER_DAY = 1.0; // 1 h = 1 dzień księżycowy
```

Zmień wg tempa gry:
- `0.5` — faza co 30 min (szybkie sesje)
- `4.0` — faza co 4 h (slow persistent world)
- `24.0` — jeden dzień realny = jeden dzień księżycowy

## Integracja z innymi systemami

Moduł publikuje aktualną fazę jako zmienną kampanii:

```nss
int nPhase = GetCampaignInt("lun", "LUN_CURRENT_PHASE");
```

Wartości faz (`LUN_PHASE_*`) zdefiniowane w `lib_lun_def.nss`.

### Wilkołaki (lycanthropy module)

Ustaw `SetLocalInt(oPC, "LUN_IS_LYCANTHROPE", TRUE)` na postaci.
Podczas Pełni (`LUN_PHASE_FULL`) Lunar Tides wysyła ostrzeżenie i informację
do systemu wilkołactwa przez FloatingText + wiadomość. Właściwa przemiana
powinna być w module wilkołactwa; tu tylko trigger.

### Nieumarli / Nekromancja

Gdy `nPhase == LUN_PHASE_NEW || nPhase == LUN_PHASE_WANCRESCENT`,
nieumarli mogą być wzmacniani. Sprawdź fazę przy spawnie:

```nss
#include "lib_lun_def"
// w OnCreatureSpawn wroga-nieumarłego:
int nPhase = GetCampaignInt("lun", LUN_CVAR_PHASE);
if(nPhase == LUN_PHASE_NEW || nPhase == LUN_PHASE_WANCRESCENT)
    ApplyEffectToObject(DURATION_TYPE_PERMANENT,
        SupernaturalEffect(EffectTemporaryHitpoints(GetMaxHitPoints(OBJECT_SELF) / 2)),
        OBJECT_SELF);
```

## Zależności NWNX

Żadnych. Moduł działa na czystym NWN:EE bez żadnych pluginów NWNX.

Opcjonalne ulepszenie: NWNX_Creature do wykrywania domeny Nekromancji
zamiast sprawdzania klasy Czarownika/Maga.

## Pliki w repozytorium

```
Lunar Tides/Scripts/
├── lib_lun_def.nss     — stałe, fazy, pomocniki danych
├── lib_lun.nss         — rdzeń: zaawansowanie, efekty, NUI
├── lib_lun_ev.nss      — handler eventów NUI
├── sql_lun.nss         — schemat SQLite i zapytania
├── sys_on_load.nss     — init na OnModuleLoad
├── sys_on_enter.nss    — efekty na OnClientEnter
├── test_lun.nss        — placeable OnUsed (DM: przesuń fazę o 1 dzień)
├── lib_nui.nss         — współdzielona biblioteka NUI (kopia z Mailbox)
└── lib_nui_utility.nss — pomocniki NUI (kopia z Mailbox)
```

## Co celowo pominięto

- Wizualne zmiany krajobrazu/pogody zależne od fazy (to Weather Overlays)
- Automatyczna przemiana wilkołaków (to Lycanthropy module)
- Wpływ na czary przez mechanizm spellfailure — NWN nie daje hook na rzut czarów bez NWNX
- Fazy z efektami per klasa prestiżowa — za dużo klas do obsłużenia bez 2DA-lookup

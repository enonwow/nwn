# Psychometria — Dotyk Przeszłości: Instrukcja integracji

## Wymagania

| Wymaganie | Uwaga |
|-----------|-------|
| NWN:EE 8193.36.9+ | NUI API (`NuiCreate`, `NuiBind`, `NuiSwap`) |
| NWNX | Niewymagany |
| Campaign DB | Używana pod nazwą `"psych"` |

## Pliki do dodania do HAK/override

Moduł nie wymaga niestandardowych zasobów (ikon, dźwięków, modelek). Wszystkie skrypty są samowystarczalne.

## Podpięcia hooków

### 1. OnModuleLoad
Wywołaj `PsychCreateTables()` z `lib_psych_def.nss`.
```
// W istniejącym sys_on_load.nss:
#include "lib_psych_def"
// ... (reszta kodu)
PsychCreateTables();
```
Lub podepnij skrypt `sys_on_load.nss` bezpośrednio jako OnModuleLoad (jeśli nie ma konfliktu).

### 2. OnClientEnter
Wywołaj `PsychEnsureInsightRow(oPC)` dla każdego wchodzącego gracza.
```
#include "lib_psych_def"
object oPC = GetEnteringObject();
if(GetIsPC(oPC) && !GetIsDMPossessed(oPC))
    PsychEnsureInsightRow(oPC);
```

### 3. OnPlayerTarget
Podepnij `sys_on_target.nss` lub wywołaj jego zawartość w istniejącym handlerze.

### 4. OnCreatureDeath (opcjonalny, dla imprints)
Aby broń gracza zapamiętywała zabójstwa, podepnij `sys_on_kill.nss`
jako OnCreatureDeath NPC-ów (skrypt na creature lub globalny handler).

Aby ekwipunek zapamiętywał śmierć właściciela:
- Dla graczy: podepnij `sys_on_death.nss` do `OnPlayerDeath`.
- Dla NPC: dodaj wywołanie w globalnym OnCreatureDeath.

### 5. NUI event handler
Zarejestruj `lib_psych_ev` jako skrypt obsługi eventów NUI:
```
// W istniejącym sys_on_nui_event.nss:
#include "lib_psych_ev"
// albo wywołaj ExecuteScript("lib_psych_ev", oPC)
```
Albo ustaw `lib_psych_ev` jako wartość stałej `PSYCH_EV_SCRIPT`
w `lib_psych_def.nss` i podepnij do globalnego OnNUIEvent.

## Interfejs gracza

Gracz otwiera okno Psychometrii przez:
- Użycie placeable z podpiętym `test_psych.nss` (np. "Kamień Pamięci")
- Konwersację z NPC-psychometristą (wywołaj `PsychOpen(oPC)` z noda)
- Feat specjalny (stwórz feat w toolsecie, wywołaj `PsychOpen` w jego efekcie)

## Autorskie wizje DM

Aby dodać unikalną narrację do konkretnego przedmiotu w toolsecie:
```
SetLocalString(oItem, "PSYCH_NOTE", "Tekst wizji po polsku...");
```
Wizja DM pojawia się wyłącznie przy jakości Good lub Wybornej, zastępując generowaną treść.

## Dane kampanii

Moduł tworzy trzy tabele w bazie kampanii `"psych"`:
- `psych_imprints` — historia bojowa przedmiotów (kill/death events)
- `psych_insight` — pula wglądu per postać
- `psych_vision_log` — dziennik wizji per postać (max 30 wpisów)

## Co celowo pominięto

- **System restowania**: moduł nie obsługuje samodzielnie eventu OnPlayerRest.
  Wywołaj `PsychRestoreChargesOnRest(oPC, 2)` we własnym OnPlayerRest handlerze.
- **UI dla DM**: DM może zarządzać notatkami przez toolset (SetLocalString).
  Brak dedykowanego panelu DM-a.
- **Dźwięki/efekty wizualne**: brak niestandardowych assetów. Możesz dodać
  `PlaySound("gui_gui_trans")` lub efekt VFX w `PsychDoReadItem` wedle uznania.
- **Lokalizacja po angielsku**: stringi widoczne dla gracza są po polsku zgodnie
  z konwencją projektu. Identyfikatory kodu — po angielsku.

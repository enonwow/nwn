# Grave Robber — Integration Guide

## Co to robi

System pozwala graczom okradać groby (placeables) za pomocą specjalnego przedmiotu
(Zestaw Złodzieja Grobów). Każdy grób ma poziom od 0 (nędznik) do 4 (starożytny),
który decyduje o wartości łupu, poziomie ryzyka pułapki i prawdopodobieństwie klątwy.

Każde zbezczeszczenie dodaje punkty do persystentnego licznika PC. Przy progach
(10 / 30 / 60 / 100 pkt) postać otrzymuje tytuł i kary do atrybutów. Zapieczętowanie
grobu po rozkopaniu lub oddanie szacunku zmniejsza licznik.

## Pliki

```
Grave Robber/Scripts/
  sql_grob.nss        — schemat SQLite i zapytania
  lib_grob_def.nss    — stałe, ID bindów, ID przycisków, deklaracje
  lib_grob.nss        — logika, budowniczy NUI, handlery akcji
  lib_grob_ev.nss     — główny handler zdarzeń NUI (skrypt eventu)
  sys_on_load.nss     — hook OnLoad modułu (tworzy tabele)
  test_grob.nss       — skrypt OnUsed dla placeabla grobu
  lib_nui.nss         — współdzielone helpers NUI (kopia)
  lib_nui_utility.nss — współdzielone helpers NUI (kopia)
```

## Zależności

- **NWN:EE** — wymagane dla NUI API (`NuiCreate`, `NuiSetBind` itd.)
- **SQLite** (wbudowany w NWN:EE) — baza `"grave_robber"` w campaign db
- **Brak NWNX** — moduł działa bez żadnych rozszerzeń NWNX

## Jak włączyć w istniejącym module

### 1. Skrypty

Skopiuj wszystkie pliki `.nss` z folderu `Grave Robber/Scripts/` do HAK lub
folderu skryptów modułu.

**Uwaga:** Jeśli twój moduł ma już `lib_nui.nss` i `lib_nui_utility.nss`, pomiń
te dwa pliki i upewnij się, że twoje wersje zawierają `GetNuiScaleDimension`
i `CreateEmptyRow`.

### 2. OnLoad modułu

W skrypcie OnLoad modułu dodaj wywołanie:

```nwscript
#include "lib_grob_def"
// ...
GrobCreateTables();
```

Albo użyj dostarczonego `sys_on_load.nss` bezpośrednio, jeśli moduł nie ma
jeszcze żadnego OnLoad.

### 3. Groby w toolsecie

1. Umieść dowolny placeable (np. nagrobek, grób) na mapie.
2. Ustaw na nim zmienne:
   - `GROB_TIER` (int) — poziom grobu 0–4
   - `GROB_EPITAPH` (string, opcjonalnie) — własny napis nagrobkowy
3. Jako skrypt OnUsed przypisz `test_grob`.

### 4. Przedmiot — Zestaw Złodzieja Grobów

Stwórz w toolsecie item (np. na bazie „Thief's Tools") i ustaw mu tag: `gr_tools`.

Aby wyłączyć wymóg narzędzi (każdy może okradać bez przedmiotu), ustaw w
`lib_grob_def.nss`:
```nwscript
const int GROB_TOOLS_REQUIRED = FALSE;
```

### 5. Pokuty (opcjonalne)

Aby gracze mogli zmniejszyć zbezczeszczenie, wywołaj w odpowiednim NPC dialogu:

```nwscript
#include "lib_grob_def"
// ...
string sPCUuid = GetObjectUUID(oPC);
int nNow = GetUnixTimeStamp();  // lub strftime przez SQL
int nLast = GrobGetPenanceTime(sPCUuid);
if((nNow - nLast) >= GROB_PENANCE_COOLDOWN)
{
    GrobChangeDesecration(sPCUuid, -25);
    GrobSetPenanceTime(sPCUuid);
    SendMessageToPC(oPC, "[Pokuta] Spowiedź przyjęta. Zbezczeszczenie zmniejszone o 25.");
}
```

## Strojenie mechaniki

Wszystkie progi, kary i wartości złota modyfikujesz przez stałe w `lib_grob_def.nss`:

| Stała                    | Domyślnie | Opis                            |
|--------------------------|-----------|---------------------------------|
| `GROB_DESECR_WARN`       | 10        | Próg "Podejrzany"               |
| `GROB_DESECR_PROFANER`   | 30        | Próg "Profaner" + kara Cha      |
| `GROB_DESECR_DEFILER`    | 60        | Próg "Kaliciel" + kara Cha+Wis  |
| `GROB_DESECR_MAX`        | 100       | Próg "Bezczeszciel" + pełna klątwa |
| `GROB_DESECR_PER_ROB`    | 10        | Zbezczeszczenie za rozkopanie   |
| `GROB_DESECR_PER_RESEAL` | 2         | Redukcja za zapieczętowanie     |
| `GROB_RESPECT_GOLD`      | 10        | Koszt złota za oddanie szacunku |
| `GROB_PENANCE_COOLDOWN`  | 86400     | Cooldown pokuty (sekundy)       |

## Co celowo pominięto

- **Generowanie przedmiotów** — grób zwraca wyłącznie złoto + opis tekstowy.
  DM może rozszerzyć `GrobRollLootDesc` o `CreateItemOnObject` z własnych resrefów.
- **Hak assety** — okno nie używa własnych grafik (brak `hak` w module).
  Ikony tła i nagrobka wymagają dodania pliku graficznego do HAK (`gr_grave_bg`).
- **Strefowy spawn undeadów** — `GrobAddZoneDesecration` zapisuje punkty w bazie,
  ale decyzja o spawnie pozostaje po stronie DM (hook OnHeartbeat lub DM skrypt).
- **Synchronizacja z DM** — DM nie ma dedykowanego panelu; może modyfikować tabelę
  `gr_graves` bezpośrednio lub przez własne narzędzia.

# Shadow Walk (Umbra) — Integracja z modułem NWN

## Co to robi

System "Krok przez Cień" pozwala graczom teleportować się na dystans do 10 m przez cień, kosztem **ładunków** (max 5, regeneracja 1/min) i **Skażenia Mrokiem** (0–100). Skażenie biernie maleje z czasem, ale na progach 25 / 55 / 80 pkt aktywuje się eskalujące efekty: rozmycie sylwetki, kamuflarz, bonus do ukrywania się, aż po spowolnienie i ryzyko materializacji wrogiego cienia. Oczyszczenie przy sanktuarium kosztuje 20 HP + 150 sz.

---

## Pliki

| Plik                      | Rola                                                        |
|---------------------------|-------------------------------------------------------------|
| `sql_shw.nss`             | Schemat SQLite + zapytania                                  |
| `lib_shw_def.nss`         | Stałe, identyfikatory bindów/przycisków, deklaracje forward |
| `lib_shw.nss`             | NUI, logika kroków, efekty skażenia, oczyszczenie, tick     |
| `lib_shw_ev.nss`          | Handler eventów NUI (`main()`)                              |
| `sys_on_load.nss`         | Inicjalizacja tabel; podpiąć pod **OnModuleLoad**           |
| `sys_on_enter.nss`        | Restore stanu PC; podpiąć pod **OnClientEnter**             |
| `sys_on_hbeat.nss`        | Tick decay/recharge; podpiąć pod **OnModuleHeartbeat**      |
| `sys_on_target.nss`       | Obsługa wyboru celu teleportu; podpiąć pod **OnPlayerTarget** |
| `test_shw.nss`            | OnUsed na dowolny placeable — otwiera panel + opis systemu  |
| `lib_nui.nss`             | Wspólna biblioteka NUI (kopiuj lub użyj wersji z innego modułu) |
| `lib_nui_utility.nss`     | Wspólne helpery NUI                                         |

---

## Zależności NWNX

**Brak wymaganych zależności NWNX.** Moduł działa na czystym NWN:EE z wbudowanym SQL (`SqlPrepareQueryCampaign`), NUI oraz `TagEffect`/`GetEffectTag` (dostępne od NWN:EE 8193.14+).

---

## Jak włączyć w istniejącym module

### 1. Skopiuj skrypty

Przenieś zawartość `Shadow Walk/Scripts/` do folderu skryptów swojego modułu HAK lub bezpośrednio do modułu (`.mod`). Jeśli `lib_nui.nss` / `lib_nui_utility.nss` już istnieją, **nie** nadpisuj — użyj istniejących.

### 2. Podepnij hooki modułu

W **Module Properties → Events**:

| Zdarzenie           | Skrypt do wywołania  | Akcja                        |
|---------------------|----------------------|------------------------------|
| OnModuleLoad        | `sys_on_load`        | Wywołaj `ShwCreateTables()`  |
| OnClientEnter       | `sys_on_enter`       | Wywołaj cały plik            |
| OnModuleHeartbeat   | `sys_on_hbeat`       | Wywołaj cały plik            |
| OnPlayerTarget      | `sys_on_target`      | Wywołaj cały plik            |

Jeśli zdarzenia są już zajęte przez inne moduły, dołącz wywołanie funkcji na końcu istniejącego skryptu:

```nss
// W Twoim istniejącym sys_on_enter.nss:
#include "lib_shw"
// ... istniejący kod ...
ShwInitPC(GetEnteringObject());
// etc.
```

### 3. Opcjonalnie: placeable sanktuarium

Aby oczyszczanie działało, umieść w module dowolny placeable z tagiem **`shw_shrine`** (np. ołtarz, fontanna światła, posąg). Gracze muszą stać w odległości ≤ 5 m od sanktuarium, by przycisk "Oczyść się" był aktywny.

### 4. Opcjonalnie: stwór shw_shadow

Przy skażeniu ≥ 80 pkt istnieje szansa na materializację wroga z resrefem **`shw_shadow`**. Utwórz w toolsecie stworzenie (np. Shadow, Shade lub Wraith) z dokładnie tym resrefem. Bez niego `CreateObject` zwróci invalid i efekt po prostu nie zadziała — brak błędu krytycznego.

### 5. Test

Podepnij `test_shw.nss` jako OnUsed na dowolny placeable i uruchom moduł. Panel powinien się otworzyć, a klik "Krok przez Cień" wejdzie w tryb wyboru celu.

---

## Co celowo pominięto

- **Tryb serwera wieloosobowego bez NWNX:** recharge charges opiera się na module heartbeat, nie na precyzyjnych timerach; przy wielu graczach opóźnienia ≤ 60 s są akceptowalne.
- **Konfigurowalne wartości per-serwer:** stałe w `lib_shw_def.nss` można zmienić bezpośrednio; brak GUI konfiguracji dla DM.
- **Efekty dźwiękowe:** NWN:EE pozwala na `PlaySound`, ale wybór konkretnych plików dźwiękowych leży po stronie DM/twórcy modułu.
- **Interakcja z innymi modułami skażenia (Corruption, Curses):** brak wspólnej magistrali skażenia — każdy moduł działa niezależnie, by uniknąć twardych zależności.

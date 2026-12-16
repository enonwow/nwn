# Blighted Grounds – Integration Guide

## Co to robi

Obszary mogą być splamione przez mroczne zdarzenia (rytuały ofiary, masowe morderstwa, przywołania demonów). Skaza kumuluje się na skali 0–100 i dzieli na 5 stopni (Tier), z narastającymi efektami mechanicznymi dla wszystkich PC przebywających w obszarze. Gracze z boską mocą mogą odprawić rytuał oczyszczenia.

## Hooki – co i gdzie podpiąć

| Hook modułu | Skrypt |
|---|---|
| `OnModuleLoad` | Dodaj wywołanie `BG_CreateTables()` lub zainclude `sys_on_load.nss` |
| `OnClientEnter` | Dodaj wywołanie `sys_on_enter.nss` (lub wywołaj z istniejącego) |
| `OnAreaExit` *(każdego obszaru)* | Dodaj wywołanie `sys_on_leave.nss` |

> **Uwaga:** `sys_on_enter` i `sys_on_leave` to wzorcowe pliki — należy je zintegrować z istniejącymi skryptami zdarzeniowymi modułu, o ile już istnieją.

## Jak zaznaczyć obszar jako splamiony

Z dowolnego skryptu (efekt zaklęcia, śmierć NPC, trigger, rozmowa):

```nscript
#include "lib_bg"

// w wydarzeniu (np. OnDeath moba-bossa):
BG_DesecrateSite(GetArea(OBJECT_SELF), 25, "Pakt demonów przerwany gwałtem.");
```

Parametry: `oArea` (obiekt obszaru), `nAmount` (1–100, ile dodać), `sDesc` (tekst zdarzenia widoczny w Atlasie).

## Efekty na graczy według tiers

| Tier | Skaza | Efekty na PC (non-undead) |
|---|---|---|
| 0 | 0–19% | Brak |
| I | 20–39% | −1 Nasłuchiwanie, −1 Spostrzeganie |
| II | 40–59% | −2 Wola |
| III | 60–79% | −2 Wola, −2 wszystkie obrony |
| IV | 80–99% | −4 wszystkie obrony, −2 Kondycja; 5% szansa oślepienia/tick |
| V | 100% | −6 obrony, −3 Kondycja, −2 Mądrość; 2% klątwa/tick |

Nieumarłe creatury i PC (RACIAL_TYPE_UNDEAD) otrzymują **bonusy** zamiast kar: +nTier AB i +nTier do wszystkich obron.

## Rytuał oczyszczenia

- Aktywacja z UI (Atlas → „Odpraw rytuał oczyszczenia")
- Czas: 60 sekund (6 ticków × 10s)
- Każdy tick: `min(nParticipants × 12, 30)` punktów skazy zdjętych + finalna premia: `desecration / 2` (min 10)
- Przerwanie rytuału (opuszczenie obszaru, naciśnięcie „Przerwij") anuluje efekt
- Obszar w Tier 0 nie może być oczyszczany

## Zależności

- **Bez NWNX** — tylko natywne NWScript + NUI
- **SQLite campaign DB**: `blighted_grounds`; nie koliduje z innymi kampaniami
- **NUI**: wymaga EE build 8186+

## Pliki

```
Blighted Grounds/
└── Scripts/
    ├── lib_bg_def.nss   – stałe, identyfikatory bindów
    ├── sql_bg.nss       – schemat SQL, zapytania
    ├── lib_bg.nss       – rdzeń: logika tiers, heartbeat, rytuał, UI Atlas
    ├── lib_bg_ev.nss    – handler NUI eventów
    ├── sys_on_load.nss  – inicjalizacja tabel
    ├── sys_on_enter.nss – efekty przy wejściu do obszaru
    ├── sys_on_leave.nss – czyszczenie przy wyjściu
    └── test_bg.nss      – placeable testowy (OnUsed)
```

## Demo – placeable testowy

1. Utwórz placeable z `OnUsed = test_bg`.
2. Ustaw `LocalString "BG_TEST_MODE" = "DESECRATE"` → kliknięcie doda 15% skazy.
3. Ustaw `LocalString "BG_TEST_MODE" = "PURIFY"` → kliknięcie odejmie 20% ręcznie.
4. Bez zmiennej (domyślnie) → otwiera Atlas UI.

## Co celowo pominięto

- Wizualne VFX na obszarze (krwawe mgły, zmiana oświetlenia) — wymagałoby NWNX_ELC lub własnych shaderów, poza zasięgiem NWScript
- Trwałe efekty na bossach (Undead bonusowe zachowanie AI) — wymaga NWNX_Creature
- Automatyczne desekrowanie przy śmierci każdego NPC — zbyt szerokie; DM/skrypt twórcy modułu sam decyduje, kiedy wywołać `BG_DesecrateSite`
- System reputacji budowniczego kościołów (purifiers) — przyszła rozbudowa

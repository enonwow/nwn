# Chain of Whispers — integracja

## Co to robi

System schwytanych duchów. Gracz używa magicznego przedmiotu (Łańcuch Ducha)
na martwych istotach lub naznaczonych miejscach, pochwyca duchy i przechowuje
je w „Gabinecie Duchów" (NUI). Z każdego ducha można:

- **Przesłuchać** (kosztuje 5 HP, zużywa 1 ładunek) — duch ujawnia lore
- **Sprzężyć z przedmiotem** (zużywa 1 ładunek) — PC zyskuje tymczasowy buff
  bazujący na typie ducha (STR/INT/DEX/WIS/CON lub odporność na strach)
- **Uwolnić** — duch odchodzi, gracz zyskuje 50 PD

Trzymanie ≥ 4 duchów jednocześnie nakłada kary MĄD i CHA (efekt „Nawiedzonego").
Gabinet ma pojemność 7.

## Podpięcie hooków w istniejącym module

| Zdarzenie modułu | Skrypt |
|---|---|
| `OnModuleLoad` | dodaj `WspCreateTables()` z `sql_wsp` lub dołącz `sys_on_load` |
| `OnClientEnter` | dodaj wywołanie `sys_on_enter` lub wklej zawartość |
| `OnPlayerTarget` | dodaj wywołanie `sys_on_target` lub wklej zawartość |
| `OnActivateItem` | dodaj `wsp_item_act` lub sprawdzaj tag `WSP_CHAIN` |

## Wymagany przedmiot

Stwórz magiczny aktywowany item:
- **Tag:** `WSP_CHAIN`
- **Skrypt OnActivate:** `wsp_item_act`

## Naznaczone miejsca (opcjonalnie)

Placeable pełniący rolę „zakotwiczenia ducha":
- **Tag:** `WSP_SPIRIT_ANCHOR`
- **LocalInt `WSP_SPIRIT_TYPE`:** 0–5 (typ ducha wg stałych z `lib_wsp_def`)
- **LocalString `WSP_SPIRIT_NAME`:** nazwa ducha
- **LocalInt `WSP_ANCHOR_ONE_USE`:** 1 = jednorazowy, 0 = odnawialny

## Zależności

- Vanilla NWN:EE, brak NWNX
- Campaign DB `wsp` (tworzona automatycznie przez `WspCreateTables()`)
- `lib_nui`, `lib_nui_utility` (z repozytorium)

## NUI event script

Upewnij się, że moduł przekierowuje zdarzenia NUI do `lib_wsp_ev`
(standardowe `NUI_WINDOW_SCRIPT` lub `nwnx_nui` callback).

## Co celowo pominięto

- Niestandardowe ikony/dźwięki (brak dedykowanego HAK)
- Handel duchami między graczami
- Persistent time-stamps na efektach buff (buff wygasa w sesjach; celowe)

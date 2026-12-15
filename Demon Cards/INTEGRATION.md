# Zakrwawione Karty (Demon Cards) — Integration Guide

## Wymagania

- NWN:EE (Enhanced Edition) z włączonym NUI (dostępne od wersji 8193.14).
- Brak wymagań NWNX — moduł używa wyłącznie SQLite (`SqlPrepareQueryCampaign` / `SqlPrepareQueryObject`) wbudowanego w NWN:EE.

## Pliki do dodania

Skopiuj cały katalog `Demon Cards/scripts/` do folderu ze skryptami swojego modułu (lub do katalogu HAK jeśli używasz osobnych HAK-ów na skrypty).

Jeśli Twój moduł ma już plik `lib_nui.nss` i `lib_nui_utility.nss`, **nie nadpisuj** — sprawdź czy sygnatury funkcji `GetNuiScaleDimension` i `CreateEmptyRow` się zgadzają.

## Hooki modułu

Podepnij skrypty do odpowiednich zdarzeń modułu:

| Zdarzenie          | Skrypt                    |
|--------------------|---------------------------|
| OnModuleLoad       | `sys_on_load` (lub dodaj wywołanie `CrdCreateTables()` do istniejącego) |
| OnClientEnter      | `sys_on_enter` (lub dodaj `CrdGrantStarterDeck(GetEnteringObject())`) |

## Testowanie

1. Umieść `Placeable` (dowolny obiekt interaktywny) na obszarze testowym.
2. Ustaw zdarzenie **OnUsed** na skrypt `test_crd`.
3. Opcjonalne zmienne lokalne (Int/String) na placeablu:
   - `CRD_DIFF` (int) — 0 = łatwy, 1 = średni, 2 = trudny NPC
   - `CRD_OPP`  (string) — nazwa wyświetlana przeciwnika
4. Uruchom moduł i kliknij placeable — gracz otrzyma starter deck i okno gry.

## Baza danych (SQLite)

Dane przechowywane są w kampanijnej bazie `demon_cards` (trzy tabele):
- `crd_collection` — kolekcja kart gracza (per CDKEY)
- `crd_deck`       — zapisana talia gracza
- `crd_stats`      — statystyki (wygrane / przegrane)

Tabele tworzone są idempotentnie przy starcie modułu (`CREATE TABLE IF NOT EXISTS`).

## Mechanika w skrócie

- Gracz i NPC mają talie 10 kart, 20 PŻ, 3 sloty pola.
- Runda: gracz gra kartę z ręki na pole → Zakończ turę → NPC dobiera i gra → walka jednoczesna → gracz dobiera.
- Efekty kart: Prowokacja (Taunt), Trucizna (Poison), Tarcza (Shield), Leczenie (Heal), Podwójny Cios (Double Strike).
- Wygrana: przeciwnik spada do 0 PŻ → gracz dostaje nagrodę (losowa karta z wyższej puli).

## Co celowo pominięto

- Animacje / dźwięki — NWN:EE nie oferuje ani jednego, ani drugiego przez NUI.
- PvP (gracz vs gracz) — wymaga NWNX i synchronizacji stanu między klientami.
- Aukcja / handel kartami — osobny system (zob. `Auction House` jeśli istnieje).
- Edytor kart przez DM — dane kart są zakodowane w `lib_crd_def.nss`; rozszerzenie przez SQL jest możliwe, ale poza zakresem.

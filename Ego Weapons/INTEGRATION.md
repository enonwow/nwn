# Ego Weapons — Integracja z modułem NWN

## Wymagane hooki

### OnModuleLoad → `sys_on_load.nss`
Tworzy tabelę `egw_weapons` w bazie kampanii "egw".

### OnClientEnter → `sys_on_enter.nss`
Przywraca efekty regeneracji dla postaci z aktywnym paktem na poziomie 4 (Władający).
Sprawdza żądanie i wyświetla powitanie od ostrza.

### OnCreatureDeath — **wymagane ręczne podpięcie**
W istniejącym skrypcie `OnCreatureDeath` modułu dodaj:

```nwscript
#include "lib_egw"
// ...wewnątrz main():
object oKiller = GetLastKiller();
if(GetIsPC(oKiller))
    EgwOnPCKill(oKiller, OBJECT_SELF);
```

Funkcja sprawdza, czy zabójca ma aktywny pakt i czy przebudzone ostrze jest wyposażone w dłoni.

## Opcjonalne hooki

### OnPlayerEquipItem / OnPlayerUnEquipItem
Nie są wymagane — bonusy zapisane są jako właściwości przedmiotu (trwałe).
Efekt regeneracji (poziom 4) jest przywracany przez `sys_on_enter.nss`.

## Zależności

- **NWN:EE** (required): `NuiCreate`, `NuiProgress`, `AddItemProperty`, `SqlPrepareQueryCampaign`
- **NWNX**: nie wymagany
- **Shared scripts**: `lib_nui.nss`, `lib_nui_utility.nss` (dołączone do folderu)

## Jak uruchomić test

1. Umieść placeable (np. kamień, ołtarz) w obszarze testowym.
2. Ustaw skrypt `test_egw.nss` jako `OnUsed` tego placeable.
3. Gracz wyposaża broń białą w prawą rękę.
4. Pierwsze kliknięcie na placeable: otwiera okno Mrocznej Woli.
5. W oknie kliknij **Przebudź Ostrze** (kosztuje 25% HP).
6. Kolejne kliknięcie na placeable: symuluje zabójstwo humanoida (zwiększa postęp żądania i Ego).
7. Obserwuj zmiany mocy przy progach Ego: 30 / 60 / 90.
8. Przy Ego = 100 i poziomie 4 (Władający): efekt otępienia na 6 sekund, Ego resetuje się do 60.

## Uwagi dotyczące właściwości przedmiotu

Przebudzenie dodaje do broni:
- Poziom 1: **Enhancement Bonus +1**
- Poziom 2: **Enhancement Bonus +1 + 1d4 obrażenia negatywnej energii**
- Poziom 3: **Enhancement Bonus +2 + 1d6 obrażenia negatywnej energii**
- Poziom 4: **Enhancement Bonus +2 + 2d6 obrażenia negatywnej energii + regeneracja 1 HP/6s (efekt na PC)**

Właściwości są dodawane permanentnie do przedmiotu. Jeśli broń miała wcześniej Enhancement Bonus,
rytuał nadpisuje go (usuwa pasujący i dodaje nowy). Zerwanie paktu usuwa właściwości EGW.

## Co celowo pominięto

- Specjalna animacja rytuału (brak w NWScript bez NWNX).
- System "głosu" przez konwersację — zamiast tego wiadomości do gracza.
- Trwałe zapisywanie efektu regeneracji dla władającego poziomu przy przeładowaniu serwera
  (wymaga dodatkowego wywołania w `sys_on_enter.nss`, już dołączonego).
- Interfejs DM do zarządzania paktami (można dodać jako rozszerzenie).

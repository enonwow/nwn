# Patron Mark — Integracja z modułem NWN

## Co to robi

System Piętna Patrona pozwala graczom związać swoją postać z jedną z 7 mrocznych Sił.
Wiązanie odbywa się przez krwawy rytuał (koszt w złocie, miksturach i HP).
Trzy poziomy poświęcenia (Zaprzysiężony / Naznaczony / Oddany) przyznają rosnące efekty
supernaturalne (ukrywanie, bonusy do ataków, odporności itp.) i nakładają zakaz — złamanie
zakazu cofa postać do Tier 1.

## Zależności

| Zależność | Wymagana? | Uwagi |
|-----------|-----------|-------|
| NWN:EE `nw_inc_nui` | TAK | dołączony w lib_nui.nss |
| `lib_nui.nss` | TAK | współdzielony z innymi modułami (skopiuj z Mailbox/Scripts) |
| `lib_nui_utility.nss` | TAK | jak wyżej |
| NWNX | NIE | opcjonalnie do automatycznego egzekwowania zakazów przez OnSpellCast/OnCombatRoundEnd |
| Kampania SQLite `ptm` | TAK | tworzona automatycznie przez sys_on_load |

## Pliki do skopiowania

Skopiuj wszystkie `*.nss` z `Patron Mark/scripts/` do katalogu skryptów modułu.
Upewnij się, że `lib_nui.nss` i `lib_nui_utility.nss` już istnieją (są częścią Mailbox
lub innego modułu z tej kolekcji).

## Podpięcie hooków

| Hook modułu | Skrypt | Akcja |
|-------------|--------|-------|
| OnModuleLoad | `sys_on_load` | Tworzy tabelę `ptm_pledges` |
| OnClientEnter | `sys_on_enter` | Przywraca efekty po restarcie serwera |
| (opcjonalnie) OnPlayerDeath | własny | Wywołaj `PtmStripEffects(oPC)` przy śmierci, `PtmRestoreEffects` po resurrect |

Jeżeli moduł posiada już hookera, dodaj wywołania wewnątrz istniejącego skryptu przez
`ExecuteScript("sys_on_enter", GetEnteringObject())` lub bezpośrednie `#include`.

## Aktywacja UI przez graczy

Umieść placeable (np. kamienny ołtarz) z OnUsed ustawionym na `test_ptm`.
Możesz też wywołać `PtmOpenWindow(oPC)` z dowolnego miejsca (NPC dialog, item OnActivate, itp.).

## Egzekwowanie zakazów (opcjonalne, wymaga NWNX)

Obecna implementacja sprawdza tylko:
- Zakaz 5 (Płomień Krwi) — timer w SQL, sprawdzany przy otwarciu UI.
- Pozostałe zakazy są honor-system lub wymagają NWNX::Events.

Aby automatycznie cofać tier przy złamaniu zakazu użyj:
```nss
// W skrypcie NWNX_Events_OnSpellCast (lub własnym heartbeat):
#include "lib_ptm"
// ...
json jPledge = PtmGetPledge(oPC);
int nPatron = JsonGetInt(JsonObjectGet(jPledge, "patron_id"));
// Sprawdź zakaz i jeśli złamany:
PtmStripEffects(oPC);
PtmRecordBreach(oPC);
PtmApplyTierEffects(oPC, nPatron, 1); // cofnij do T1
SendMessageToPC(oPC, "[Piętno] Zakaz złamany. Patron cofnął swoje błogosławieństwo.");
```

## Co celowo pominięto

- Wizualne efekty na modelu postaci (wymagałyby HAK z niestandardowymi ikonami piętna).
- Automatyczne egzekwowanie wszystkich 7 zakazów (wymaga NWNX lub silnej hakery engine).
- System donoszeń gracz→DM o złamaniu zakazu (rozszerzenie na przyszłość).
- Tymczasowe "użycie mocy" dla Płomienia Krwi — dodaj przycisk w lib_ptm.nss i ApplyEffectToObject vampiryczny touch.

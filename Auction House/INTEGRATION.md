# Dom Aukcyjny — Auction House

Gracz-do-gracza aukcja z asynchronicznym systemem licytacji, przechowywaniem przedmiotów
w bazie SQLite i lazy-expiry (wygaśnięcia rozliczane przy otwarciu okna lub logowaniu).

## Wymagania

- **NWScript NUI** (wbudowane w NWN:EE 8193+)
- **lib_nui.nss** + **lib_nui_utility.nss** (z modułu Mailbox lub Appearance — umieść
  w tym samym haku/module)
- Brak NWNX — wszystko opiera się na wbudowanym SQL (`SqlPrepareQueryCampaign`)

## Pliki

| Plik | Opis |
|---|---|
| `lib_auc_def.nss` | Stałe, ID bindów i przycisków, forward deklaracje |
| `sql_auc.nss` | Schema SQLite (campaign DB `"auc"`), wszystkie zapytania |
| `lib_auc.nss` | Budowanie layoutu NUI, funkcje feed, AucOpenWindow |
| `lib_auc_ev.nss` | Handler eventów NUI (`NuiGetEventType`) + logika licytacji |
| `sys_on_load.nss` | Wywołaj w OnModuleLoad → `AucCreateTables()` |
| `sys_on_enter.nss` | Wywołaj w OnClientEnter → `AucDeliverOutbox(oPC)` |
| `sys_on_target.nss` | Wywołaj w OnPlayerTarget → `AucOnPlayerTarget(oPC)` |
| `test_auc.nss` | OnUsed na placeable → otwiera okno aukcji |

## Podpięcie hooków

```
OnModuleLoad  → sys_on_load.nss   (lub dodaj AucCreateTables() do istniejącego)
OnClientEnter → sys_on_enter.nss  (lub dodaj AucDeliverOutbox(GetEnteringObject()))
OnPlayerTarget→ sys_on_target.nss (lub dodaj blok if(NuiFindWindow…) do istniejącego)
```

Skrypt eventów NUI (`lib_auc_ev`) jest podawany jako nazwa skryptu przy `NuiCreate` —
silnik wywołuje go automatycznie dla zdarzeń okna.

## Obiekty w module

Umieść placeable (np. skrzynka, posąg) z `OnUsed = test_auc`.
Sugerowana nazwa: `Dom Aukcyjny` lub `Skrzynia Licytacyjna`.

## Mechanika

- Gracz klika "Wystaw przedmiot" → wybiera przedmiot z ekwipunku (targeting mode).
- Przedmiot znika z ekwipunku i trafia do bazy danych (zserializowany przez `ObjectToJson`).
- Gracz ustawia cenę wywoławczą (min. 1 sz.), opcjonalną cenę natychmiastowego wykupu
  oraz czas trwania (1 / 3 / 7 dni).
- Inni gracze przeglądają aukcje, licytują lub kupują natychmiast.
- Przebita oferta wraca do poprzedniego licytanta (online → natychmiast; offline → outbox).
- Po wygaśnięciu aukcji (sprawdzane lazy — przy otwarciu okna lub logowaniu):
  - Jeśli była oferta: sprzedawca dostaje złoto (minus 5% opłaty), zwycięzca — przedmiot.
  - Jeśli brak ofert: sprzedawca dostaje przedmiot z powrotem.
- Sprzedawca może cofnąć aukcję tylko jeśli nie ma żadnych ofert.
- Maks. 5 aktywnych aukcji na gracza.

## Celowo pominięto

- **Sortowanie / filtrowanie listy** — lista sortowana jest po dacie wystawienia; pełne
  filtrowanie wymagałoby dodatkowego widgetu wyszukiwania, które można dołożyć później.
- **Historia aukcji** — zakończone aukcje (status ≠ 0) nie są usuwane, możliwe rozszerzenie.
- **Powiadomienie DM** — nie ma logowania do konsoli DM; można dołożyć `SendMessageToAllDMs`.
- **Kategorie przedmiotów** — wszystkie przedmioty w jednej liście; kategorie wymagałyby
  kolumny `item_type` i zakładek.
- **Aukcja z rezerwą** — cena minimalna do osiągnięcia, zanim aukcja się rozstrzygnie;
  celowo pominięta dla prostoty UX.

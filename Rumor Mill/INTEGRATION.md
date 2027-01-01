# Szept Karczmy (Rumor Mill)

Informator w karczmie sprzedaje plotki o miejscach, które gracze już odwiedzili. Plotka jest prawdziwa z prawdopodobieństwem zależnym od rangi źródła. Sprawdzić ją można tylko na miejscu, bo gracz musi wejść do wskazanego obszaru. Wynik zgłasza się informatorowi, co buduje renomę i daje rabaty.

## Zależności

- Sam NWScript + NUI (`nw_inc_nui`). Brak NWNX.
- SQLite: baza kampanii `rumor_mill` (plotki, obszary) oraz baza obiektu postaci (teczka tropów, renoma).
- Brak własnych assetów w haku, UI używa tylko stylów i kolorów.
- `lib_nui.nss` i `lib_nui_utility.nss` są kopiami z `Mailbox/Scripts`. Możesz je zastąpić tymi z modułu.

## Hooki

| Skrypt | Gdzie podpiąć |
|---|---|
| `sys_on_load` | OnModuleLoad (tworzy tabele i uruchamia pętlę generowania plotek co 20 min) |
| `sys_on_enter` | OnClientEnter modułu oraz OnEnter obszarów (rejestruje obszar, rozstrzyga kupione plotki) |
| `sys_on_death` | OnPlayerDeath (śmierć gracza staje się prawdziwą plotką rangi 3) |
| `test_rum` | OnUsed placeable'a informatora (otwiera okno) |

Obszar można wykluczyć z puli plotek przez `SetLocalInt(oArea, "RUM_NO_AREA", 1)`.

## Test

1. Wgraj skrypty do modułu i podepnij hooki z tabeli.
2. Przejdź przez 2–3 obszary. Każdy zostaje zapamiętany jako możliwy cel plotek.
3. Poczekaj na pierwszy tick (`RUM_TICK_SECONDS`, domyślnie 20 min) albo wywołaj `RumGenerateOne()` z konsoli.
4. Użyj placeable'a z `test_rum`, kup plotkę, wejdź do wskazanego obszaru, wróć i zamelduj wynik.

## Uwagi

- Reset bazy kampanii zeruje numerację plotek. Wpisy w teczkach postaci o tych samych numerach mogłyby wtedy kolidować, więc reset warto łączyć z czyszczeniem teczek.
- Balans (ceny, nagrody, TTL) jest w stałych `lib_rum_def.nss`.

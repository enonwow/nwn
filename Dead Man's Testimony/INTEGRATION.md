# Dead Man's Testimony — Integracja

Moduł rejestruje smierc kazdego stworzenia (nie PC) w globalnej bazie SQLite.
Gracze posiadajacy odpowiedni przedmiot lub dostep do placea moga przegladac
Kronike Smierci przez NUI, czytac atmosferyczne „zeznania" i przepisywac je
do okna czatu.

## Hooki do podpiecia

| Zdarzenie          | Skrypt            | Opis                                              |
|--------------------|-------------------|---------------------------------------------------|
| `OnModuleLoad`     | `sys_on_load`     | Tworzy tabele SQLite (idempotentne, bezpieczne).  |
| `OnCreatureDeath`  | `sys_on_death`    | Zapisuje smierc stworzenia (pomija PC i DM-poss.) |
| Placeable `OnUsed` | `test_dmt`        | Otwiera okno Kroniki dla testow lub jako punkt.   |

### Podpiecie sys_on_death

Opcja A — jako domyslny skrypt OnDeath wszystkich stworzen w module toolsecie.

Opcja B — wywolanie z wlasnego handlera OnDeath:

```nwscript
ExecuteScript("sys_on_death", OBJECT_SELF);
```

Opcja B jest preferowana jesli masz juz globalny OnDeath handler, zeby nie
nadpisywac istniejacych skryptow.

## Wymagania NWNX

Brak. Modul korzysta wylacznie z:
- NWScript (natywny)
- NUI (od NWN:EE 8193.14)
- SQLite (`SqlPrepareQueryCampaign` — kampania o nazwie `dmt`)

## Uruchomienie testu

1. W toolsecie umies placeable na mapie testowej; ustaw mu `OnUsed = test_dmt`.
2. Uruchom modul, zaloguj sie jako PC.
3. Uzyj placea — otworzy sie okno Kroniki (puste na poczatku).
4. Wez stworzenie, podepnij mu `OnDeath = sys_on_death` i zabij je.
5. Odswiez liste — wpis powinien sie pojawic.
6. Kliknij wiersz — pokazuje sie „zeznanie" (atmosferyczny tekst).
7. Kliknij „Przepisz zeznanie" — tekst trafia do okna czatu.

## Paginacja

Lista wyswietla 50 wpisow na strone, najnowsze pierwsze.
Przyciski `< Poprz.` i `Nast. >` przemieszczaja strony.
Baza przechowuje maksymalnie 500 wpisow; starsze sa usuwane automatycznie
gdy przekroczony zostanie prog 600 (bufor 100 przed czyszczeniem).

## Co celowo pominieto

- Rejestracja smierci PC (opcja prywatnosci; latwa do dodania przez usuniecie
  warunku `GetIsPC(oVictim)` w sys_on_death).
- Detekcja smierci od pulapki vs. zaklecia (wymaga NWNX_Object lub wlasnego
  trackingu; obecne typy: PvP, Bestia/NPC, Nieznany).
- Powiadomienie online dla PC-killera (mozliwa rozbudowa).
- Eksport zeznania jako item w ekwipunku (mozliwa rozbudowa — JsonToObject).
- Filtrowanie listy po typie smierci (mozliwa rozbudowa filtrow NUI).

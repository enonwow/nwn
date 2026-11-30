# Campfire Cooking — Integration Guide

## Co to robi

System gotowania przy ognisku pozwala graczom kłaść składniki
(do 6) z ekwipunku na wirtualny stos, dopasowywać recepturę
i gotować potrawę, która nakłada czasowy efekt mechaniczny.
Odkryte receptury są zapisywane w SQLite i wyświetlane
w dzienniku receptur.

## Zależności

- **NWN:EE 8193+** (NUI, `SqlPrepareQueryCampaign`, `JsonToObject`/`ObjectToJson`)
- Brak NWNX — moduł działa na czystym silniku.

## Instalacja w module NWN

### 1. Skrypty

Skopiuj wszystkie pliki z `Cooking/Scripts/` do HAK lub
katalogu `override/` modułu.

Jeśli projekt korzysta z własnych `sys_on_load.nss`,
`sys_on_target.nss`, wywołaj funkcje modułu z istniejących:

```nss
// w swoim sys_on_load.nss:
#include "lib_cook_def"
// ...
void main() {
    CookCreateTables();
    // ... reszta inicjalizacji
}

// w swoim sys_on_target.nss:
#include "lib_cook"
void main() {
    object oPC = GetLastPlayerToSelectTarget();
    if(GetIsPC(oPC) && NuiFindWindow(oPC, COOK_WINDOW) != 0
       && GetLocalInt(oPC, COOK_LVAR_TARGETING) >= 0)
        CookOnPlayerTarget(oPC);
    // ... obsługa innych modułów
}
```

### 2. Zdarzenia modułu

| Zdarzenie modułu  | Skrypt do podpięcia |
|-------------------|---------------------|
| OnModuleLoad      | `sys_on_load.nss`   |
| OnPlayerTarget    | `sys_on_target.nss` |

### 3. Ognisko / placeable

1. Utwórz lub wybierz placeable ogniska/kotła w Toolsecie.
2. W zakładce **Scripts → OnUsed** wpisz: `test_cook`.
3. Ustaw tag placeabla wedle uznania.

### 4. Składniki — tagi przedmiotów

Każdy składnik to zwykły Item z odpowiednim tagiem.
Utwórz je w HAK lub bezpośrednio w module:

| Tag               | Opis               |
|-------------------|--------------------|
| `cook_rawmeat`    | Surowe mięso       |
| `cook_bone`       | Kości              |
| `cook_root`       | Korzeń jadalny     |
| `cook_salt`       | Sól                |
| `cook_grain`      | Zboże / mąka       |
| `cook_herb`       | Zioło              |
| `cook_mushroom`   | Grzyb              |
| `cook_spice`      | Ciemna przyprawa   |
| `cook_blood`      | Fiolka krwi        |

Ikony dobierz z `baseitems.2da` — silnik wyciągnie je automatycznie.

### 5. Kampania SQL

Dane (odkryte receptury, statystyki) są zapisywane w kampanii
o nazwie `"cooking"`. Plik `cooking.ndb` zostanie stworzony
w folderze kampanii NWN.

## Receptury (8 built-in)

| Nazwa              | Składniki                         | Efekt                        |
|--------------------|-----------------------------------|------------------------------|
| Pieczone Mięso     | Surowe mięso + Sól                | +2 Siły, 90 min              |
| Zupa z Kości       | Kości + Korzeń                    | +15 HP temp., 2h             |
| Gulasz Wojenny     | Surowe mięso + Korzeń + Sól       | +2 Wytrwałości, 90 min       |
| Wywar z Ziół       | Zioło + Zioło (2 szt.)            | +2 Mądrości, 1h              |
| Czarny Chleb       | Zboże + Sól                       | +2 Refleksu, 2h              |
| Mroczna Kiełbasa   | Surowe mięso + Krew + Przyprawa   | +2 do ataku, 1h              |
| Zupa Grzybowa      | Grzyb + Zioło + Korzeń            | +2 Inteligencji, 1h          |
| Proch z Kości      | Kości + Grzyb                     | +2 Woli, 90 min              |

Aby dodać własne receptury, rozszerz funkcję `CookGetAllRecipes()`
w `lib_cook_def.nss`.

## Co celowo pominięto

- **Czas gotowania** — brak animacji/odliczania; efekt nakłada się natychmiast. Łatwe do dodania przez `DelayCommand`.
- **Gotowanie grupowe** — efekt nakłada się tylko na kucharza. Można rozszerzyć iteracją po `GetNearestCreature`.
- **Własne ikony tła** — okno nie ma grafiki tła (jak Mailbox); dodaj `NuiDrawListImage` w `CookCreateWindow`, jeśli masz odpowiedni HAK.
- **Degradacja składników** — składniki znikają w całości; nie ma podziału na porcje ze stosu.

// ================================================================
// lib_psych.nss  —  Psychometria: rdzeń mechaniki, NUI, generowanie wizji
// ================================================================

#include "lib_psych_def"

// ================================================================
// Generowanie tekstu wizji
// ================================================================

// Tabele tekstów dla różnych typów przedmiotów i jakości wizji.
// Jakość 0 (Poor) — mgłowe fragmenty, 1 (Good) — pełna scena,
// 2 (Superior) — scena + ukryty sekret.

string PsychVisionWeapon(int nQuality, int nVariant, json jImprints)
{
    string sBase = "";

    if(nQuality == PSYCH_QUALITY_POOR)
    {
        int n = nVariant % 4;
        if(n == 0) sBase = "...zimno... metal... drżące dłonie...";
        if(n == 1) sBase = "...krzyk, daleki... czerń... zapach krwi...";
        if(n == 2) sBase = "...ból w ramieniu... mgła... cisza...";
        if(n == 3) sBase = "...błysk stali... strach... nie, nie mój...";
    }
    else if(nQuality == PSYCH_QUALITY_GOOD)
    {
        int n = nVariant % 4;
        if(n == 0) sBase = "Widzisz noce przy ognisku. Mężczyzna w połatanym płaszczu ostrzy tę broń przez długie godziny. W jego oczach jest determinacja i coś jeszcze — smutek, może wina. Ostrze nigdy nie rdzewieje tam, gdzie je trzyma.";
        if(n == 1) sBase = "Pole bitwy o świcie. Błoto, krzyki, łamany oddech. Ta broń uderza raz, dwa, trzy — każde uderzenie cięższe od poprzedniego. Właściciel przeżywa, ale coś w nim umiera razem z wrogami.";
        if(n == 2) sBase = "Kuźnia, kobieta o spalonych dłoniach formuje metal. Mruczy pod nosem — nie modlitwę, lecz przekleństwo. Broń ma pamiętać tego, kto ją stworzył, kiedy będzie zadawać ciosy.";
        if(n == 3) sBase = "Korytarz zamku, pochodnie. Dwóch mężczyzn, jeden z tą bronią w dłoni. Chwila zawahania. Potem cisza, która mówi więcej niż krzyk.";
    }
    else // SUPERIOR
    {
        int n = nVariant % 3;
        if(n == 0) sBase = "Widzisz wszystko — kto tę broń wykuł, kto nią zabijał, kto z nią płakał w ciemnościach. Ostatni właściciel zapisał w jej głowni słowo mocy, ukryte pod warstwą rdzy. Klinga pragnie powrócić tam, skąd pochodzi ruda — do podziemnych komnat pod zamkiem na wschodzie.";
        if(n == 1) sBase = "Broń przeszła przez siedem rąk i każda zostawiła ślad. Ostatni właściciel nosił ją jako zadośćuczynienie za grzech pierworodny swojego rodu. W głowni tkwi odłamek kości — talizman, który czyni noszącego niedostrzegalnym dla umarłych. Twoje oczy przez chwilę widzą to, co widzą duchy.";
        if(n == 2) sBase = "Broń pamięta wszystkich, których dotknęła. Ale silniejsza jest inna pamięć — chwila, gdy ktoś świadomie wybrał nie zabijać. Ten wybór wzmocnił metal bardziej niż wszystkie stoczone walki. Czujesz przez chwilę siłę tego postanowienia.";
    }

    // Jeśli są imprints bojowe, dodaj echo ostatniego
    int nImpLen = JsonGetLength(jImprints);
    if(nImpLen > 0 && nQuality >= PSYCH_QUALITY_GOOD)
    {
        json jLast    = JsonArrayGet(jImprints, 0);
        string sType  = JsonGetString(JsonObjectGet(jLast, "type"));
        string sKill  = JsonGetString(JsonObjectGet(jLast, "killer"));
        string sVic   = JsonGetString(JsonObjectGet(jLast, "victim"));
        string sArea  = JsonGetString(JsonObjectGet(jLast, "area"));

        if(sType == "kill" && sKill != "" && sVic != "")
            sBase = sBase + "\n\n[Echo bojowe: " + sKill + " zabił " + sVic +
                    (sArea != "" ? " w " + sArea : "") + ".]";
        else if(sType == "death" && sVic != "")
            sBase = sBase + "\n\n[Echo śmierci: " + sVic + " umierał z tą bronią w dłoni" +
                    (sArea != "" ? " w " + sArea : "") + ".]";
    }

    return sBase;
}

string PsychVisionArmor(int nQuality, int nVariant, json jImprints)
{
    string sBase = "";

    if(nQuality == PSYCH_QUALITY_POOR)
    {
        int n = nVariant % 3;
        if(n == 0) sBase = "...ciężar... oddech... czyjś, nie twój...";
        if(n == 1) sBase = "...strach... biegnij... ktoś biegnie... już za późno...";
        if(n == 2) sBase = "...krew na metalu... ciepła... za ciepła...";
    }
    else if(nQuality == PSYCH_QUALITY_GOOD)
    {
        int n = nVariant % 3;
        if(n == 0) sBase = "Zbroję nosił ktoś wysoki, o cierpliwych ruchach. Wchodził w każdą bitwę tak samo — bez pośpiechu, bez strachu. Zbroja pamięta to spokoje i próbuje je przekazać każdemu następnemu właścicielowi. Przez chwilę czujesz ciężar jako ochronę, nie brzemię.";
        if(n == 1) sBase = "Blaszki zbroi były naprawiane wielokrotnie. Każda naprawa to inna para rąk, inny kowal, inne miejsce. Ostatnia naprawa była chaotyczna — igła i nić zamiast nitów. Ktoś bardzo się spieszył. Nie wiadomo, czy zdążył.";
        if(n == 2) sBase = "Zbroję zdjęto z trupa na pobojowisku. Nie z wrogiego — z własnego. Czujesz przez chwilę wstyd tego, kto ją zabrał, i ulgę, bo dało się przeżyć. Potem tylko chłód metalu.";
    }
    else
    {
        int n = nVariant % 2;
        if(n == 0) sBase = "Zbroja była raz przeklęta przez czarownika z Doliny Popiołów — przekleństwo, które miało sprawić, że noszący nie poczuje ostatniego ciosu. Klątwa została zniesiona, ale echo zostało. W ciemności zbroja szepce imię czarownika, jakby czekała, aż ktoś je usłyszy i dokończy dzieło zemsty.";
        if(n == 1) sBase = "Pod dolną płytką napierśnika wygrawerowano znak — nie ozdobny, lecz ochronny, nakreślony przez matkę żołnierza przed jego pierwszą wojną. Żołnierz przeżył siedem wojen. Znak przetrwał wszystkie. Czujesz przez chwilę, że ktoś na ciebie czeka.";
    }

    int nImpLen = JsonGetLength(jImprints);
    if(nImpLen > 0 && nQuality >= PSYCH_QUALITY_GOOD)
    {
        json jLast   = JsonArrayGet(jImprints, 0);
        string sType = JsonGetString(JsonObjectGet(jLast, "type"));
        string sVic  = JsonGetString(JsonObjectGet(jLast, "victim"));
        string sArea = JsonGetString(JsonObjectGet(jLast, "area"));
        if(sType == "death" && sVic != "")
            sBase = sBase + "\n\n[Echo śmierci: " + sVic + " umarł w tej zbroi" +
                    (sArea != "" ? " w " + sArea : "") + ".]";
    }
    return sBase;
}

string PsychVisionRing(int nQuality, int nVariant, json jImprints)
{
    if(nQuality == PSYCH_QUALITY_POOR)
    {
        int n = nVariant % 3;
        if(n == 0) return "...złoto... ciepło... czyjeś palce...";
        if(n == 1) return "...przyrzeczenie... słowa zapomniane... lecz nie przez metal...";
        return        "...zazdrość... kradzież... cień rąk na złocie...";
    }
    if(nQuality == PSYCH_QUALITY_GOOD)
    {
        int n = nVariant % 3;
        if(n == 0) return "Pierścień był zaręczynowym darem. Kobieta nosiła go przez dwadzieścia lat, zanim oddała go dziecku jako pamiątkę. Dziecko sprzedało go handlarzowi w czasie głodu. Metal pamięta miłość lepiej niż ci, którzy ją przeżyli.";
        if(n == 1) return "Pierścień służył jako pieczęć — odciskano go w gorącym wosku, zamykając listy, które mogły kogoś zgubić. Jeden z listów nigdy nie dotarł. Pierścień pamięta, do kogo był adresowany.";
        return          "Skradziony z palca umierającego kupca przy drodze. Złodziej odczuwał wyrzuty sumienia przez trzy lata. Potem już nie.";
    }
    // SUPERIOR
    int n = nVariant % 2;
    if(n == 0) return "Pierścień zawiera ukryty schowek — zbyt mały na cokolwiek materialnego, ale dość duży na słowo. Poprzedni właściciel zamknął w nim imię swojego wroga, by móc je wypowiadać tylko wtedy, gdy jest sam. Imię jeszcze tam jest. Czujesz je na końcu języka, lecz nie potrafisz go произнести.";
    return            "Złoto pierścienia pochodzi z przetopionej biżuterii ofiarnej — oddanej bogom, a następnie skradzionej ze świątyni. Bogowie o tym pamiętają. Noszący ten pierścień przyciąga szczególną uwagę kapłanów — i czegoś starszego od kapłanów.";
}

string PsychVisionMisc(int nQuality, int nVariant, int nBaseType, json jImprints)
{
    if(nQuality == PSYCH_QUALITY_POOR)
    {
        int n = nVariant % 4;
        if(n == 0) return "...czyjeś dłonie... przedmiot przechodzi z rąk do rąk...";
        if(n == 1) return "...cel... zamysł... potem pustka...";
        if(n == 2) return "...ziemia... schowane... zapomniane przez żywych...";
        return            "...strach... szybkie ruchy... ukryj go, szybko...";
    }
    if(nQuality == PSYCH_QUALITY_GOOD)
    {
        int n = nVariant % 4;
        if(n == 0) return "Przedmiot był częścią zestawu — jednego z dziewięciu. Reszta rozeszła się po świecie lub przepadła w czasie wojen. Ten kawałek czeka, aż ktoś zbierze pozostałe. Czujesz niewyraźnie kierunek, z którego pochodzi echo sióstr.";
        if(n == 1) return "Przez chwilę widzisz ręce, które go tworzyły. Stary mistrz, który wiedział, że to jego ostatnie dzieło. Wkładał w każdy ruch pożegnanie i testament. Przedmiot jest lepszy, niż wygląda — jak wszystko, do czego ktoś wkłada duszę.";
        if(n == 2) return "Przedmiot był zakopany przez siedem lat. Zakopał go ktoś, kto się bał — ale nie wrócił. Ziemia go ukształtowała na nowo, powoli, cierpliwie. Teraz nosi w sobie spokój głębokiej gleby i cierpliwość rzeczy, które czekają.";
        return            "Ten przedmiot widział śmierć z bliska. Nie jako narzędzie — jako świadek. Leżał przy umierającym przez ostatnie godziny. Coś zostało — nie złe, nie dobre. Obecność. Jakby ktoś nadal siedział obok i patrzył.";
    }
    // SUPERIOR
    int n = nVariant % 2;
    if(n == 0) return "Przedmiot jest fałszywy — ale tylko po części. Obudowa to kopja, lecz wewnętrzny rdzeń jest oryginalny, stary, załadowany mocą, której fałszerz nie rozumiał. Czujesz pulsowanie, które nie powinno tu być. Coś śpi w środku i nie chce się budzić.";
    return            "Ten przedmiot był raz ofiarowany demonowi w zamian za przychylność. Demon przyjął ofiarę, ale zwrócił przedmiot — ze swoim śladem w środku. Metal pamięta dotyk istoty bez cienia. W ciemnym pokoju przedmiot nie rzuca cienia.";
}

string PsychVisionCreature(object oTarget, int nQuality, int nVariant)
{
    string sName = GetName(oTarget);
    int nRace    = GetRacialType(oTarget);
    int bHostile = GetIsEnemy(oTarget);

    if(nQuality == PSYCH_QUALITY_POOR)
    {
        int n = nVariant % 3;
        if(n == 0) return "...ból... stary, odległy... nie chce być pamiętany...";
        if(n == 1) return "...cel... kroczy w kierunku czegoś, czego nie widać...";
        return            "...kłamstwo... ukryta twarz za tą twarzą...";
    }
    if(nQuality == PSYCH_QUALITY_GOOD)
    {
        int n = nVariant % 3;
        if(n == 0) return "Przez chwilę widzisz " + sName + " oczami kogoś bliskiego. Nie wrogiego — kogoś, kto pamiętał ich inaczej. W tej pamięci są ciepłe chwile, zanim coś poszło nie tak. Lecz co poszło nie tak — tego wizja nie pokazuje.";
        if(n == 1) return "Dusza " + sName + " nosi stare rany, gorsze od fizycznych. Czujesz ciężar decyzji, których nie da się cofnąć. Oni to wiedzą. Idą dalej tylko dlatego, że cofnąć się nie można.";
        return            "Widzisz, co " + sName + " kocha najbardziej. Nie złoto, nie władzę. Coś prostego i kruchego. Ta wiedza daje ci przewagę — albo odpowiedzialność. Zależy od ciebie, jak jej użyjesz.";
    }
    // SUPERIOR
    int n = nVariant % 2;
    if(n == 0) return "Dusza " + sName + " ma pęknięcie — zapieczętowane, lecz widoczne. Ktoś lub coś ma na nich hak: imię, zadłużenie, zakazaną wiedzę. Widzisz przez chwilę twarz wierzyciela. Nie jest ludzka.";
    return            "Skryte imię " + sName + " — to, które nadali im rodzice i którego nikt inny nie zna — przez chwilę pobrzmiewa w twojej świadomości. Prawdziwe imię daje moc nad tym, kto je nosi. Moc tę można wykorzystać raz, zanim imię zniknie z pamięci jak sen.";
}

string PsychVisionArea(object oArea, int nQuality, int nVariant)
{
    string sAreaName = GetName(oArea);

    if(nQuality == PSYCH_QUALITY_POOR)
    {
        int n = nVariant % 3;
        if(n == 0) return "...echo kroków... dawnych, wielu... naraz i razem... minęli tędy wszyscy...";
        if(n == 1) return "...krew w szczelinach kamieni... wyschła dawno... lecz kamień pamięta...";
        return            "...strach zastygnięty w murach... coś złego stało się tu dawno...";
    }
    if(nQuality == PSYCH_QUALITY_GOOD)
    {
        int n = nVariant % 3;
        if(n == 0) return "Miejsce o nazwie " + sAreaName + " widziało dwie epoki. Pierwsza była czasem spokoju — ludzie mieszkali tu, umierali ze starości, grzebali swoich. Potem przyszła zmiana. Kamienie pamiętają obie epoki z równą dokładnością. Ta pierwsza, spokojniejsza, jest jakby głębiej zakorzeniona.";
        if(n == 1) return "W " + sAreaName + " zakończono kiedyś pakt. Dwie strony, jedna świeca, krew na pergaminie. Pakt obowiązuje do dziś, choć obie strony są martwe. Coś pilnuje, by nikt nie naruszył warunków. Czujesz na sobie wzrok czegoś, co liczy.";
        return            "Miejsce to było raz świątynią — nie oficjalną, lecz z wyboru. Ludzie przychodzili tu sami, bez kapłanów. Modlili się do czegoś, co nie ma imienia. Modlitwy zostały wysłuchane i to jest najpotworniejsza część tej historii.";
    }
    // SUPERIOR
    int n = nVariant % 2;
    if(n == 0) return "Widzisz " + sAreaName + " z perspektywy setek lat. Twoje życie jest mgnieniem, lecz przez tę chwilę rozumiesz wszystko, co tu się wydarzyło. Pod podłogą jest komora — zamurowali ją, bo to, co w niej złożyli, nie powinno być widziane. Lecz przez trzysta lat było widziane przez sen przez każdego, kto tu spał.";
    return            "Miejsce ma dwa oblicza nałożone na siebie: to, co widzisz, i to, czym było. Cienka przesłona między nimi pęka przy pełni księżyca. Ci, którzy wiedzą, przychodzą tutaj właśnie wtedy, by korzystać z faktu, że obie rzeczywistości się przenikają i zasady jednej można użyć w drugiej.";
}

// ================================================================
// Rdzeń mechaniki
// ================================================================

int PsychRollInsight(object oPC)
{
    int nInt = GetAbilityModifier(ABILITY_INTELLIGENCE, oPC);
    int nWis = GetAbilityModifier(ABILITY_WISDOM, oPC);
    int nMod = (nInt > nWis) ? nInt : nWis;
    int nRoll = d20() + nMod;
    return nRoll;
}

int PsychRollToQuality(int nRoll)
{
    if(nRoll >= PSYCH_ROLL_SUPERIOR_MIN) return PSYCH_QUALITY_SUPERIOR;
    if(nRoll >= PSYCH_ROLL_GOOD_MIN)     return PSYCH_QUALITY_GOOD;
    return PSYCH_QUALITY_POOR;
}

string PsychQualityLabel(int nQuality)
{
    if(nQuality == PSYCH_QUALITY_SUPERIOR) return "Wyborny";
    if(nQuality == PSYCH_QUALITY_GOOD)     return "Dobry";
    return "Słaby";
}

// Builds array of vision phases (strings) for an item read
json PsychBuildItemVisions(object oPC, object oItem, int nQuality, json jImprints)
{
    int nBase  = GetBaseItemType(oItem);
    int nVar   = d4() - 1; // 0–3
    string sVision = "";

    // DM-authored note takes priority at top quality
    string sDMNote = GetLocalString(oItem, PSYCH_ITEM_LVAR_NOTE);
    if(sDMNote != "" && nQuality >= PSYCH_QUALITY_GOOD)
    {
        json jPhases = JsonArray();
        jPhases = JsonArrayInsert(jPhases, JsonString(sDMNote));
        return jPhases;
    }

    // Weapons: BASE_ITEM 1–32 covers most melee/ranged weapon types
    int bIsWeapon = (nBase >= BASE_ITEM_SHORTSWORD && nBase <= BASE_ITEM_HEAVYCROSSBOW) ||
                    nBase == BASE_ITEM_BASTARDSWORD || nBase == BASE_ITEM_DIREMACE;

    // Armor: BASE_ITEM_ARMOR=16, LEATHER=18, CHAINMAIL=21, FULLPLATE=27, SCALEMAIL=22, etc.
    int bIsArmor  = (nBase == BASE_ITEM_ARMOR) || (nBase == BASE_ITEM_SMALLSHIELD) ||
                    (nBase == BASE_ITEM_TOWERSHIELD) || (nBase == BASE_ITEM_LARGESHIELD);

    // Rings / amulets
    int bIsRing   = (nBase == BASE_ITEM_RING) || (nBase == BASE_ITEM_AMULET);

    if(bIsWeapon)
        sVision = PsychVisionWeapon(nQuality, nVar, jImprints);
    else if(bIsArmor)
        sVision = PsychVisionArmor(nQuality, nVar, jImprints);
    else if(bIsRing)
        sVision = PsychVisionRing(nQuality, nVar, jImprints);
    else
        sVision = PsychVisionMisc(nQuality, nVar, nBase, jImprints);

    json jPhases = JsonArray();
    // Split on \n\n into phases for multi-page display
    int nPos = FindSubString(sVision, "\n\n");
    if(nPos > 0)
    {
        jPhases = JsonArrayInsert(jPhases, JsonString(GetStringLeft(sVision, nPos)));
        string sRest = GetStringRight(sVision, GetStringLength(sVision) - nPos - 2);
        if(sRest != "")
            jPhases = JsonArrayInsert(jPhases, JsonString(sRest));
    }
    else
        jPhases = JsonArrayInsert(jPhases, JsonString(sVision));

    return jPhases;
}

json PsychBuildCreatureVisions(object oPC, object oTarget, int nQuality)
{
    int nVar = d4() - 1;
    string sVision = PsychVisionCreature(oTarget, nQuality, nVar);
    json jPhases = JsonArray();
    jPhases = JsonArrayInsert(jPhases, JsonString(sVision));
    return jPhases;
}

json PsychBuildAreaVisions(object oPC, int nQuality)
{
    int nVar  = d4() - 1;
    object oA = GetArea(oPC);
    string sVision = PsychVisionArea(oA, nQuality, nVar);
    json jPhases = JsonArray();
    jPhases = JsonArrayInsert(jPhases, JsonString(sVision));
    return jPhases;
}

// Initiates a full item read: rolls, generates visions, records log, opens window
void PsychDoReadItem(object oPC, object oItem)
{
    int nCharges = PsychGetCharges(oPC);
    if(nCharges <= 0)
    {
        SendMessageToPC(oPC, "[Psychometria] Twój wgląd jest wyczerpany. Odpocznij lub medytuj, by go odnowić.");
        return;
    }

    string sItemName = GetName(oItem);
    string sUuid     = GetObjectUUID(oItem);
    json   jImprints = PsychGetImprints(sUuid);

    int nRoll    = PsychRollInsight(oPC);
    int nQuality = PsychRollToQuality(nRoll);
    json jPhases = PsychBuildItemVisions(oPC, oItem, nQuality, jImprints);

    PsychConsumeCharge(oPC);

    // Store state on PC for the UI to display
    SetLocalJson(oPC, PSYCH_LVAR_VIS_PHASES,  jPhases);
    SetLocalInt (oPC, PSYCH_LVAR_VIS_IDX,     0);
    SetLocalInt (oPC, PSYCH_LVAR_VIS_ROLL,    nRoll);
    SetLocalString(oPC, PSYCH_LVAR_VIS_TITLE, sItemName);
    SetLocalInt (oPC, PSYCH_LVAR_READ_TYPE,   PSYCH_READ_ITEM);

    // Log to DB (store first phase as summary)
    string sFull = JsonGetString(JsonArrayGet(jPhases, 0));
    PsychAddVisionLog(oPC, sItemName, PSYCH_READ_ITEM, nQuality, sFull, nRoll);

    PsychOpen(oPC);
}

void PsychDoReadCreature(object oPC, object oTarget)
{
    int nCharges = PsychGetCharges(oPC);
    if(nCharges <= 0)
    {
        SendMessageToPC(oPC, "[Psychometria] Twój wgląd jest wyczerpany. Odpocznij lub medytuj, by go odnowić.");
        return;
    }

    string sName = GetName(oTarget);
    int nRoll    = PsychRollInsight(oPC);
    int nQuality = PsychRollToQuality(nRoll);
    json jPhases = PsychBuildCreatureVisions(oPC, oTarget, nQuality);

    PsychConsumeCharge(oPC);

    SetLocalJson(oPC, PSYCH_LVAR_VIS_PHASES,  jPhases);
    SetLocalInt (oPC, PSYCH_LVAR_VIS_IDX,     0);
    SetLocalInt (oPC, PSYCH_LVAR_VIS_ROLL,    nRoll);
    SetLocalString(oPC, PSYCH_LVAR_VIS_TITLE, sName);
    SetLocalInt (oPC, PSYCH_LVAR_READ_TYPE,   PSYCH_READ_CREATURE);

    string sFull = JsonGetString(JsonArrayGet(jPhases, 0));
    PsychAddVisionLog(oPC, sName, PSYCH_READ_CREATURE, nQuality, sFull, nRoll);

    // Notify target if PC
    if(GetIsPC(oTarget))
        SendMessageToPC(oTarget, "[Psychometria] " + GetName(oPC) + " odczytuje twój ślad duchowy.");

    PsychOpen(oPC);
}

void PsychDoReadArea(object oPC)
{
    int nCharges = PsychGetCharges(oPC);
    if(nCharges <= 0)
    {
        SendMessageToPC(oPC, "[Psychometria] Twój wgląd jest wyczerpany. Odpocznij lub medytuj, by go odnowić.");
        return;
    }

    int nRoll    = PsychRollInsight(oPC);
    int nQuality = PsychRollToQuality(nRoll);
    json jPhases = PsychBuildAreaVisions(oPC, nQuality);

    string sAreaName = GetName(GetArea(oPC));

    PsychConsumeCharge(oPC);

    SetLocalJson(oPC, PSYCH_LVAR_VIS_PHASES,  jPhases);
    SetLocalInt (oPC, PSYCH_LVAR_VIS_IDX,     0);
    SetLocalInt (oPC, PSYCH_LVAR_VIS_ROLL,    nRoll);
    SetLocalString(oPC, PSYCH_LVAR_VIS_TITLE, sAreaName);
    SetLocalInt (oPC, PSYCH_LVAR_READ_TYPE,   PSYCH_READ_AREA);

    string sFull = JsonGetString(JsonArrayGet(jPhases, 0));
    PsychAddVisionLog(oPC, sAreaName, PSYCH_READ_AREA, nQuality, sFull, nRoll);

    PsychOpen(oPC);
}

void PsychStartRead(object oPC, int nReadType)
{
    SetLocalInt(oPC, PSYCH_LVAR_READ_TYPE, nReadType);
    if(nReadType == PSYCH_READ_AREA)
    {
        PsychDoReadArea(oPC);
        return;
    }
    int nObjType = (nReadType == PSYCH_READ_CREATURE) ? OBJECT_TYPE_CREATURE : OBJECT_TYPE_ITEM;
    EnterTargetingMode(oPC, nObjType);
    SendMessageToPC(oPC, "[Psychometria] Wskaż " +
        (nReadType == PSYCH_READ_CREATURE ? "istotę" : "przedmiot w ekwipunku") + ".");
}

// ================================================================
// NUI — budowanie okna
// ================================================================

json BuildPsychTabBar(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, PSYCH_TAB_H);
    float fW3   = GetNuiScaleDimension(oPC, (PSYCH_W - 20.0) / 3.0);

    json jTabVis = NuiButton(JsonString("Wizja"));
    jTabVis = NuiId(jTabVis, PSYCH_BTN_TAB_VISION);
    jTabVis = NuiWidth(jTabVis, fW3);
    jTabVis = NuiHeight(jTabVis, fBtnH);

    json jTabJrn = NuiButton(JsonString("Dziennik"));
    jTabJrn = NuiId(jTabJrn, PSYCH_BTN_TAB_JOURNAL);
    jTabJrn = NuiWidth(jTabJrn, fW3);
    jTabJrn = NuiHeight(jTabJrn, fBtnH);

    json jTabIns = NuiButton(JsonString("Wgląd"));
    jTabIns = NuiId(jTabIns, PSYCH_BTN_TAB_INSIGHT);
    jTabIns = NuiWidth(jTabIns, fW3);
    jTabIns = NuiHeight(jTabIns, fBtnH);

    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, jTabVis);
    jRow = JsonArrayInsert(jRow, jTabJrn);
    jRow = JsonArrayInsert(jRow, jTabIns);
    return NuiRow(jRow);
}

json BuildVisionPanel(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, PSYCH_BTN_H);
    float fTextH = GetNuiScaleDimension(oPC, 240.0);
    float fHalfW = GetNuiScaleDimension(oPC, (PSYCH_W - 20.0) / 2.0 - 4.0);

    // Title label
    json jTitle = NuiLabel(NuiBind(PSYCH_BIND_VIS_TITLE), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiHeight(jTitle, fBtnH);

    // Phase indicator + roll info
    json jPhase = NuiLabel(NuiBind(PSYCH_BIND_VIS_PHASE), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jPhase = NuiWidth(jPhase, GetNuiScaleDimension(oPC, 120.0));
    jPhase = NuiHeight(jPhase, fBtnH);

    json jRollLbl = NuiLabel(NuiBind(PSYCH_BIND_VIS_ROLL), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jRollLbl = NuiHeight(jRollLbl, fBtnH);

    json jInfoRow = JsonArray();
    jInfoRow = JsonArrayInsert(jInfoRow, jPhase);
    jInfoRow = JsonArrayInsert(jInfoRow, jRollLbl);

    // Vision text area (read-only)
    json jText = NuiText(NuiBind(PSYCH_BIND_VIS_TEXT), JsonBool(FALSE));
    jText = NuiHeight(jText, fTextH);

    // Buttons: Next Phase + Read Item + Read Creature + Read Area
    json jBtnNext = NuiButton(JsonString("Następne echo"));
    jBtnNext = NuiId(jBtnNext, PSYCH_BTN_NEXT_PHASE);
    jBtnNext = NuiEnabled(NuiBind(PSYCH_BIND_VIS_NEXT_ENA));
    jBtnNext = NuiHeight(jBtnNext, fBtnH);
    jBtnNext = NuiWidth(jBtnNext, GetNuiScaleDimension(oPC, 130.0));

    json jBtnRI = NuiButton(NuiBind(PSYCH_BIND_VIS_READ_LBL));
    jBtnRI = NuiId(jBtnRI, PSYCH_BTN_READ_ITEM);
    jBtnRI = NuiEnabled(NuiBind(PSYCH_BIND_VIS_READ_ENA));
    jBtnRI = NuiHeight(jBtnRI, fBtnH);
    jBtnRI = NuiWidth(jBtnRI, GetNuiScaleDimension(oPC, 160.0));

    json jBtnRC = NuiButton(JsonString("Odczytaj istotę"));
    jBtnRC = NuiId(jBtnRC, PSYCH_BTN_READ_CREATURE);
    jBtnRC = NuiHeight(jBtnRC, fBtnH);
    jBtnRC = NuiWidth(jBtnRC, GetNuiScaleDimension(oPC, 150.0));

    json jBtnRA = NuiButton(JsonString("Odczytaj miejsce"));
    jBtnRA = NuiId(jBtnRA, PSYCH_BTN_READ_AREA);
    jBtnRA = NuiHeight(jBtnRA, fBtnH);
    jBtnRA = NuiWidth(jBtnRA, GetNuiScaleDimension(oPC, 150.0));

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, jBtnNext);
    jBtnRow = JsonArrayInsert(jBtnRow, jBtnRI);
    jBtnRow = JsonArrayInsert(jBtnRow, jBtnRC);
    jBtnRow = JsonArrayInsert(jBtnRow, jBtnRA);

    json jPanel = JsonArray();
    jPanel = JsonArrayInsert(jPanel, jTitle);
    jPanel = JsonArrayInsert(jPanel, NuiRow(jInfoRow));
    jPanel = JsonArrayInsert(jPanel, jText);
    jPanel = JsonArrayInsert(jPanel, NuiRow(jBtnRow));
    return NuiCol(jPanel);
}

json BuildJournalPanel(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, PSYCH_BTN_H);
    float fRowH  = GetNuiScaleDimension(oPC, PSYCH_ROW_H);
    float fBodyH = GetNuiScaleDimension(oPC, 160.0);

    // List columns: subject (elastic), date (60px)
    json jSubjLbl = NuiLabel(NuiBind(PSYCH_BIND_JRN_SUBJ), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    json jDateLbl = NuiLabel(NuiBind(PSYCH_BIND_JRN_DATE), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jDateLbl = NuiWidth(jDateLbl, GetNuiScaleDimension(oPC, 70.0));

    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, jSubjLbl);
    jRow = JsonArrayInsert(jRow, jDateLbl);

    json jList = NuiList(NuiRow(jRow), NuiBind(PSYCH_BIND_JRN_ENC), fRowH);
    jList = NuiId(jList, PSYCH_BTN_JRN_ROW);

    // Body text: shown when row selected
    json jBody = NuiText(NuiBind(PSYCH_BIND_JRN_BODY), JsonBool(FALSE));
    jBody = NuiHeight(jBody, fBodyH);

    json jPanel = JsonArray();
    jPanel = JsonArrayInsert(jPanel, jList);
    jPanel = JsonArrayInsert(jPanel, jBody);
    return NuiCol(jPanel);
}

json BuildInsightPanel(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, PSYCH_BTN_H);

    json jLblCur = NuiLabel(NuiBind(PSYCH_BIND_INS_STATUS), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jLblCur = NuiHeight(jLblCur, GetNuiScaleDimension(oPC, 36.0));

    json jBar = NuiProgressBar(NuiBind(PSYCH_BIND_INS_BAR));
    jBar = NuiHeight(jBar, GetNuiScaleDimension(oPC, 18.0));

    json jInfo1 = NuiLabel(JsonString("Wgląd odnawia się przez odpoczynek (+2 ładunki)."), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jInfo1 = NuiHeight(jInfo1, fBtnH);

    json jInfo2 = NuiLabel(JsonString("Medytacja (koszt: 5 HP, cooldown 5 min) przywraca 1 ładunek."), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jInfo2 = NuiHeight(jInfo2, fBtnH);

    json jInfo3 = NuiLabel(JsonString("Jakość wizji: Słaba (rzut <12) / Dobra (12–17) / Wyborną (18+)."), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jInfo3 = NuiHeight(jInfo3, fBtnH);

    json jBtnMed = NuiButton(JsonString("Medytuj"));
    jBtnMed = NuiId(jBtnMed, PSYCH_BTN_MEDITATE);
    jBtnMed = NuiEnabled(NuiBind(PSYCH_BIND_INS_MED_ENA));
    jBtnMed = NuiTooltip(jBtnMed, NuiBind(PSYCH_BIND_INS_MED_TIP));
    jBtnMed = NuiHeight(jBtnMed, fBtnH);
    jBtnMed = NuiWidth(jBtnMed, GetNuiScaleDimension(oPC, 120.0));

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, jBtnMed);

    json jPanel = JsonArray();
    jPanel = JsonArrayInsert(jPanel, jLblCur);
    jPanel = JsonArrayInsert(jPanel, jBar);
    jPanel = JsonArrayInsert(jPanel, jInfo1);
    jPanel = JsonArrayInsert(jPanel, jInfo2);
    jPanel = JsonArrayInsert(jPanel, jInfo3);
    jPanel = JsonArrayInsert(jPanel, NuiRow(jBtnRow));
    return NuiCol(jPanel);
}

json BuildPsychWindow(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, PSYCH_BTN_H);

    json jTabBar = BuildPsychTabBar(oPC);

    // Named group whose layout is replaced when tabs change (via NuiSetGroupLayout)
    float fContentH = GetNuiScaleDimension(oPC, PSYCH_H - PSYCH_TAB_H - PSYCH_BTN_H - 24.0);
    json jContentGroup = NuiGroup(BuildVisionPanel(oPC), JsonBool(TRUE), NUI_SCROLLBARS_Y);
    jContentGroup = NuiId(jContentGroup, PSYCH_GRP_CONTENT);
    jContentGroup = NuiHeight(jContentGroup, fContentH);

    // Close button
    json jBtnClose = NuiButton(JsonString("Zamknij"));
    jBtnClose = NuiId(jBtnClose, PSYCH_BTN_CLOSE);
    jBtnClose = NuiHeight(jBtnClose, fBtnH);
    jBtnClose = NuiWidth(jBtnClose, GetNuiScaleDimension(oPC, 80.0));

    json jBotRow = JsonArray();
    jBotRow = JsonArrayInsert(jBotRow, NuiSpacer());
    jBotRow = JsonArrayInsert(jBotRow, jBtnClose);

    json jRoot = JsonArray();
    jRoot = JsonArrayInsert(jRoot, jTabBar);
    jRoot = JsonArrayInsert(jRoot, jContentGroup);
    jRoot = JsonArrayInsert(jRoot, NuiRow(jBotRow));

    json jWin = NuiWindow(
        NuiCol(jRoot),
        JsonString("Psychometria — Dotyk Przeszłości"),
        NuiBind(PSYCH_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(TRUE)
    );
    return jWin;
}

// ================================================================
// Feed functions — push data into live window
// ================================================================

void FeedVisionPanel(object oPC, int nToken)
{
    json jPhases = GetLocalJson(oPC, PSYCH_LVAR_VIS_PHASES);
    int nIdx     = GetLocalInt(oPC,  PSYCH_LVAR_VIS_IDX);
    int nRoll    = GetLocalInt(oPC,  PSYCH_LVAR_VIS_ROLL);
    string sTitle = GetLocalString(oPC, PSYCH_LVAR_VIS_TITLE);
    int nTotal   = JsonGetLength(jPhases);

    string sPhaseText = "";
    if(nTotal > 0 && nIdx < nTotal)
        sPhaseText = JsonGetString(JsonArrayGet(jPhases, nIdx));

    NuiSetBind(oPC, nToken, PSYCH_BIND_VIS_TITLE,
        (sTitle != "") ? JsonString(sTitle) : JsonString("— brak wizji —"));
    NuiSetBind(oPC, nToken, PSYCH_BIND_VIS_TEXT,  JsonString(sPhaseText));
    NuiSetBind(oPC, nToken, PSYCH_BIND_VIS_PHASE,
        JsonString("Echo " + IntToString(nIdx + 1) + " / " + IntToString(nTotal > 0 ? nTotal : 1)));
    NuiSetBind(oPC, nToken, PSYCH_BIND_VIS_ROLL,
        JsonString("Rzut: " + IntToString(nRoll) + " (" + PsychQualityLabel(PsychRollToQuality(nRoll)) + ")"));
    NuiSetBind(oPC, nToken, PSYCH_BIND_VIS_NEXT_ENA, JsonBool(nTotal > 1 && nIdx < nTotal - 1));
    NuiSetBind(oPC, nToken, PSYCH_BIND_VIS_READ_ENA, JsonBool(TRUE));
    NuiSetBind(oPC, nToken, PSYCH_BIND_VIS_READ_LBL, JsonString("Odczytaj przedmiot"));
}

void FeedJournalPanel(object oPC, int nToken)
{
    json jLog    = PsychGetVisionLog(oPC);
    int nCount   = JsonGetLength(jLog);
    int nSelIdx  = GetLocalInt(oPC, PSYCH_LVAR_JRN_IDX);

    json jSubjs = JsonArray();
    json jDates = JsonArray();
    json jEncs  = JsonArray();

    int i;
    for(i = 0; i < nCount; i++)
    {
        json jRow    = JsonArrayGet(jLog, i);
        string sSubj = JsonGetString(JsonObjectGet(jRow, "subject"));
        int nTs      = JsonGetInt(JsonObjectGet(jRow, "created_at"));
        string sDate = PsychFormatDate(nTs);

        jSubjs = JsonArrayInsert(jSubjs, JsonString(sSubj));
        jDates = JsonArrayInsert(jDates, JsonString(sDate));
        jEncs  = JsonArrayInsert(jEncs,  JsonBool(i == nSelIdx));
    }

    NuiSetBind(oPC, nToken, PSYCH_BIND_JRN_SUBJ, jSubjs);
    NuiSetBind(oPC, nToken, PSYCH_BIND_JRN_DATE, jDates);
    NuiSetBind(oPC, nToken, PSYCH_BIND_JRN_ENC,  jEncs);

    // Show selected entry body
    string sBody = "";
    if(nCount > 0 && nSelIdx < nCount)
    {
        json jSel = JsonArrayGet(jLog, nSelIdx);
        sBody = JsonGetString(JsonObjectGet(jSel, "vision_text"));
    }
    NuiSetBind(oPC, nToken, PSYCH_BIND_JRN_BODY, JsonString(sBody));
}

void FeedInsightPanel(object oPC, int nToken)
{
    int nCharges = PsychGetCharges(oPC);
    float fBar   = IntToFloat(nCharges) / IntToFloat(PSYCH_CHARGE_MAX);

    NuiSetBind(oPC, nToken, PSYCH_BIND_INS_STATUS,
        JsonString("Wgląd: " + IntToString(nCharges) + " / " + IntToString(PSYCH_CHARGE_MAX)));
    NuiSetBind(oPC, nToken, PSYCH_BIND_INS_BAR,     JsonFloat(fBar));

    int nLastMed = GetLocalInt(oPC, PSYCH_LVAR_MED_TIMER);
    int nNow     = GetTimeSecond() + GetTimeMinute()*60 + GetTimeHour()*3600;
    int bMedReady = (nNow - nLastMed) >= PSYCH_MED_COOLDOWN;
    int bHasHP    = GetCurrentHitPoints(oPC) > PSYCH_MED_COST_HP + 5;

    NuiSetBind(oPC, nToken, PSYCH_BIND_INS_MED_ENA, JsonBool(bMedReady && bHasHP && nCharges < PSYCH_CHARGE_MAX));
    NuiSetBind(oPC, nToken, PSYCH_BIND_INS_MED_TIP,
        bMedReady ? JsonString("Medytacja: koszt " + IntToString(PSYCH_MED_COST_HP) + " HP")
                  : JsonString("Cooldown medytacji jeszcze trwa."));
}

void PsychSetTab(object oPC, int nToken, int nTab)
{
    SetLocalInt(oPC, PSYCH_LVAR_TAB, nTab);

    // Replace group content for the selected tab
    if(nTab == PSYCH_TAB_VISION)
    {
        NuiSetGroupLayout(oPC, nToken, PSYCH_GRP_CONTENT, BuildVisionPanel(oPC));
        FeedVisionPanel(oPC, nToken);
    }
    if(nTab == PSYCH_TAB_JOURNAL)
    {
        NuiSetGroupLayout(oPC, nToken, PSYCH_GRP_CONTENT, BuildJournalPanel(oPC));
        FeedJournalPanel(oPC, nToken);
    }
    if(nTab == PSYCH_TAB_INSIGHT)
    {
        NuiSetGroupLayout(oPC, nToken, PSYCH_GRP_CONTENT, BuildInsightPanel(oPC));
        FeedInsightPanel(oPC, nToken);
    }
}

void PsychOpen(object oPC)
{
    int nToken = NuiFindWindow(oPC, PSYCH_WIN_MAIN);
    if(nToken == 0)
    {
        json jWin  = BuildPsychWindow(oPC);
        float fW   = GetNuiScaleDimension(oPC, PSYCH_W);
        float fH   = GetNuiScaleDimension(oPC, PSYCH_H);
        json jGeom = NuiRect(80.0, 60.0, fW, fH);
        nToken = NuiCreate(oPC, jWin, PSYCH_WIN_MAIN);
        if(nToken == 0) return;
        NuiSetBind(oPC, nToken, PSYCH_WIN_GEOM, jGeom);
    }

    int nTab = GetLocalInt(oPC, PSYCH_LVAR_TAB);
    PsychSetTab(oPC, nToken, nTab);
}

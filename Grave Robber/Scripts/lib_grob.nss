// lib_grob.nss — core logic, NUI layout builders and action handlers.

#include "lib_grob_def"

// ================================================================
// Flavour helpers
// ================================================================

string GrobGetTierName(int nTier)
{
    switch(nTier)
    {
        case 0: return "Nędznik";
        case 1: return "Pospólstwo";
        case 2: return "Wojownik";
        case 3: return "Szlachcic";
        case 4: return "Starożytny";
    }
    return "Nieznany";
}

json GrobGetTierColor(int nTier)
{
    switch(nTier)
    {
        case 0: return NuiColor(130, 130, 130);  // gray
        case 1: return NuiColor(200, 200, 200);  // white
        case 2: return NuiColor(130, 180, 240);  // steel-blue
        case 3: return NuiColor(220, 190, 80);   // gold
        case 4: return NuiColor(180, 80, 220);   // dark-purple
    }
    return NuiColor(200, 200, 200);
}

// Returns 0–100; used to fill a progress bar.
int GrobGetRiskPercent(int nTier)
{
    switch(nTier)
    {
        case 0: return 15;
        case 1: return 30;
        case 2: return 50;
        case 3: return 70;
        case 4: return 90;
    }
    return 20;
}

string GrobGetAgeEstimate(int nTier)
{
    switch(nTier)
    {
        case 0: return "Niedawny";
        case 1: return "Kilka dekad";
        case 2: return "Ponad sto lat";
        case 3: return "Dwa, trzy wieki";
        case 4: return "Niepamięć wieków";
    }
    return "Nieznany";
}

string GrobGetDesecrationTitle(int nPts)
{
    if(nPts < GROB_DESECR_WARN)     return "Czysty";
    if(nPts < GROB_DESECR_PROFANER) return "Podejrzany";
    if(nPts < GROB_DESECR_DEFILER)  return "Profaner";
    if(nPts < GROB_DESECR_MAX)      return "Kaliciel Grobów";
    return "Bezczeszciel Umarłych";
}

// Generates a procedural epitaph if the placeable has no GROB_EPITAPH lvar.
string GrobGenEpitaph(int nTier)
{
    int nRoll = Random(5);
    switch(nTier)
    {
        case 0:
        {
            string aTier0[5];
            aTier0[0] = "Tu leży nieznany.\nNikt nie płakał.";
            aTier0[1] = "Bez imienia, bez pamięci.\nProch wrócił do prochu.";
            aTier0[2] = "Nędzarz, żebrak i człowiek.\nBóg wie, kto.";
            aTier0[3] = "Żył. Umarł.\nTo wszystko, co po nim zostało.";
            aTier0[4] = "Imię zapomniane.\nDucha nie ma komu żałować.";
            return aTier0[nRoll];
        }
        case 1:
        {
            string aTier1[5];
            aTier1[0] = "Tomasz, syn garncarza.\nŻył uczciwie, umarł spokojnie.";
            aTier1[1] = "Anno Domini...\nNiech odpoczywa w pokoju Pańskim.";
            aTier1[2] = "Marta z Preczewa.\nDobra żona i matka siedmiorga dzieci.";
            aTier1[3] = "Paweł Kowal.\nPracował twardymi dłońmi przez całe życie.";
            aTier1[4] = "Zuzanna, wdowa.\nBóg jest jej sędzią — nie my.";
            return aTier1[nRoll];
        }
        case 2:
        {
            string aTier2[5];
            aTier2[0] = "Hromund, wojownik.\nPoległ w obronie czci, nie własnej.";
            aTier2[1] = "Tu spoczywa kości dzielnego żołnierza.\nNazwisko skuto z kamienia.";
            aTier2[2] = "Ragnar z Czarnego Lasu.\nZgładzony — przez kogo, nie powiemy.";
            aTier2[3] = "Weteran trzech wojen.\nW czwartej odetchnął po raz ostatni.";
            aTier2[4] = "Zbigniew Żelazny.\nMiecz złożył tu. Dusz nie rachuj.";
            return aTier2[nRoll];
        }
        case 3:
        {
            string aTier3[5];
            aTier3[0] = "Hrabina Marta von Stein.\nBogata i zapomniana przez własnych.";
            aTier3[1] = "Lord Aldric de Mourne.\nZłoto i honor leżą razem z prochami.";
            aTier3[2] = "Tu spoczywa Księżna Elwira.\nProsimy o niebudzenie.";
            aTier3[3] = "Baron Konrad, fundator kościoła.\nKościół stoi. Baron nie.";
            aTier3[4] = "Wielmożna Izabela z rodu Kruków.\nSerce zimne za życia — i po śmierci.";
            return aTier3[nRoll];
        }
        case 4:
        {
            string aTier4[5];
            aTier4[0] = "[Runy zatarte przez czas]\n[Znaczenie nieznane]";
            aTier4[1] = "Pochowany przed epoką bogów.\nIch język zaginął razem z nimi.";
            aTier4[2] = "ΑΡΧΑΙΟΣ ΝΕΚΡΟΣ\nMors ultima linea rerum est.";
            aTier4[3] = "Tu leży ktoś, kto nie chciał umierać.\nI nie jest pewne, czy mu się udało.";
            aTier4[4] = "Pieczęć krwi pulsuje słabo…\nSłowa na głazie zmieniają się z każdą wizytą.";
            return aTier4[nRoll];
        }
    }
    return "Kamień milczy.";
}

string GrobGetEpitaph(object oGrave)
{
    string sCustom = GetLocalString(oGrave, "GROB_EPITAPH");
    if(sCustom != "") return sCustom;
    return GrobGenEpitaph(GetLocalInt(oGrave, "GROB_TIER"));
}

int GrobGetTier(object oGrave)
{
    int nTier = GetLocalInt(oGrave, "GROB_TIER");
    if(nTier < 0) nTier = 0;
    if(nTier > 4) nTier = 4;
    return nTier;
}

int GrobHasTools(object oPC)
{
    if(!GROB_TOOLS_REQUIRED) return TRUE;
    object oItem = GetItemPossessedBy(oPC, GROB_TOOLS_TAG);
    return GetIsObjectValid(oItem);
}

// ================================================================
// Outcome rolling
// ================================================================

// Returns gold amount for a given tier roll.
int GrobRollGold(int nTier)
{
    switch(nTier)
    {
        case 0: return Random(7)  + 2;    // 2–8 gp
        case 1: return (Random(6)  + 1) * 10; // 10–60 gp
        case 2: return (Random(4)  + 1) * 25; // 25–100 gp
        case 3: return (Random(6)  + 1) * 50; // 50–300 gp
        case 4: return (Random(10) + 1) * 100;// 100–1000 gp
    }
    return 5;
}

string GrobRollLootDesc(int nTier, int nGold)
{
    string sGoldLine = IntToString(nGold) + " sztuk złota";
    switch(nTier)
    {
        case 0:
            return sGoldLine + "\nParę zrudziałych monet i resztki zgniłej tkaniny.";
        case 1:
            return sGoldLine + "\nSrebrna broszka, stara sakiewka i osobiste drobiazgi.";
        case 2:
            return sGoldLine + "\nRdzawy puginał, skórzana torba żołnierska\ni parę złotych monet zawinięta w szmatę.";
        case 3:
            return sGoldLine + "\nPierścień sygnetowy z herbem rodu,\nnaszyjnik ze szlachetnym kamieniem\ni zapieczetowany list testamentowy.";
        case 4:
            return sGoldLine + "\nPradawne złote monety — bite przez dawno zapomniane\nkrólestwo. Fragmenty zbroi ze stopów niewiadomego\npochodzenia. Czarny kamień pulsujący słabym ciepłem.";
    }
    return sGoldLine;
}

// Returns TRUE if the PC triggers a trap based on tier and INT modifier.
int GrobRollTrap(object oPC, int nTier)
{
    int nBaseDC = 10 + nTier * 7;        // 10, 17, 24, 31, 38
    int nSearch = GetSkillRank(SKILL_SEARCH, oPC, TRUE);
    int nRoll   = d20() + nSearch;
    return (nRoll < nBaseDC);
}

// Returns TRUE if the PC is cursed upon opening the grave.
int GrobRollCurse(object oPC, int nTier)
{
    if(nTier < 1) return FALSE;
    int nBaseDC = 8 + nTier * 6;         // 14, 20, 26, 32
    int nWill   = GetWillSavingThrow(oPC);
    int nRoll   = d20() + nWill;
    return (nRoll < nBaseDC);
}

void GrobApplyTrap(object oPC, int nTier)
{
    int nDmg;
    string sMsg;
    switch(nTier)
    {
        case 0:
            // Crude tripwire — small bludgeoning
            nDmg = d4() + 1;
            sMsg = "Pęknięty kamień spada na twoje dłonie. Boli.";
            break;
        case 1:
            nDmg = d6(2);
            sMsg = "Igła nasączona trucizną kłuje palec. Czujesz mdłości.";
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                EffectPoison(POISON_BLADE_BANE_1), oPC, 60.0);
            break;
        case 2:
            nDmg = d8(2) + 2;
            sMsg = "Ostrze sprężynowe rozrywa ramię. Krew na ziemi.";
            break;
        case 3:
            nDmg = d10(3);
            sMsg = "Rój zatrutych kolców wystrzeliwuje z wieka trumny.\nKażda kolka parzy jak żar.";
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                EffectPoison(POISON_BLACK_LOTUS_EXTRACT), oPC, 90.0);
            break;
        case 4:
            nDmg = d12(3) + 5;
            sMsg = "Runa na pokrywie wybucha czarnym ogniem.\nStajesz w płomieniach przekleństwa.";
            ApplyEffectToObject(DURATION_TYPE_INSTANT,
                EffectDamage(d6(2), DAMAGE_TYPE_NEGATIVE), oPC);
            break;
        default:
            nDmg = d6();
            sMsg = "Pułapka!";
    }
    ApplyEffectToObject(DURATION_TYPE_INSTANT,
        EffectDamage(nDmg, DAMAGE_TYPE_PIERCING), oPC);
    SendMessageToPC(oPC, "[Grób] " + sMsg);
    FloatingTextStringOnCreature("Pułapka! -" + IntToString(nDmg) + " pp.", oPC, FALSE);
}

void GrobApplyCurse(object oPC, int nTier)
{
    string sMsg;
    switch(nTier)
    {
        case 1:
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                EffectAbilityDecrease(ABILITY_CHARISMA, 2), oPC, 1800.0);
            sMsg = "Mgła martwego zimna otacza cię.\nKlątwa nędzarza przylgnęła do skóry.";
            break;
        case 2:
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                EffectAbilityDecrease(ABILITY_STRENGTH, 2), oPC, 3600.0);
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                EffectAbilityDecrease(ABILITY_CHARISMA, 2), oPC, 3600.0);
            sMsg = "Duch wojownika chwyta za gardło.\nSiły odpływają — jego przekleństwo trwa.";
            break;
        case 3:
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                EffectCurse(2, 2, 0, 0, 2, 0), oPC, 7200.0);
            sMsg = "Złota rękawica umarłego szlachcica\nzaciska się na twoim sercu.\nDworzanie go szanowali z przymusu — ty będziesz czuł to samo.";
            break;
        case 4:
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                EffectCurse(3, 3, 3, 3, 3, 3), oPC, 14400.0);
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                EffectAbilityDecrease(ABILITY_CONSTITUTION, 4), oPC, 7200.0);
            sMsg = "Coś, co spało od wieków, teraz cię widzi.\nKlątwa starożytna — ciężka jak góra.";
            break;
        default:
            sMsg = "Mroczna moc dotyka twojego umysłu.";
    }
    SendMessageToPC(oPC, "[Grób] " + sMsg);
    FloatingTextStringOnCreature("Przeklęty!", oPC, FALSE);
}

void GrobCheckDesecrationEffects(object oPC)
{
    int nPts = GrobGetDesecration(GetObjectUUID(oPC));

    // Remove all previous grob debuffs, then re-apply at correct level.
    // We track debuffs via a lvar so we don't stack.
    int nPrevLevel = GetLocalInt(oPC, "GROB_DEBUFF_LEVEL");
    int nNewLevel  = 0;
    if(nPts >= GROB_DESECR_MAX)      nNewLevel = 4;
    else if(nPts >= GROB_DESECR_DEFILER)  nNewLevel = 3;
    else if(nPts >= GROB_DESECR_PROFANER) nNewLevel = 2;
    else if(nPts >= GROB_DESECR_WARN)     nNewLevel = 1;

    if(nNewLevel == nPrevLevel) return;
    SetLocalInt(oPC, "GROB_DEBUFF_LEVEL", nNewLevel);

    // Notify only on escalation.
    if(nNewLevel > nPrevLevel)
    {
        switch(nNewLevel)
        {
        case 1:
            SendMessageToPC(oPC, "[Zbezczeszczenie] Kościół obserwuje cię z niepokojem.");
            break;
        case 2:
            SendMessageToPC(oPC, "[Zbezczeszczenie] Jesteś Profanerem. Klerycy traktują cię chłodniej.");
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                EffectAbilityDecrease(ABILITY_CHARISMA, 3), oPC, 86400.0);
            break;
        case 3:
            SendMessageToPC(oPC, "[Zbezczeszczenie] Kalicielu Grobów — duchy nie dają ci spokoju.");
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                EffectAbilityDecrease(ABILITY_CHARISMA, 5), oPC, 86400.0);
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                EffectAbilityDecrease(ABILITY_WISDOM, 3), oPC, 86400.0);
            break;
        case 4:
            SendMessageToPC(oPC, "[Zbezczeszczenie] Bezczeszcicielu Umarłych — bogowie odwracają wzrok.");
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                EffectCurse(4, 4, 4, 4, 4, 4), oPC, 86400.0);
            FloatingTextStringOnCreature("Bogowie odwracają wzrok!", oPC, FALSE);
            break;
        }
    }
}

// ================================================================
// NUI — Inspect view
// ================================================================

json BuildGrobInspectView(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, 32.0);
    float fW    = GetNuiScaleDimension(oPC, 540.0);

    // Epitaph text box (tall, center-aligned)
    json jEpitaph = NuiGroup(
        NuiCol(JsonArrayInsert(JsonArray(),
            NuiText(NuiBind(GROB_BIND_EPITAPH), FALSE))),
        TRUE, NUI_SCROLLBARS_NONE);
    jEpitaph = NuiHeight(jEpitaph, GetNuiScaleDimension(oPC, 120.0));

    // Age row
    json jAgeLbl   = NuiLabel(JsonString("Wiek:"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jAgeLbl = NuiWidth(jAgeLbl, GetNuiScaleDimension(oPC, 70.0));
    json jAgeVal   = NuiLabel(NuiBind(GROB_BIND_AGE_LBL), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));

    json jTierLbl  = NuiLabel(JsonString("Klasa:"), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jTierLbl = NuiWidth(jTierLbl, GetNuiScaleDimension(oPC, 70.0));
    json jTierVal  = NuiLabel(NuiBind(GROB_BIND_TIER_LBL), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTierVal = NuiStyleForegroundColor(jTierVal, NuiBind(GROB_BIND_TIER_COLOR));
    jTierVal = NuiWidth(jTierVal, GetNuiScaleDimension(oPC, 120.0));

    json jInfoRow = JsonArray();
    jInfoRow = JsonArrayInsert(jInfoRow, jAgeLbl);
    jInfoRow = JsonArrayInsert(jInfoRow, jAgeVal);
    jInfoRow = JsonArrayInsert(jInfoRow, NuiSpacer());
    jInfoRow = JsonArrayInsert(jInfoRow, jTierLbl);
    jInfoRow = JsonArrayInsert(jInfoRow, jTierVal);

    // Risk row (label + progress bar)
    json jRiskLbl = NuiLabel(NuiBind(GROB_BIND_RISK_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jRiskLbl = NuiWidth(jRiskLbl, GetNuiScaleDimension(oPC, 150.0));
    json jRiskBar = NuiProgressBar(NuiBind(GROB_BIND_RISK_VAL));
    jRiskBar = NuiHeight(jRiskBar, GetNuiScaleDimension(oPC, 18.0));

    json jRiskRow = JsonArray();
    jRiskRow = JsonArrayInsert(jRiskRow, jRiskLbl);
    jRiskRow = JsonArrayInsert(jRiskRow, jRiskBar);

    // Separator label
    json jSep = NuiLabel(JsonString("────────────────────────────────────────"),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jSep = NuiStyleForegroundColor(jSep, NuiColor(80, 80, 80));
    jSep = NuiHeight(jSep, GetNuiScaleDimension(oPC, 20.0));

    // PC desecration row
    json jDescrLbl = NuiLabel(NuiBind(GROB_BIND_DESECR_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jDescrLbl = NuiWidth(jDescrLbl, GetNuiScaleDimension(oPC, 160.0));
    json jDescrBar = NuiProgressBar(NuiBind(GROB_BIND_DESECR_VAL));
    jDescrBar = NuiHeight(jDescrBar, GetNuiScaleDimension(oPC, 18.0));

    json jDescrRow = JsonArray();
    jDescrRow = JsonArrayInsert(jDescrRow, jDescrLbl);
    jDescrRow = JsonArrayInsert(jDescrRow, jDescrBar);

    // Desecration title
    json jDescrTitle = NuiLabel(NuiBind(GROB_BIND_DESECR_TTL),
        JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jDescrTitle = NuiStyleForegroundColor(jDescrTitle, NuiColor(200, 100, 100));
    jDescrTitle = NuiHeight(jDescrTitle, GetNuiScaleDimension(oPC, 20.0));

    // Action buttons row
    json jRobBtn = NuiButton(NuiBind(GROB_BIND_ROB_LBL));
    jRobBtn = NuiId(jRobBtn, GROB_BTN_ROB);
    jRobBtn = NuiEnabled(jRobBtn, NuiBind(GROB_BIND_ROB_ENA));
    jRobBtn = NuiWidth(jRobBtn, GetNuiScaleDimension(oPC, 180.0));
    jRobBtn = NuiHeight(jRobBtn, fBtnH);

    json jRespBtn = NuiButton(JsonString("Oddaj szacunek"));
    jRespBtn = NuiId(jRespBtn, GROB_BTN_RESPECT);
    jRespBtn = NuiEnabled(jRespBtn, NuiBind(GROB_BIND_RESP_ENA));
    jRespBtn = NuiWidth(jRespBtn, GetNuiScaleDimension(oPC, 180.0));
    jRespBtn = NuiHeight(jRespBtn, fBtnH);

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, jRobBtn);
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());
    jBtnRow = JsonArrayInsert(jBtnRow, jRespBtn);

    // Assemble column
    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 8.0));
    jCol = JsonArrayInsert(jCol, jEpitaph);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 8.0));
    jCol = JsonArrayInsert(jCol, NuiRow(jInfoRow));
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 6.0));
    jCol = JsonArrayInsert(jCol, NuiRow(jRiskRow));
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 4.0));
    jCol = JsonArrayInsert(jCol, jSep);
    jCol = JsonArrayInsert(jCol, NuiRow(jDescrRow));
    jCol = JsonArrayInsert(jCol, jDescrTitle);
    jCol = JsonArrayInsert(jCol, NuiSpacer());
    jCol = JsonArrayInsert(jCol, NuiRow(jBtnRow));
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 8.0));

    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    json jMain = JsonArray();
    jMain = JsonArrayInsert(jMain, jSide);
    jMain = JsonArrayInsert(jMain, NuiWidth(NuiCol(jCol), fW));
    jMain = JsonArrayInsert(jMain, jSide);
    return NuiRow(jMain);
}

// ================================================================
// NUI — Result view
// ================================================================

json BuildGrobResultView(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, 32.0);
    float fW    = GetNuiScaleDimension(oPC, 540.0);

    // Outcome title (success / trap / cursed)
    json jOutTitle = NuiLabel(NuiBind(GROB_BIND_OUT_LBL),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jOutTitle = NuiStyleForegroundColor(jOutTitle, NuiBind(GROB_BIND_OUT_COLOR));
    jOutTitle = NuiHeight(jOutTitle, GetNuiScaleDimension(oPC, 36.0));

    // Outcome description (tall text box)
    json jOutTxt = NuiGroup(
        NuiCol(JsonArrayInsert(JsonArray(),
            NuiText(NuiBind(GROB_BIND_OUT_TXT), FALSE))),
        TRUE, NUI_SCROLLBARS_NONE);
    jOutTxt = NuiHeight(jOutTxt, GetNuiScaleDimension(oPC, 100.0));

    // Gold label (centered)
    json jGoldLbl = NuiLabel(NuiBind(GROB_BIND_GOLD_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jGoldLbl = NuiHeight(jGoldLbl, GetNuiScaleDimension(oPC, 26.0));
    jGoldLbl = NuiStyleForegroundColor(jGoldLbl, NuiColor(220, 190, 80));

    // Action buttons
    json jTakeBtn = NuiButton(JsonString("Weź łup"));
    jTakeBtn = NuiId(jTakeBtn, GROB_BTN_TAKE);
    jTakeBtn = NuiEnabled(jTakeBtn, NuiBind(GROB_BIND_TAKE_ENA));
    jTakeBtn = NuiWidth(jTakeBtn, GetNuiScaleDimension(oPC, 150.0));
    jTakeBtn = NuiHeight(jTakeBtn, fBtnH);

    json jResealBtn = NuiButton(JsonString("Zapieczętuj grób"));
    jResealBtn = NuiId(jResealBtn, GROB_BTN_RESEAL);
    jResealBtn = NuiEnabled(jResealBtn, NuiBind(GROB_BIND_RESEAL_ENA));
    jResealBtn = NuiWidth(jResealBtn, GetNuiScaleDimension(oPC, 160.0));
    jResealBtn = NuiHeight(jResealBtn, fBtnH);

    json jBackBtn = NuiButton(JsonString("Zamknij"));
    jBackBtn = NuiId(jBackBtn, GROB_BTN_BACK);
    jBackBtn = NuiWidth(jBackBtn, GetNuiScaleDimension(oPC, 100.0));
    jBackBtn = NuiHeight(jBackBtn, fBtnH);

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, jTakeBtn);
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());
    jBtnRow = JsonArrayInsert(jBtnRow, jResealBtn);
    jBtnRow = JsonArrayInsert(jBtnRow, jBackBtn);

    // Assemble column
    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 8.0));
    jCol = JsonArrayInsert(jCol, jOutTitle);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 6.0));
    jCol = JsonArrayInsert(jCol, jOutTxt);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 8.0));
    jCol = JsonArrayInsert(jCol, jGoldLbl);
    jCol = JsonArrayInsert(jCol, NuiSpacer());
    jCol = JsonArrayInsert(jCol, NuiRow(jBtnRow));
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 8.0));

    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    json jMain = JsonArray();
    jMain = JsonArrayInsert(jMain, jSide);
    jMain = JsonArrayInsert(jMain, NuiWidth(NuiCol(jCol), fW));
    jMain = JsonArrayInsert(jMain, jSide);
    return NuiRow(jMain);
}

// ================================================================
// Window creation
// ================================================================

void GrobOpenWindow(object oPC, object oGrave)
{
    if(!GrobHasTools(oPC))
    {
        SendMessageToPC(oPC, "[Grób] Potrzebujesz Zestawu Złodzieja Grobów, by zbadać to miejsce.");
        return;
    }

    int nTier    = GrobGetTier(oGrave);
    string sUuid = GetObjectUUID(oGrave);
    string sEpi  = GrobGetEpitaph(oGrave);
    GrobEnsureGrave(sUuid, nTier, sEpi);

    SetLocalString(oPC, GROB_LVAR_GRAVE_UUID, sUuid);
    SetLocalInt(oPC,    GROB_LVAR_GRAVE_TIER, nTier);
    SetLocalString(oPC, GROB_LVAR_EPITAPH,    sEpi);
    SetLocalString(oPC, GROB_LVAR_LOOT_DESC,  "");
    SetLocalInt(oPC,    GROB_LVAR_LOOT_GOLD,  0);

    int nToken = NuiFindWindow(oPC, GROB_WINDOW);
    if(nToken != 0)
    {
        NuiSetGroupLayout(oPC, nToken, GROB_GRP_SWAP, BuildGrobInspectView(oPC));
        GrobFeedInspect(oPC, nToken, oGrave);
        return;
    }

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - GetNuiScaleDimension(oPC, GROB_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - GetNuiScaleDimension(oPC, GROB_H)) / 2.0;
    json jGeom = NuiRect(fCX, fCY, GetNuiScaleDimension(oPC, GROB_W), GetNuiScaleDimension(oPC, GROB_H));

    // Top bar: title + close
    float fBtnH = GetNuiScaleDimension(oPC, 32.0);
    json jTitleLbl = NuiLabel(JsonString("Inspekcja Grobu"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTitleLbl = NuiStyleForegroundColor(jTitleLbl, NuiColor(170, 140, 100));

    json jCloseBtn = NuiButton(JsonString("X"));
    jCloseBtn = NuiId(jCloseBtn, GROB_BTN_CLOSE);
    jCloseBtn = NuiWidth(jCloseBtn, GetNuiScaleDimension(oPC, 32.0));
    jCloseBtn = NuiHeight(jCloseBtn, fBtnH);

    json jTopRow = JsonArray();
    jTopRow = JsonArrayInsert(jTopRow, jTitleLbl);
    jTopRow = JsonArrayInsert(jTopRow, NuiSpacer());
    jTopRow = JsonArrayInsert(jTopRow, jCloseBtn);

    // Swap group (inspect / result)
    json jSwap = NuiGroup(BuildGrobInspectView(oPC), FALSE, NUI_SCROLLBARS_NONE);
    jSwap = NuiId(jSwap, GROB_GRP_SWAP);

    json jRootChildren = JsonArray();
    jRootChildren = JsonArrayInsert(jRootChildren, NuiRow(jTopRow));
    jRootChildren = JsonArrayInsert(jRootChildren, jSwap);
    json jRoot = NuiCol(jRootChildren);

    json jWin = NuiWindow(jRoot,
        JsonBool(FALSE),
        NuiBind(GROB_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE));

    nToken = NuiCreate(oPC, jWin, GROB_WINDOW, GROB_EV_SCRIPT);
    NuiSetBind(oPC, nToken, GROB_WIN_GEOM, jGeom);
    GrobFeedInspect(oPC, nToken, oGrave);
}

// ================================================================
// Feed functions
// ================================================================

void GrobFeedInspect(object oPC, int nToken, object oGrave)
{
    int    nTier    = GrobGetTier(oGrave);
    string sUuid    = GetObjectUUID(oGrave);
    string sEpi     = GrobGetEpitaph(oGrave);
    int    bRobbed  = GrobIsRobbed(sUuid);
    int    nDesecr  = GrobGetDesecration(GetObjectUUID(oPC));
    int    bCanRob  = !bRobbed && GrobHasTools(oPC);
    int    bCanResp = GrobCanPayRespects(GetObjectUUID(oPC), sUuid);

    NuiSetBind(oPC, nToken, GROB_BIND_EPITAPH,    JsonString(sEpi));
    NuiSetBind(oPC, nToken, GROB_BIND_TIER_LBL,   JsonString(GrobGetTierName(nTier)));
    NuiSetBind(oPC, nToken, GROB_BIND_TIER_COLOR,  GrobGetTierColor(nTier));
    NuiSetBind(oPC, nToken, GROB_BIND_AGE_LBL,    JsonString(GrobGetAgeEstimate(nTier)));

    int nRiskPct = GrobGetRiskPercent(nTier);
    NuiSetBind(oPC, nToken, GROB_BIND_RISK_VAL,   JsonFloat(IntToFloat(nRiskPct) / 100.0));
    NuiSetBind(oPC, nToken, GROB_BIND_RISK_LBL,   JsonString("Ryzyko: " + IntToString(nRiskPct) + "%"));

    float fDescrFrac = IntToFloat(nDesecr) / IntToFloat(GROB_DESECR_MAX);
    if(fDescrFrac > 1.0) fDescrFrac = 1.0;
    NuiSetBind(oPC, nToken, GROB_BIND_DESECR_VAL, JsonFloat(fDescrFrac));
    NuiSetBind(oPC, nToken, GROB_BIND_DESECR_LBL,
        JsonString("Zbezczeszczenie: " + IntToString(nDesecr) + "/" + IntToString(GROB_DESECR_MAX)));
    NuiSetBind(oPC, nToken, GROB_BIND_DESECR_TTL,
        JsonString(GrobGetDesecrationTitle(nDesecr)));

    string sRobLbl;
    if(bRobbed)       sRobLbl = "Już zbezczeszczony";
    else if(!GrobHasTools(oPC)) sRobLbl = "Brak narzędzi";
    else              sRobLbl = "Zbezcześć grób";

    NuiSetBind(oPC, nToken, GROB_BIND_ROB_LBL,   JsonString(sRobLbl));
    NuiSetBind(oPC, nToken, GROB_BIND_ROB_ENA,   JsonBool(bCanRob));
    NuiSetBind(oPC, nToken, GROB_BIND_RESP_ENA,  JsonBool(bCanResp && !bRobbed));
}

void GrobFeedResult(object oPC, int nToken, int bSuccess,
                    int bTrapped, int bCursed, string sLootDesc, int nGold)
{
    string sTitle;
    json   jColor;
    string sDesc = "";

    if(bSuccess && !bTrapped && !bCursed)
    {
        sTitle = "— Łup —";
        jColor = NuiColor(100, 220, 100);
        sDesc  = "Ostrożnie podnosisz wieko.\nW środku — cisza i kosztowności.";
    }
    else if(bTrapped && bCursed)
    {
        sTitle = "— Pułapka i Klątwa —";
        jColor = NuiColor(220, 60, 60);
        sDesc  = "Leci krew i ogarnia cię mroczna moc.\nWarto było?";
    }
    else if(bTrapped)
    {
        sTitle = "— Pułapka! —";
        jColor = NuiColor(220, 150, 60);
        sDesc  = "Coś śmignęło, coś pękło.\nBol — zapłaciłeś cenę ciekawości.";
    }
    else if(bCursed)
    {
        sTitle = "— Klątwa —";
        jColor = NuiColor(180, 80, 220);
        sDesc  = "Wiesz, kiedy przeniknęło.\nLodowate palce czegoś martwego na twoim karku.";
    }
    else
    {
        sTitle = "— Łup —";
        jColor = NuiColor(100, 220, 100);
        sDesc  = "Grób otwierasz bez niespodzianek.\nLos był dziś łaskawy — lub obojętny.";
    }

    NuiSetBind(oPC, nToken, GROB_BIND_OUT_LBL,   JsonString(sTitle));
    NuiSetBind(oPC, nToken, GROB_BIND_OUT_COLOR,  jColor);
    NuiSetBind(oPC, nToken, GROB_BIND_OUT_TXT,    JsonString(sDesc + "\n\n" + sLootDesc));
    NuiSetBind(oPC, nToken, GROB_BIND_GOLD_LBL,
        JsonString("Złoto: " + IntToString(nGold) + " szt."));
    NuiSetBind(oPC, nToken, GROB_BIND_TAKE_ENA,   JsonBool(nGold > 0));
    NuiSetBind(oPC, nToken, GROB_BIND_RESEAL_ENA, JsonBool(TRUE));
}

// ================================================================
// Action handlers
// ================================================================

void GrobDoRob(object oPC, int nToken)
{
    string sUuid  = GetLocalString(oPC, GROB_LVAR_GRAVE_UUID);
    int    nTier  = GetLocalInt(oPC, GROB_LVAR_GRAVE_TIER);

    if(GrobIsRobbed(sUuid))
    {
        SendMessageToPC(oPC, "[Grób] Ktoś już był tu przed tobą.");
        return;
    }
    if(!GrobHasTools(oPC))
    {
        SendMessageToPC(oPC, "[Grób] Brakuje ci narzędzi złodzieja grobów.");
        return;
    }

    int bTrapped = GrobRollTrap(oPC, nTier);
    int bCursed  = GrobRollCurse(oPC, nTier);
    int nGold    = GrobRollGold(nTier);
    string sDesc = GrobRollLootDesc(nTier, nGold);

    if(bTrapped) GrobApplyTrap(oPC, nTier);
    if(bCursed)  GrobApplyCurse(oPC, nTier);

    GrobMarkRobbed(sUuid, GetObjectUUID(oPC));

    int nDescrGain = GROB_DESECR_PER_ROB + nTier * 3;
    GrobChangeDesecration(GetObjectUUID(oPC), nDescrGain);

    string sZoneTag = GetTag(GetArea(oPC));
    GrobAddZoneDesecration(sZoneTag, 5 + nTier * 2);

    SetLocalString(oPC, GROB_LVAR_LOOT_DESC, sDesc);
    SetLocalInt(oPC,    GROB_LVAR_LOOT_GOLD, nGold);

    NuiSetGroupLayout(oPC, nToken, GROB_GRP_SWAP, BuildGrobResultView(oPC));
    GrobFeedResult(oPC, nToken, TRUE, bTrapped, bCursed, sDesc, nGold);

    GrobCheckDesecrationEffects(oPC);
}

void GrobDoRespect(object oPC, int nToken)
{
    string sUuid = GetLocalString(oPC, GROB_LVAR_GRAVE_UUID);

    if(!GrobCanPayRespects(GetObjectUUID(oPC), sUuid))
    {
        SendMessageToPC(oPC, "[Grób] Oddałeś już dziś szacunek temu miejscu.");
        return;
    }
    if(GROB_RESPECT_GOLD > 0 && GetGold(oPC) < GROB_RESPECT_GOLD)
    {
        SendMessageToPC(oPC, "[Grób] Nie stać cię na jałmużnę dla umarłego ("
            + IntToString(GROB_RESPECT_GOLD) + " zł).");
        return;
    }
    if(GROB_RESPECT_GOLD > 0)
        AssignCommand(oPC, TakeGoldFromCreature(GROB_RESPECT_GOLD, oPC, TRUE));

    GrobSetRespect(GetObjectUUID(oPC), sUuid);
    GrobChangeDesecration(GetObjectUUID(oPC), -GROB_DESECR_PER_RESPECT);

    SendMessageToPC(oPC, "[Grób] Stoisz przez chwilę w milczeniu. Mroczna pamięć blednie odrobinę.");
    FloatingTextStringOnCreature("Oddano szacunek.", oPC, FALSE);

    // Refresh inspect view binds in-place (no layout swap needed).
    int nDesecr = GrobGetDesecration(GetObjectUUID(oPC));
    float fFrac = IntToFloat(nDesecr) / IntToFloat(GROB_DESECR_MAX);
    if(fFrac > 1.0) fFrac = 1.0;
    NuiSetBind(oPC, nToken, GROB_BIND_DESECR_VAL,
        JsonFloat(fFrac));
    NuiSetBind(oPC, nToken, GROB_BIND_DESECR_LBL,
        JsonString("Zbezczeszczenie: " + IntToString(nDesecr) + "/" + IntToString(GROB_DESECR_MAX)));
    NuiSetBind(oPC, nToken, GROB_BIND_DESECR_TTL,
        JsonString(GrobGetDesecrationTitle(nDesecr)));
    NuiSetBind(oPC, nToken, GROB_BIND_RESP_ENA, JsonBool(FALSE));
}

void GrobDoTakeLoot(object oPC, int nToken)
{
    int nGold = GetLocalInt(oPC, GROB_LVAR_LOOT_GOLD);
    if(nGold > 0)
    {
        GiveGoldToCreature(oPC, nGold);
        SendMessageToPC(oPC, "[Grób] Otrzymujesz " + IntToString(nGold) + " sztuk złota.");
        SetLocalInt(oPC, GROB_LVAR_LOOT_GOLD, 0);
        NuiSetBind(oPC, nToken, GROB_BIND_TAKE_ENA, JsonBool(FALSE));
        NuiSetBind(oPC, nToken, GROB_BIND_GOLD_LBL, JsonString("Złoto: odebrano."));
    }
}

void GrobDoReseal(object oPC, int nToken)
{
    GrobChangeDesecration(GetObjectUUID(oPC), -GROB_DESECR_PER_RESEAL);
    NuiSetBind(oPC, nToken, GROB_BIND_RESEAL_ENA, JsonBool(FALSE));

    int nDesecr = GrobGetDesecration(GetObjectUUID(oPC));
    SendMessageToPC(oPC, "[Grób] Wkładasz kamień z powrotem. Drobna pokuta. (-"
        + IntToString(GROB_DESECR_PER_RESEAL) + " zbezczeszczenia)");

    NuiSetGroupLayout(oPC, nToken, GROB_GRP_SWAP, BuildGrobInspectView(oPC));

    // Repopulate inspect view from cached LVARs — no need to look up the grave object.
    int    nTierC   = GetLocalInt(oPC, GROB_LVAR_GRAVE_TIER);
    string sUuidC   = GetLocalString(oPC, GROB_LVAR_GRAVE_UUID);
    string sEpiC    = GetLocalString(oPC, GROB_LVAR_EPITAPH);
    int    nRiskPct = GrobGetRiskPercent(nTierC);
    float  fFrac    = IntToFloat(nDesecr) / IntToFloat(GROB_DESECR_MAX);
    if(fFrac > 1.0) fFrac = 1.0;

    NuiSetBind(oPC, nToken, GROB_BIND_EPITAPH,    JsonString(sEpiC));
    NuiSetBind(oPC, nToken, GROB_BIND_TIER_LBL,   JsonString(GrobGetTierName(nTierC)));
    NuiSetBind(oPC, nToken, GROB_BIND_TIER_COLOR,  GrobGetTierColor(nTierC));
    NuiSetBind(oPC, nToken, GROB_BIND_AGE_LBL,    JsonString(GrobGetAgeEstimate(nTierC)));
    NuiSetBind(oPC, nToken, GROB_BIND_RISK_VAL,   JsonFloat(IntToFloat(nRiskPct) / 100.0));
    NuiSetBind(oPC, nToken, GROB_BIND_RISK_LBL,   JsonString("Ryzyko: " + IntToString(nRiskPct) + "%"));
    NuiSetBind(oPC, nToken, GROB_BIND_DESECR_VAL, JsonFloat(fFrac));
    NuiSetBind(oPC, nToken, GROB_BIND_DESECR_LBL,
        JsonString("Zbezczeszczenie: " + IntToString(nDesecr) + "/" + IntToString(GROB_DESECR_MAX)));
    NuiSetBind(oPC, nToken, GROB_BIND_DESECR_TTL,
        JsonString(GrobGetDesecrationTitle(nDesecr)));
    NuiSetBind(oPC, nToken, GROB_BIND_ROB_LBL,   JsonString("Już zbezczeszczony"));
    NuiSetBind(oPC, nToken, GROB_BIND_ROB_ENA,   JsonBool(FALSE));
    NuiSetBind(oPC, nToken, GROB_BIND_RESP_ENA,
        JsonBool(GrobCanPayRespects(GetObjectUUID(oPC), sUuidC)));
}

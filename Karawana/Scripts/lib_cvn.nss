#include "lib_cvn_def"

// ----------------------------------------------------------------
// Rules
// ----------------------------------------------------------------

int CvnJI(json j, string sKey)
{
    return JsonGetInt(JsonObjectGet(j, sKey));
}

json CvnJS(json j, string sKey, int n)
{
    return JsonObjectSet(j, sKey, JsonInt(n));
}

int CvnClamp(int n, int nMin, int nMax)
{
    if(n < nMin) return nMin;
    if(n > nMax) return nMax;
    return n;
}

int CvnRank(object oPC)
{
    return CvnClamp(CvnGetPoints(oPC) / 4, 0, CVN_MAX_RANK);
}

string CvnRankName(int nRank)
{
    switch(nRank)
    {
        case 0: return "Obnośny handlarz";
        case 1: return "Woźnica";
        case 2: return "Kupiec cechowy";
        case 3: return "Starszy karawany";
        case 4: return "Mistrz szlaku";
        case 5: return "Pan Traktu";
    }
    return "?";
}

int CvnGuardCost(object oPC)
{
    return CVN_GUARD_PRICE * (100 - 5 * CvnRank(oPC)) / 100;
}

int CvnSlots(object oPC)
{
    return CVN_BASE_SLOTS + (CvnRank(oPC) >= 3 ? 1 : 0);
}

int CvnLegRisk(int nRoute, int nGuards)
{
    return CvnClamp(CvnRouteRisk(nRoute) - 7 * nGuards, 5, 95);
}

int CvnFightChance(int nEvent, int nRoute, int nGuards, int nPenalty)
{
    int nChance = 30 + 15 * nGuards + CvnEventFightMod(nEvent) - CvnRouteRisk(nRoute) / 4 - nPenalty;
    return CvnClamp(nChance, 8, 92);
}

int CvnTollFor(json jC)
{
    return 30 + CvnJI(jC, "invested") * 6 / 100;
}

// Each road has its own predators: the imperial highway is mostly men, the pass mostly the dead
int CvnPickEvent(int nRoute)
{
    int nRoll = Random(100);
    if(nRoute == 0)
        return nRoll < 50 ? 0 : 2;
    if(nRoute == 1)
        return nRoll < 34 ? 0 : (nRoll < 67 ? 1 : 3);
    return nRoll < 20 ? 0 : (nRoll < 55 ? 1 : 3);
}

json CvnLogAdd(json jC, string sLine)
{
    json jLog = JsonObjectGet(jC, "log");
    jLog = JsonArrayInsert(jLog, JsonString(sLine));
    while(JsonGetLength(jLog) > CVN_LOG_LINES)
        jLog = JsonArrayDel(jLog, 0);
    return JsonObjectSet(jC, "log", jLog);
}

json CvnApplyChoice(object oPC, json jC, int nChoice, int bAuto)
{
    int nEvent  = CvnJI(jC, "event");
    int nRoute  = CvnJI(jC, "route");
    int nGuards = CvnJI(jC, "guards");
    int nPct    = CvnJI(jC, "cargo_pct");
    int nLeg    = CvnJI(jC, "leg");
    int nLoss   = 0;
    string sLine = CvnEventName(nEvent) + ": ";

    if(nChoice == CVN_CHOICE_FIGHT)
    {
        int nChance = CvnFightChance(nEvent, nRoute, nGuards, bAuto ? 15 : 0);
        if(bAuto) sLine += "karawana, bez rozkazów, chwyciła za broń. ";
        if(Random(100) < nChance)
        {
            nLoss = Random(5);
            sLine += "napastnicy rozpierzchli się pod ostrzem straży.";
            CvnAddStanding(oPC, 1, 0);
        }
        else
        {
            nLoss = 20 + Random(21);
            sLine += "straż pękła, wozy splądrowano.";
            if(nGuards > 0 && Random(100) < 60)
            {
                nGuards--;
                sLine += " Jeden ze zbrojnych nie wstał z ziemi.";
            }
        }
    }
    else if(nChoice == CVN_CHOICE_BRIBE)
    {
        int nToll = CvnTollFor(jC);
        jC = CvnJS(jC, "tolls", CvnJI(jC, "tolls") + nToll);
        if(Random(100) < CvnEventBribeChance(nEvent))
            sLine += "okup przyjęto, droga wolna (" + IntToString(nToll) + " zł z zapłaty).";
        else
        {
            nLoss = 10 + Random(11);
            sLine += "okup przyjęto, lecz i tak wzięto co lepsze towary (" + IntToString(nToll) + " zł z zapłaty).";
        }
    }
    else
    {
        nLoss = CvnEventFleeLoss(nEvent);
        jC = CvnJS(jC, "delay", CvnJI(jC, "delay") + CVN_LEG_SECONDS / 2);
        sLine += "porzucono część wozów i zawrócono w bok; podróż się wydłuża.";
    }

    nPct = nPct - nLoss;
    if(nPct < 0) nPct = 0;
    nLeg++;

    jC = CvnJS(jC, "guards", nGuards);
    jC = CvnJS(jC, "cargo_pct", nPct);
    jC = CvnJS(jC, "leg", nLeg);
    jC = CvnJS(jC, "event", -1);
    jC = CvnJS(jC, "event_at", 0);
    if(nLeg >= CVN_LEG_COUNT)
        jC = CvnJS(jC, "state", CVN_STATE_ARRIVED);
    if(nLoss > 0)
        sLine += " Strata: " + IntToString(nLoss) + "% ładunku.";
    return CvnLogAdd(jC, sLine);
}

// Caravans move while the player is offline, so progress is replayed from timestamps
json CvnAdvance(object oPC, json jC)
{
    if(CvnJI(jC, "state") != CVN_STATE_TRAVEL) return jC;

    int nNow = CvnNow();
    while(CvnJI(jC, "state") == CVN_STATE_TRAVEL)
    {
        int nLeg   = CvnJI(jC, "leg");
        int nEvent = CvnJI(jC, "event");

        if(nEvent < 0)
        {
            int nDue = CvnJI(jC, "started") + CvnJI(jC, "delay") + (nLeg + 1) * CVN_LEG_SECONDS;
            if(nNow < nDue) break;

            if(Random(100) < CvnLegRisk(CvnJI(jC, "route"), CvnJI(jC, "guards")))
            {
                jC = CvnJS(jC, "event", CvnPickEvent(CvnJI(jC, "route")));
                jC = CvnJS(jC, "event_at", nDue);
            }
            else
            {
                nLeg++;
                jC = CvnJS(jC, "leg", nLeg);
                jC = CvnLogAdd(jC, "Etap " + IntToString(nLeg) + ": droga cicha, tylko wrony na drzewach.");
                if(nLeg >= CVN_LEG_COUNT)
                    jC = CvnJS(jC, "state", CVN_STATE_ARRIVED);
                continue;
            }
        }

        if(nNow - CvnJI(jC, "event_at") > CVN_GRACE_SECONDS)
            jC = CvnApplyChoice(oPC, jC, CVN_CHOICE_FIGHT, TRUE);
        else
            break;
    }

    CvnSaveCaravan(oPC, jC);
    return jC;
}

int CvnExpectedPayout(int nCargo, int nUnits, int nRoute, int nPct, int nTolls)
{
    int nValue = nUnits * CvnCargoPrice(nCargo) * CvnRouteMult(nRoute) / 100;
    nValue = nValue * CvnGetDemand(nCargo) / 100;
    nValue = nValue * nPct / 100 - nTolls;
    if(nValue < 0) nValue = 0;
    return nValue;
}

void CvnClaim(object oPC, json jC)
{
    int nCargo = CvnJI(jC, "cargo");
    int nUnits = CvnJI(jC, "units");
    int nPct   = CvnJI(jC, "cargo_pct");
    int nGold  = CvnExpectedPayout(nCargo, nUnits, CvnJI(jC, "route"), nPct, CvnJI(jC, "tolls"));

    if(nGold > 0) GiveGoldToCreature(oPC, nGold);

    // Flooding a market sours it for everyone who comes after
    CvnSetDemand(nCargo, CvnGetDemand(nCargo) - (nUnits + 1) / 2);

    int nPoints = 0;
    if(nPct >= 80) nPoints = 2;
    else if(nPct >= 50) nPoints = 1;
    else if(nPct < 20) nPoints = -1;
    CvnAddStanding(oPC, nPoints, nPct > 0 ? 1 : 0);
    CvnDeleteCaravan(oPC, CvnJI(jC, "id"));

    if(nGold > 0)
        SendMessageToPC(oPC, "[Karawana] Wozy zajeżdżają na dziedziniec. Faktor odlicza " + IntToString(nGold) + " zł.");
    else
        SendMessageToPC(oPC, "[Karawana] Dotarły tylko puste, połamane wozy. Faktor milcząco rozkłada ręce.");
}

// ----------------------------------------------------------------
// Presentation helpers
// ----------------------------------------------------------------

string CvnFmtTime(int nSeconds)
{
    if(nSeconds < 0) nSeconds = 0;
    int nMin = nSeconds / 60;
    int nSec = nSeconds % 60;
    return IntToString(nMin) + " min " + (nSec < 10 ? "0" : "") + IntToString(nSec) + " s";
}

string CvnStatusShort(json jC)
{
    if(CvnJI(jC, "state") == CVN_STATE_ARRIVED) return "u celu";
    if(CvnJI(jC, "event") >= 0) return "ZDARZENIE";
    return "etap " + IntToString(CvnJI(jC, "leg") + 1) + "/" + IntToString(CVN_LEG_COUNT);
}

string CvnRowLabel(json jC)
{
    return CvnCargoName(CvnJI(jC, "cargo")) + " x" + IntToString(CvnJI(jC, "units"))
        + "  |  " + CvnRouteName(CvnJI(jC, "route")) + "  |  " + CvnStatusShort(jC);
}

string CvnDetailText(json jC)
{
    int nNow = CvnNow();
    string s = CvnCargoName(CvnJI(jC, "cargo")) + " x" + IntToString(CvnJI(jC, "units"))
        + ", " + CvnRouteName(CvnJI(jC, "route")) + "\n"
        + "Straż: " + IntToString(CvnJI(jC, "guards")) + "   Ładunek: " + IntToString(CvnJI(jC, "cargo_pct")) + "%"
        + "   Okupy i cła: " + IntToString(CvnJI(jC, "tolls")) + " zł\n";

    if(CvnJI(jC, "state") == CVN_STATE_ARRIVED)
        s += "Wozy stoją na dziedzińcu. Zapłata: " + IntToString(CvnExpectedPayout(CvnJI(jC, "cargo"), CvnJI(jC, "units"),
            CvnJI(jC, "route"), CvnJI(jC, "cargo_pct"), CvnJI(jC, "tolls"))) + " zł.\n";
    else if(CvnJI(jC, "event") >= 0)
        s += "Karawana stoi na szlaku i czeka na rozkaz. Zostało: "
            + CvnFmtTime(CvnJI(jC, "event_at") + CVN_GRACE_SECONDS - nNow) + ".\n";
    else
        s += "Do końca etapu: " + CvnFmtTime(CvnJI(jC, "started") + CvnJI(jC, "delay")
            + (CvnJI(jC, "leg") + 1) * CVN_LEG_SECONDS - nNow) + ".\n";

    json jLog = JsonObjectGet(jC, "log");
    int i;
    for(i = 0; i < JsonGetLength(jLog); i++)
        s += "\n- " + JsonGetString(JsonArrayGet(jLog, i));
    return s;
}

string CvnMarketLine()
{
    string s = "Popyt: ";
    int i;
    for(i = 0; i < CVN_CARGO_TYPES; i++)
    {
        if(i > 0) s += "  |  ";
        s += CvnCargoName(i) + " " + IntToString(CvnGetDemand(i)) + "%";
    }
    return s;
}

json CvnButton(object oPC, json jLabel, string sId, float fWidth = 0.0)
{
    json j = NuiButton(jLabel);
    j = NuiId(j, sId);
    if(fWidth > 0.0) j = NuiWidth(j, GetNuiScaleDimension(oPC, fWidth));
    return NuiHeight(j, GetNuiScaleDimension(oPC, 30.0));
}

json CvnLabel(object oPC, json jText, float fWidth = 0.0, int nAlign = NUI_HALIGN_LEFT)
{
    json j = NuiLabel(jText, JsonInt(nAlign), JsonInt(NUI_VALIGN_MIDDLE));
    if(fWidth > 0.0) j = NuiWidth(j, GetNuiScaleDimension(oPC, fWidth));
    return NuiHeight(j, GetNuiScaleDimension(oPC, 28.0));
}

// ----------------------------------------------------------------
// Main view
// ----------------------------------------------------------------

json CvnBuildMainView(object oPC)
{
    json jTmpl = JsonArrayInsert(JsonArray(),
        NuiListTemplateCell(CvnButton(oPC, NuiBind(CVN_BIND_ROW_LBL), CVN_BTN_ROW), 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind(CVN_BIND_ROWCOUNT), GetNuiScaleDimension(oPC, 32.0));
    jList = NuiHeight(jList, GetNuiScaleDimension(oPC, 130.0));

    json jDetail = NuiGroup(NuiText(NuiBind(CVN_BIND_DETAIL), FALSE), TRUE, NUI_SCROLLBARS_AUTO);
    jDetail = NuiHeight(jDetail, GetNuiScaleDimension(oPC, 210.0));

    json jBtnNew = CvnButton(oPC, JsonString("Nowa wyprawa"), CVN_BTN_NEW, 160.0);
    jBtnNew = NuiEnabled(jBtnNew, NuiBind(CVN_BIND_NEW_ENA));
    json jBtnAct = CvnButton(oPC, NuiBind(CVN_BIND_ACT_LBL), CVN_BTN_ACTION, 240.0);
    jBtnAct = NuiEnabled(jBtnAct, NuiBind(CVN_BIND_ACT_ENA));

    json jBot = JsonArray();
    jBot = JsonArrayInsert(jBot, jBtnNew);
    jBot = JsonArrayInsert(jBot, NuiSpacer());
    jBot = JsonArrayInsert(jBot, jBtnAct);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiRow(JsonArrayInsert(JsonArray(), CvnLabel(oPC, NuiBind(CVN_BIND_RANK)))));
    jCol = JsonArrayInsert(jCol, NuiRow(JsonArrayInsert(JsonArray(), CvnLabel(oPC, NuiBind(CVN_BIND_MARKET)))));
    jCol = JsonArrayInsert(jCol, jList);
    jCol = JsonArrayInsert(jCol, jDetail);
    jCol = JsonArrayInsert(jCol, NuiRow(jBot));
    return NuiCol(jCol);
}

void CvnFeedMain(object oPC, int nToken)
{
    CvnDriftMarket();

    json jIds  = CvnListCaravanIds(oPC);
    json jRows = JsonArray();
    json jKept = JsonArray();
    int nSel   = GetLocalInt(oPC, CVN_LVAR_SEL);
    json jSelC = JsonNull();

    int i;
    for(i = 0; i < JsonGetLength(jIds); i++)
    {
        int nId = JsonGetInt(JsonArrayGet(jIds, i));
        json jC = CvnAdvance(oPC, CvnLoadCaravan(oPC, nId));
        jKept = JsonArrayInsert(jKept, JsonInt(nId));
        jRows = JsonArrayInsert(jRows, JsonString(CvnRowLabel(jC)));
        if(nId == nSel) jSelC = jC;
    }
    SetLocalJson(oPC, CVN_LVAR_IDS, jKept);

    int nRank = CvnRank(oPC);
    NuiSetBind(oPC, nToken, CVN_BIND_RANK, JsonString("Ranga kupiecka: " + CvnRankName(nRank)
        + "  |  Dostarczone karawany: " + IntToString(CvnGetDelivered(oPC))
        + "  |  Zniżka na straż: " + IntToString(nRank * 5) + "%"));
    NuiSetBind(oPC, nToken, CVN_BIND_MARKET, JsonString(CvnMarketLine()));
    NuiSetBind(oPC, nToken, CVN_BIND_ROW_LBL, jRows);
    NuiSetBind(oPC, nToken, CVN_BIND_ROWCOUNT, JsonInt(JsonGetLength(jRows)));
    NuiSetBind(oPC, nToken, CVN_BIND_NEW_ENA, JsonBool(JsonGetLength(jKept) < CvnSlots(oPC)));

    if(JsonGetType(jSelC) == JSON_TYPE_NULL)
    {
        SetLocalInt(oPC, CVN_LVAR_SEL, 0);
        NuiSetBind(oPC, nToken, CVN_BIND_DETAIL, JsonString(
            "Kantor pachnie dymem łojowych świec i mokrą wełną. Za ladą faktor liczy cudze nadzieje na palcach.\n\n"
            + "Wybierz karawanę z listy albo zbierz nową wyprawę. Wozy jadą także wtedy, gdy ciebie nie ma w grodzie."));
        NuiSetBind(oPC, nToken, CVN_BIND_ACT_LBL, JsonString("Wybierz karawanę"));
        NuiSetBind(oPC, nToken, CVN_BIND_ACT_ENA, JsonBool(FALSE));
        return;
    }

    NuiSetBind(oPC, nToken, CVN_BIND_DETAIL, JsonString(CvnDetailText(jSelC)));
    if(CvnJI(jSelC, "state") == CVN_STATE_ARRIVED)
    {
        NuiSetBind(oPC, nToken, CVN_BIND_ACT_LBL, JsonString("Odbierz zapłatę"));
        NuiSetBind(oPC, nToken, CVN_BIND_ACT_ENA, JsonBool(TRUE));
    }
    else if(CvnJI(jSelC, "event") >= 0)
    {
        NuiSetBind(oPC, nToken, CVN_BIND_ACT_LBL, JsonString("Wydaj rozkaz karawanie"));
        NuiSetBind(oPC, nToken, CVN_BIND_ACT_ENA, JsonBool(TRUE));
    }
    else
    {
        NuiSetBind(oPC, nToken, CVN_BIND_ACT_LBL, JsonString("W drodze..."));
        NuiSetBind(oPC, nToken, CVN_BIND_ACT_ENA, JsonBool(FALSE));
    }
}

void CvnShowMain(object oPC, int nToken)
{
    NuiSetGroupLayout(oPC, nToken, CVN_GRP_SWAP, CvnBuildMainView(oPC));
    CvnFeedMain(oPC, nToken);
}

// ----------------------------------------------------------------
// Dispatch view
// ----------------------------------------------------------------

json CvnBuildDispatchView(object oPC)
{
    json jCargo = JsonArray();
    int i;
    for(i = 0; i < CVN_CARGO_TYPES; i++)
        jCargo = JsonArrayInsert(jCargo, CvnButton(oPC, NuiBind(CVN_BIND_CARGO_LBL + IntToString(i)), CVN_BTN_CARGO + IntToString(i)));

    json jRoute = JsonArray();
    for(i = 0; i < 3; i++)
        jRoute = JsonArrayInsert(jRoute, CvnButton(oPC, NuiBind(CVN_BIND_ROUTE_LBL + IntToString(i)), CVN_BTN_ROUTE + IntToString(i)));

    json jQty = JsonArray();
    jQty = JsonArrayInsert(jQty, CvnLabel(oPC, JsonString("Ilość wozów:"), 110.0));
    jQty = JsonArrayInsert(jQty, CvnButton(oPC, JsonString("-"), CVN_BTN_UNITS_DEC, 36.0));
    jQty = JsonArrayInsert(jQty, CvnLabel(oPC, NuiBind(CVN_BIND_UNITS_LBL), 50.0, NUI_HALIGN_CENTER));
    jQty = JsonArrayInsert(jQty, CvnButton(oPC, JsonString("+"), CVN_BTN_UNITS_INC, 36.0));
    jQty = JsonArrayInsert(jQty, NuiSpacer());
    jQty = JsonArrayInsert(jQty, CvnLabel(oPC, JsonString("Najemna straż:"), 120.0));
    jQty = JsonArrayInsert(jQty, CvnButton(oPC, JsonString("-"), CVN_BTN_GUARD_DEC, 36.0));
    jQty = JsonArrayInsert(jQty, CvnLabel(oPC, NuiBind(CVN_BIND_GUARD_LBL), 50.0, NUI_HALIGN_CENTER));
    jQty = JsonArrayInsert(jQty, CvnButton(oPC, JsonString("+"), CVN_BTN_GUARD_INC, 36.0));

    json jSummary = NuiGroup(NuiText(NuiBind(CVN_BIND_SUMMARY), FALSE), TRUE, NUI_SCROLLBARS_AUTO);
    jSummary = NuiHeight(jSummary, GetNuiScaleDimension(oPC, 150.0));

    json jSend = CvnButton(oPC, JsonString("Wyślij karawanę"), CVN_BTN_SEND, 200.0);
    jSend = NuiEnabled(jSend, NuiBind(CVN_BIND_SEND_ENA));
    json jBot = JsonArray();
    jBot = JsonArrayInsert(jBot, CvnButton(oPC, JsonString("Wróć"), CVN_BTN_BACK, 120.0));
    jBot = JsonArrayInsert(jBot, NuiSpacer());
    jBot = JsonArrayInsert(jBot, jSend);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiRow(JsonArrayInsert(JsonArray(), CvnLabel(oPC, JsonString("Ładunek (kupowany z własnej sakwy):")))));
    jCol = JsonArrayInsert(jCol, NuiRow(jCargo));
    jCol = JsonArrayInsert(jCol, NuiRow(JsonArrayInsert(JsonArray(), CvnLabel(oPC, JsonString("Szlak:")))));
    jCol = JsonArrayInsert(jCol, NuiRow(jRoute));
    jCol = JsonArrayInsert(jCol, NuiRow(jQty));
    jCol = JsonArrayInsert(jCol, jSummary);
    jCol = JsonArrayInsert(jCol, NuiRow(jBot));
    return NuiCol(jCol);
}

int CvnDispatchCost(object oPC, int nCargo, int nUnits, int nGuards)
{
    return nUnits * CvnCargoPrice(nCargo) + nGuards * CvnGuardCost(oPC);
}

void CvnFeedDispatch(object oPC, int nToken)
{
    int nCargo  = GetLocalInt(oPC, CVN_LVAR_CARGO);
    int nRoute  = GetLocalInt(oPC, CVN_LVAR_ROUTE);
    int nUnits  = GetLocalInt(oPC, CVN_LVAR_UNITS);
    int nGuards = GetLocalInt(oPC, CVN_LVAR_GUARDS);

    int i;
    for(i = 0; i < CVN_CARGO_TYPES; i++)
    {
        string sMark = (i == nCargo) ? "» " : "";
        NuiSetBind(oPC, nToken, CVN_BIND_CARGO_LBL + IntToString(i), JsonString(sMark + CvnCargoName(i)
            + " (" + IntToString(CvnCargoPrice(i)) + " zł/wóz)"));
    }
    for(i = 0; i < 3; i++)
    {
        string sMark = (i == nRoute) ? "» " : "";
        NuiSetBind(oPC, nToken, CVN_BIND_ROUTE_LBL + IntToString(i), JsonString(sMark + CvnRouteName(i)));
    }
    NuiSetBind(oPC, nToken, CVN_BIND_UNITS_LBL, JsonString(IntToString(nUnits)));
    NuiSetBind(oPC, nToken, CVN_BIND_GUARD_LBL, JsonString(IntToString(nGuards)));

    int nCost    = CvnDispatchCost(oPC, nCargo, nUnits, nGuards);
    int nPayout  = CvnExpectedPayout(nCargo, nUnits, nRoute, 100, 0);
    int nRisk    = CvnLegRisk(nRoute, nGuards);
    int nTotalMin = CVN_LEG_COUNT * CVN_LEG_SECONDS / 60;

    string sText = "Koszt: ładunek " + IntToString(nUnits * CvnCargoPrice(nCargo)) + " zł + straż "
        + IntToString(nGuards * CvnGuardCost(oPC)) + " zł = " + IntToString(nCost) + " zł (masz " + IntToString(GetGold(oPC)) + ").\n"
        + "Ryzyko zdarzenia na każdym z " + IntToString(CVN_LEG_COUNT) + " etapów: " + IntToString(nRisk) + "%.\n"
        + "Zapłata przy nietkniętym ładunku i obecnym popycie (" + IntToString(CvnGetDemand(nCargo)) + "%): " + IntToString(nPayout) + " zł.\n"
        + "Podróż trwa około " + IntToString(nTotalMin) + " min, także gdy wylogujesz postać.\n\n";

    switch(nRoute)
    {
        case 0: sText += "Trakt Cesarski: bity gościniec, strażnice co parę mil. Zysk skromny, ale bezpieczny."; break;
        case 1: sText += "Szlak Bagienny: skrót przez mokradła. Zbóje, wilki i coś, co woła z trzcin."; break;
        case 2: sText += "Przełęcz Kości: najkrótsza droga i najlepsza cena. Mówią, że kości na poboczu są świeższe niż trzeba."; break;
    }
    NuiSetBind(oPC, nToken, CVN_BIND_SUMMARY, JsonString(sText));
    NuiSetBind(oPC, nToken, CVN_BIND_SEND_ENA, JsonBool(GetGold(oPC) >= nCost && nUnits > 0));
}

void CvnShowDispatch(object oPC, int nToken)
{
    SetLocalInt(oPC, CVN_LVAR_CARGO, 0);
    SetLocalInt(oPC, CVN_LVAR_ROUTE, 0);
    SetLocalInt(oPC, CVN_LVAR_UNITS, 5);
    SetLocalInt(oPC, CVN_LVAR_GUARDS, 1);
    NuiSetGroupLayout(oPC, nToken, CVN_GRP_SWAP, CvnBuildDispatchView(oPC));
    CvnFeedDispatch(oPC, nToken);
}

void CvnSend(object oPC, int nToken)
{
    int nCargo  = GetLocalInt(oPC, CVN_LVAR_CARGO);
    int nRoute  = GetLocalInt(oPC, CVN_LVAR_ROUTE);
    int nUnits  = GetLocalInt(oPC, CVN_LVAR_UNITS);
    int nGuards = GetLocalInt(oPC, CVN_LVAR_GUARDS);
    int nCost   = CvnDispatchCost(oPC, nCargo, nUnits, nGuards);

    if(CvnCountActive(oPC) >= CvnSlots(oPC))
    {
        SendMessageToPC(oPC, "[Karawana] Faktor kręci głową: nie stać cię na utrzymanie kolejnych wozów.");
        return;
    }
    if(GetGold(oPC) < nCost)
    {
        SendMessageToPC(oPC, "[Karawana] Sakwa za lekka na taką wyprawę.");
        return;
    }

    AssignCommand(oPC, TakeGoldFromCreature(nCost, oPC, TRUE));
    CvnInsertCaravan(oPC, nCargo, nUnits, nRoute, nGuards, nCost);
    SendMessageToPC(oPC, "[Karawana] Wozy wytoczyły się za bramę. Niech bogowie mają je w pieczy.");
    CvnShowMain(oPC, nToken);
}

// ----------------------------------------------------------------
// Event view
// ----------------------------------------------------------------

json CvnBuildEventView(object oPC)
{
    json jText = NuiGroup(NuiText(NuiBind(CVN_BIND_EV_TEXT), FALSE), TRUE, NUI_SCROLLBARS_AUTO);
    jText = NuiHeight(jText, GetNuiScaleDimension(oPC, 170.0));

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jText);
    jCol = JsonArrayInsert(jCol, NuiRow(JsonArrayInsert(JsonArray(), CvnLabel(oPC, NuiBind(CVN_BIND_EV_TIMER)))));
    int i;
    for(i = 0; i < 3; i++)
        jCol = JsonArrayInsert(jCol, NuiRow(JsonArrayInsert(JsonArray(),
            CvnButton(oPC, NuiBind(CVN_BIND_EV_OPT + IntToString(i)), CVN_BTN_OPT + IntToString(i)))));

    json jBot = JsonArray();
    jBot = JsonArrayInsert(jBot, CvnButton(oPC, JsonString("Wróć"), CVN_BTN_BACK, 120.0));
    jBot = JsonArrayInsert(jBot, NuiSpacer());
    jCol = JsonArrayInsert(jCol, NuiRow(jBot));
    return NuiCol(jCol);
}

void CvnShowEvent(object oPC, int nToken, int nId)
{
    json jC = CvnLoadCaravan(oPC, nId);
    if(JsonGetType(jC) == JSON_TYPE_NULL || CvnJI(jC, "event") < 0)
    {
        CvnShowMain(oPC, nToken);
        return;
    }

    SetLocalInt(oPC, CVN_LVAR_EVENT_ID, nId);
    NuiSetGroupLayout(oPC, nToken, CVN_GRP_SWAP, CvnBuildEventView(oPC));

    int nEvent = CvnJI(jC, "event");
    int nChance = CvnFightChance(nEvent, CvnJI(jC, "route"), CvnJI(jC, "guards"), 0);
    NuiSetBind(oPC, nToken, CVN_BIND_EV_TEXT, JsonString(CvnEventName(nEvent) + "\n\n" + CvnEventText(nEvent)
        + "\n\nStraż: " + IntToString(CvnJI(jC, "guards")) + "   Ładunek: " + IntToString(CvnJI(jC, "cargo_pct")) + "%"));
    NuiSetBind(oPC, nToken, CVN_BIND_EV_TIMER, JsonString("Czas na decyzję: "
        + CvnFmtTime(CvnJI(jC, "event_at") + CVN_GRACE_SECONDS - CvnNow()) + " (potem karawana walczy na ślepo)"));
    NuiSetBind(oPC, nToken, CVN_BIND_EV_OPT + "0", JsonString("Walcz (szansa " + IntToString(nChance) + "%, porażka: 20-40% ładunku)"));
    NuiSetBind(oPC, nToken, CVN_BIND_EV_OPT + "1", JsonString(CvnBribeLabel(nEvent) + " (" + IntToString(CvnTollFor(jC))
        + " zł z zapłaty, szansa " + IntToString(CvnEventBribeChance(nEvent)) + "%)"));
    NuiSetBind(oPC, nToken, CVN_BIND_EV_OPT + "2", JsonString("Uciekaj w bok (pewna strata " + IntToString(CvnEventFleeLoss(nEvent))
        + "% ładunku, dłuższa droga)"));
}

// ----------------------------------------------------------------
// Window
// ----------------------------------------------------------------

void CreateCvnWindow(object oPC)
{
    if(NuiFindWindow(oPC, CVN_WINDOW) != 0)
    {
        CvnShowMain(oPC, NuiFindWindow(oPC, CVN_WINDOW));
        return;
    }

    float fW = GetNuiScaleDimension(oPC, CVN_W);
    float fH = GetNuiScaleDimension(oPC, CVN_H);
    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - fW) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - fH) / 2.0;

    json jSwap = NuiGroup(CvnBuildMainView(oPC), FALSE, NUI_SCROLLBARS_NONE);
    jSwap = NuiId(jSwap, CVN_GRP_SWAP);

    json jWin = NuiWindow(
        NuiCol(JsonArrayInsert(JsonArray(), jSwap)),
        JsonString("Kantor Karawan"),
        NuiBind(CVN_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE),
        JsonBool(TRUE));

    int nToken = NuiCreate(oPC, jWin, CVN_WINDOW, CVN_EV_SCRIPT);
    NuiSetBind(oPC, nToken, CVN_WIN_GEOM, NuiRect(fCX, fCY, fW, fH));
    CvnFeedMain(oPC, nToken);
}

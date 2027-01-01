#include "sql_rum"

void OpenRumorWindow(object oPC);
void RumRefresh(object oPC, int nToken);

// ----------------------------------------------------------------
// Grades, standing tiers
// ----------------------------------------------------------------

string RumGradeName(int nGrade)
{
    switch(nGrade)
    {
        case 1: return "Zasłyszane";
        case 2: return "Poświadczone";
        case 3: return "Z pierwszej ręki";
        case 4: return "Z ust Powiernika";
    }
    return "Nieznane";
}

int RumGradeBasePrice(int nGrade)
{
    switch(nGrade)
    {
        case 1: return 60;
        case 2: return 160;
        case 3: return 380;
        case 4: return 900;
    }
    return 60;
}

int RumGradeTruthChance(int nGrade)
{
    switch(nGrade)
    {
        case 1: return 55;
        case 2: return 75;
        case 3: return 90;
        case 4: return 96;
    }
    return 50;
}

int RumGetTier(int nStanding)
{
    if(nStanding >= 15) return 3;
    if(nStanding >= 8)  return 2;
    if(nStanding >= 3)  return 1;
    return 0;
}

string RumTierName(int nTier)
{
    switch(nTier)
    {
        case 1: return "Znajomy";
        case 2: return "Zaufany";
        case 3: return "Powiernik";
    }
    return "Obcy";
}

int RumTierDiscountPct(int nTier)
{
    return nTier * 10;
}

int RumMaxGradeForTier(int nTier)
{
    if(nTier >= 2) return 4;
    return 3;
}

int RumPriceFor(object oPC, int nGrade)
{
    int nTier = RumGetTier(RumGetStanding(oPC));
    int nPrice = RumGradeBasePrice(nGrade) * (100 - RumTierDiscountPct(nTier)) / 100;
    if(nPrice < 1) nPrice = 1;
    return nPrice;
}

// ----------------------------------------------------------------
// Small helpers
// ----------------------------------------------------------------

string RumSubst(string sText, string sKey, string sValue)
{
    int nPos = FindSubString(sText, sKey);
    if(nPos < 0) return sText;
    int nRest = GetStringLength(sText) - nPos - GetStringLength(sKey);
    return GetStringLeft(sText, nPos) + sValue + GetStringRight(sText, nRest);
}

string RumTrim(string sText, int nMax)
{
    if(GetStringLength(sText) <= nMax) return sText;
    return GetStringLeft(sText, nMax - 3) + "...";
}

int RumNow()
{
    sqlquery q = SqlPrepareQueryCampaign(RUM_DB, "SELECT strftime('%s','now')");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

string RumHoursLeft(int nExpiresAt)
{
    int nHours = (nExpiresAt - RumNow()) / 3600;
    if(nHours < 1) return "mniej niż godzinę";
    return IntToString(nHours) + " godz.";
}

// ----------------------------------------------------------------
// Rumor generation
// ----------------------------------------------------------------

string RumTaleTemplate(int nIdx)
{
    switch(nIdx)
    {
        case 0: return "Szepczą, że w {A} pod popękaną płytą ktoś ukrył sakwę ze srebrem i uciekł, nim ktokolwiek zauważył.";
        case 1: return "Wędrowny kocioł powiada, że w {A} o zmierzchu krąży bezgłowy rycerz. Strzeże kufra, którego nikt nie odważył się otworzyć.";
        case 2: return "Stary szabrownik przysiągł na swoje obcięte ucho, że w {A} zostawił rannego kompana razem z jego łupem.";
        case 3: return "Mówią, że w {A} mnisi pogrzebali coś, czego nie chcieli oddać inkwizycji. Coś, co brzęczy.";
        case 4: return "Karczmarka twierdzi, że w {A} wilki omijają pewne miejsce szerokim łukiem. A tam, gdzie boją się wilki, zwykle leży złoto.";
        case 5: return "Skazaniec pod szubienicą wykrzyczał, że jego część łupu gnije w {A}, pod martwym drzewem.";
        case 6: return "Krążą słuchy, że w {A} zmarły kupiec wciąż pilnuje swojej sakwy i nie wpuszcza nikogo.";
    }
    return "Pijany najemnik bełkotał, że w {A} polegli jego druhowie, a nikt nie zebrał ich mieszków.";
}

void RumGenerateOne()
{
    json jArea = RumPickRandomArea();
    if(JsonGetType(jArea) == JSON_TYPE_NULL) return;

    int nRoll = Random(100);
    int nGrade = 1;
    if(nRoll >= 93)      nGrade = 4;
    else if(nRoll >= 75) nGrade = 3;
    else if(nRoll >= 45) nGrade = 2;

    int bTrue = Random(100) < RumGradeTruthChance(nGrade);
    string sName = JsonGetString(JsonObjectGet(jArea, "name"));
    string sBody = RumSubst(RumTaleTemplate(Random(8)), "{A}", sName);

    RumAddRumor(RUM_KIND_TALE, JsonGetString(JsonObjectGet(jArea, "tag")), sName, sBody, nGrade, bTrue);
}

void RumRecordDeath(object oVictim)
{
    object oArea = GetArea(oVictim);
    if(!GetIsObjectValid(oArea) || GetLocalInt(oArea, RUM_LVAR_NO_AREA)) return;

    string sName = GetName(oArea);
    string sBody = RumSubst(RumSubst("Posłaniec niósł wieść, że w {A} padł {N}, a jego sakwa została tam, gdzie upadł.", "{A}", sName), "{N}", GetName(oVictim));
    RumAddRumor(RUM_KIND_DEATH, GetTag(oArea), sName, sBody, 3, TRUE);
}

void RumTick()
{
    RumExpireOld();

    int nMissing = RUM_MAX_OPEN - RumCountOpen();
    int nToMake = 1 + Random(2);
    if(nToMake > nMissing) nToMake = nMissing;

    int i;
    for(i = 0; i < nToMake; i++)
        RumGenerateOne();

    DelayCommand(RUM_TICK_SECONDS, RumTick());
}

// ----------------------------------------------------------------
// Game logic
// ----------------------------------------------------------------

void RumBuy(object oPC, int nToken, int nRumorId)
{
    json jRumor = RumGetRumor(nRumorId);
    if(JsonGetType(jRumor) == JSON_TYPE_NULL)
    {
        SendMessageToPC(oPC, "[Szept Karczmy] Ta plotka zdążyła już zwietrzeć.");
        RumRefresh(oPC, nToken);
        return;
    }
    if(RumLedgerHas(oPC, nRumorId))
    {
        SendMessageToPC(oPC, "[Szept Karczmy] Tę wieść już nosisz w swojej teczce.");
        return;
    }
    if(RumLedgerCountHeld(oPC) >= RUM_MAX_HELD)
    {
        SendMessageToPC(oPC, "[Szept Karczmy] Informator kręci głową: „Za dużo tropów naraz, nie ubędzie ci dnia, by je sprawdzić.”");
        return;
    }

    int nGrade = JsonGetInt(JsonObjectGet(jRumor, "grade"));
    int nPrice = RumPriceFor(oPC, nGrade);
    if(GetGold(oPC) < nPrice)
    {
        SendMessageToPC(oPC, "[Szept Karczmy] „Wieści kosztują, przyjacielu. Wróć z pełniejszą sakwą.”");
        return;
    }

    TakeGoldFromCreature(nPrice, oPC, TRUE);
    int nReward = RumGradeBasePrice(nGrade) * RUM_REWARD_PCT / 100;
    RumLedgerAdd(oPC, jRumor, nPrice, nReward);

    SendMessageToPC(oPC, "[Szept Karczmy] Informator szepcze ci do ucha i chowa monety pod stołem.");
    SetLocalInt(oPC, RUM_LVAR_SEL_OFFER, 0);
    RumRefresh(oPC, nToken);
}

void RumResolveEntry(object oPC, json jEntry)
{
    int nId     = JsonGetInt(JsonObjectGet(jEntry, "id"));
    int nReward = JsonGetInt(JsonObjectGet(jEntry, "reward"));
    string sName = JsonGetString(JsonObjectGet(jEntry, "area_name"));

    if(JsonGetInt(JsonObjectGet(jEntry, "is_true")))
    {
        RumLedgerSetState(oPC, nId, RUM_STATE_CONFIRMED);
        GiveGoldToCreature(oPC, nReward);
        GiveXPToCreature(oPC, nReward / 2);
        FloatingTextStringOnCreature("Plotka okazała się prawdziwa. W mroku błyszczy cudza sakwa.", oPC, FALSE);
        SendMessageToPC(oPC, "[Szept Karczmy] " + sName + ": znajdujesz to, o czym szeptano. (+" + IntToString(nReward) + " zł). Zamelduj o tym informatorowi.");
    }
    else
    {
        RumLedgerSetState(oPC, nId, RUM_STATE_REFUTED);
        FloatingTextStringOnCreature("Nic tu nie ma. Plotka była zwykłym kłamstwem.", oPC, FALSE);
        SendMessageToPC(oPC, "[Szept Karczmy] " + sName + ": pusto, tylko wiatr i kurz. Informator powinien o tym usłyszeć.");
    }
}

void RumOnAreaEnter(object oPC, object oArea)
{
    RumCreatePlayerTables(oPC);
    RumLedgerFadeExpired(oPC);

    if(GetLocalInt(oArea, RUM_LVAR_NO_AREA)) return;

    string sTag = GetTag(oArea);
    RumRegisterArea(sTag, GetName(oArea));

    json jHeld = RumLedgerGetHeldForArea(oPC, sTag);
    int nCount = JsonGetLength(jHeld);
    int i;
    for(i = 0; i < nCount; i++)
        RumResolveEntry(oPC, JsonArrayGet(jHeld, i));

    if(nCount > 0)
    {
        int nToken = NuiFindWindow(oPC, RUM_WINDOW);
        if(nToken != 0) RumRefresh(oPC, nToken);
    }
}

void RumReport(object oPC, int nToken, int nRumorId)
{
    json jEntry = RumLedgerGet(oPC, nRumorId);
    if(JsonGetType(jEntry) == JSON_TYPE_NULL) return;

    int nState = JsonGetInt(JsonObjectGet(jEntry, "state"));
    int nPrice = JsonGetInt(JsonObjectGet(jEntry, "price"));

    if(nState == RUM_STATE_CONFIRMED)
    {
        int nBonus = nPrice * RUM_REPORT_BONUS_PCT / 100;
        GiveGoldToCreature(oPC, nBonus);
        SendMessageToPC(oPC, "[Szept Karczmy] „Więc to prawda. Dobrze mieć kogoś, kto sprawdza.” Informator dokłada ci " + IntToString(nBonus) + " zł.");
    }
    else if(nState == RUM_STATE_REFUTED)
    {
        int nRefund = nPrice * RUM_REFUND_PCT / 100;
        GiveGoldToCreature(oPC, nRefund);
        SendMessageToPC(oPC, "[Szept Karczmy] „Kłamca albo głupiec, ktoś mnie oszukał. Oddaję ci " + IntToString(nRefund) + " zł i zapamiętam twoją rzetelność.”");
    }
    else
        return;

    RumAddStanding(oPC, 1);
    RumLedgerSetState(oPC, nRumorId, RUM_STATE_REPORTED);

    int nTier = RumGetTier(RumGetStanding(oPC));
    if(RumGetTier(RumGetStanding(oPC) - 1) < nTier)
        SendMessageToPC(oPC, "[Szept Karczmy] Informator patrzy na ciebie inaczej. Jesteś teraz: " + RumTierName(nTier) + ".");

    SetLocalInt(oPC, RUM_LVAR_SEL_LEDGER, 0);
    RumRefresh(oPC, nToken);
}

// ----------------------------------------------------------------
// UI
// ----------------------------------------------------------------

json RumBuildListCell(object oPC, string sTextBind, string sSideBind, string sColorBind, string sEncBind, string sRowId, float fSideW)
{
    json jText = NuiLabel(NuiBind(sTextBind), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jText = NuiStyleForegroundColor(jText, NuiBind(sColorBind));

    json jSide = NuiLabel(NuiBind(sSideBind), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jSide = NuiWidth(jSide, GetNuiScaleDimension(oPC, fSideW));
    jSide = NuiStyleForegroundColor(jSide, NuiBind(sColorBind));

    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, jText);
    jRow = JsonArrayInsert(jRow, jSide);

    json jCell = NuiGroup(NuiRow(jRow), TRUE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, sRowId);
    return NuiEncouraged(jCell, NuiBind(sEncBind));
}

json RumBuildList(object oPC, json jCell, string sCountBind)
{
    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind(sCountBind), GetNuiScaleDimension(oPC, 30.0));
    return NuiHeight(jList, GetNuiScaleDimension(oPC, 250.0));
}

json RumBuildSectionLabel(object oPC, string sText)
{
    json jLbl = NuiLabel(JsonString(sText), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jLbl = NuiStyleForegroundColor(jLbl, GetNuiColorNwnGold());
    return NuiHeight(jLbl, GetNuiScaleDimension(oPC, 26.0));
}

json RumBuildButton(object oPC, json jLabel, string sId, string sEnaBind, float fW)
{
    json jBtn = NuiButton(jLabel);
    jBtn = NuiId(jBtn, sId);
    if(sEnaBind != "") jBtn = NuiEnabled(jBtn, NuiBind(sEnaBind));
    jBtn = NuiWidth(jBtn, GetNuiScaleDimension(oPC, fW));
    return NuiHeight(jBtn, GetNuiScaleDimension(oPC, 32.0));
}

json RumBuildLayout(object oPC)
{
    json jTitle = NuiLabel(NuiBind(RUM_BIND_TITLE), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiStyleForegroundColor(jTitle, GetNuiColorNwnGold());

    json jStanding = NuiLabel(NuiBind(RUM_BIND_STANDING), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jStanding = NuiWidth(jStanding, GetNuiScaleDimension(oPC, 300.0));
    json jGold = NuiLabel(NuiBind(RUM_BIND_GOLD), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jGold = NuiWidth(jGold, GetNuiScaleDimension(oPC, 140.0));

    json jHead = JsonArray();
    jHead = JsonArrayInsert(jHead, jTitle);
    jHead = JsonArrayInsert(jHead, jStanding);
    jHead = JsonArrayInsert(jHead, jGold);

    json jOfferCell = RumBuildListCell(oPC, RUM_BIND_OFF_TEXT, RUM_BIND_OFF_PRICE, RUM_BIND_OFF_COLOR, RUM_BIND_OFF_ENC, RUM_BTN_OFFER_ROW, 80.0);
    json jLedgerCell = RumBuildListCell(oPC, RUM_BIND_LED_TEXT, RUM_BIND_LED_STATE, RUM_BIND_LED_COLOR, RUM_BIND_LED_ENC, RUM_BTN_LEDGER_ROW, 80.0);

    json jLeft = JsonArray();
    jLeft = JsonArrayInsert(jLeft, RumBuildSectionLabel(oPC, "Wieści na sprzedaż"));
    jLeft = JsonArrayInsert(jLeft, RumBuildList(oPC, jOfferCell, RUM_BIND_OFF_COUNT));

    json jRight = JsonArray();
    jRight = JsonArrayInsert(jRight, RumBuildSectionLabel(oPC, "Twoja teczka tropów"));
    jRight = JsonArrayInsert(jRight, RumBuildList(oPC, jLedgerCell, RUM_BIND_LED_COUNT));

    json jLists = JsonArray();
    jLists = JsonArrayInsert(jLists, NuiCol(jLeft));
    jLists = JsonArrayInsert(jLists, NuiCol(jRight));

    json jDetail = NuiGroup(NuiText(NuiBind(RUM_BIND_DETAIL), FALSE), TRUE, NUI_SCROLLBARS_NONE);
    jDetail = NuiHeight(jDetail, GetNuiScaleDimension(oPC, 130.0));

    json jButtons = JsonArray();
    jButtons = JsonArrayInsert(jButtons, RumBuildButton(oPC, NuiBind(RUM_BIND_BUY_LBL), RUM_BTN_BUY, RUM_BIND_BUY_ENA, 220.0));
    jButtons = JsonArrayInsert(jButtons, NuiSpacer());
    jButtons = JsonArrayInsert(jButtons, RumBuildButton(oPC, NuiBind(RUM_BIND_REPORT_LBL), RUM_BTN_REPORT, RUM_BIND_REPORT_ENA, 220.0));
    jButtons = JsonArrayInsert(jButtons, NuiSpacer());
    jButtons = JsonArrayInsert(jButtons, RumBuildButton(oPC, JsonString("Odejdź"), RUM_BTN_CLOSE, "", 100.0));

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiRow(jHead));
    jCol = JsonArrayInsert(jCol, NuiRow(jLists));
    jCol = JsonArrayInsert(jCol, jDetail);
    jCol = JsonArrayInsert(jCol, NuiRow(jButtons));
    return NuiCol(jCol);
}

void RumFeedHeader(object oPC, int nToken)
{
    int nStanding = RumGetStanding(oPC);
    int nTier = RumGetTier(nStanding);

    NuiSetBind(oPC, nToken, RUM_BIND_TITLE, JsonString("Informator szepcze zza kufla…"));
    NuiSetBind(oPC, nToken, RUM_BIND_STANDING, JsonString("Renoma: " + RumTierName(nTier) + " (" + IntToString(nStanding) + "), rabat " + IntToString(RumTierDiscountPct(nTier)) + "%"));
    NuiSetBind(oPC, nToken, RUM_BIND_GOLD, JsonString("Sakwa: " + IntToString(GetGold(oPC)) + " zł"));
}

void RumFeedOffers(object oPC, int nToken)
{
    int nTier = RumGetTier(RumGetStanding(oPC));
    json jOffers = RumGetOffers(RumMaxGradeForTier(nTier));
    SetLocalJson(oPC, RUM_LVAR_OFFERS, jOffers);

    int nSel = GetLocalInt(oPC, RUM_LVAR_SEL_OFFER);
    int nCount = JsonGetLength(jOffers);
    json jTexts = JsonArray();
    json jPrices = JsonArray();
    json jColors = JsonArray();
    json jEncs = JsonArray();

    int i;
    for(i = 0; i < nCount; i++)
    {
        json jRow = JsonArrayGet(jOffers, i);
        int nId = JsonGetInt(JsonObjectGet(jRow, "id"));
        int nGrade = JsonGetInt(JsonObjectGet(jRow, "grade"));
        int bOwned = RumLedgerHas(oPC, nId);

        jTexts = JsonArrayInsert(jTexts, JsonString(RumTrim(JsonGetString(JsonObjectGet(jRow, "body")), RUM_LIST_TEXT_MAX)));
        jPrices = JsonArrayInsert(jPrices, JsonString(bOwned ? "w teczce" : IntToString(RumPriceFor(oPC, nGrade)) + " zł"));
        jColors = JsonArrayInsert(jColors, bOwned ? NuiColor(120, 120, 120) : NuiColor(230, 225, 210));
        jEncs = JsonArrayInsert(jEncs, JsonBool(nSel > 0 && nId == nSel));
    }

    NuiSetBind(oPC, nToken, RUM_BIND_OFF_TEXT, jTexts);
    NuiSetBind(oPC, nToken, RUM_BIND_OFF_PRICE, jPrices);
    NuiSetBind(oPC, nToken, RUM_BIND_OFF_COLOR, jColors);
    NuiSetBind(oPC, nToken, RUM_BIND_OFF_ENC, jEncs);
    NuiSetBind(oPC, nToken, RUM_BIND_OFF_COUNT, JsonInt(nCount));
}

string RumStateLabel(int nState)
{
    switch(nState)
    {
        case 0: return "w drodze";
        case 1: return "PRAWDA";
        case 2: return "FAŁSZ";
        case 4: return "wyblakła";
    }
    return "";
}

json RumStateColor(int nState)
{
    switch(nState)
    {
        case 1: return NuiColor(120, 200, 110);
        case 2: return NuiColor(200, 90, 80);
        case 4: return NuiColor(110, 110, 110);
    }
    return NuiColor(230, 225, 210);
}

void RumFeedLedger(object oPC, int nToken)
{
    RumLedgerFadeExpired(oPC);
    json jLedger = RumLedgerGetAll(oPC);
    SetLocalJson(oPC, RUM_LVAR_LEDGER, jLedger);

    int nSel = GetLocalInt(oPC, RUM_LVAR_SEL_LEDGER);
    int nCount = JsonGetLength(jLedger);
    json jTexts = JsonArray();
    json jStates = JsonArray();
    json jColors = JsonArray();
    json jEncs = JsonArray();

    int i;
    for(i = 0; i < nCount; i++)
    {
        json jRow = JsonArrayGet(jLedger, i);
        int nState = JsonGetInt(JsonObjectGet(jRow, "state"));

        jTexts = JsonArrayInsert(jTexts, JsonString(RumTrim(JsonGetString(JsonObjectGet(jRow, "area_name")) + ": " + JsonGetString(JsonObjectGet(jRow, "body")), RUM_LIST_TEXT_MAX)));
        jStates = JsonArrayInsert(jStates, JsonString(RumStateLabel(nState)));
        jColors = JsonArrayInsert(jColors, RumStateColor(nState));
        jEncs = JsonArrayInsert(jEncs, JsonBool(nSel > 0 && JsonGetInt(JsonObjectGet(jRow, "id")) == nSel));
    }

    NuiSetBind(oPC, nToken, RUM_BIND_LED_TEXT, jTexts);
    NuiSetBind(oPC, nToken, RUM_BIND_LED_STATE, jStates);
    NuiSetBind(oPC, nToken, RUM_BIND_LED_COLOR, jColors);
    NuiSetBind(oPC, nToken, RUM_BIND_LED_ENC, jEncs);
    NuiSetBind(oPC, nToken, RUM_BIND_LED_COUNT, JsonInt(nCount));
}

void RumFeedButtons(object oPC, int nToken, int bCanBuy, string sBuyLbl, int bCanReport, string sReportLbl)
{
    NuiSetBind(oPC, nToken, RUM_BIND_BUY_ENA, JsonBool(bCanBuy));
    NuiSetBind(oPC, nToken, RUM_BIND_BUY_LBL, JsonString(sBuyLbl));
    NuiSetBind(oPC, nToken, RUM_BIND_REPORT_ENA, JsonBool(bCanReport));
    NuiSetBind(oPC, nToken, RUM_BIND_REPORT_LBL, JsonString(sReportLbl));
}

void RumRefresh(object oPC, int nToken)
{
    RumFeedHeader(oPC, nToken);
    RumFeedOffers(oPC, nToken);
    RumFeedLedger(oPC, nToken);
    NuiSetBind(oPC, nToken, RUM_BIND_DETAIL, JsonString("Wybierz wieść z listy. Im wyższa ranga źródła, tym rzadziej plotka kłamie, ale i tym więcej kosztuje. Prawdę sprawdzisz tylko na miejscu."));
    RumFeedButtons(oPC, nToken, FALSE, "Kup wieść", FALSE, "Zamelduj wynik");
    SetLocalInt(oPC, RUM_LVAR_SEL_OFFER, 0);
    SetLocalInt(oPC, RUM_LVAR_SEL_LEDGER, 0);
}

void RumSelectOffer(object oPC, int nToken, int nIdx)
{
    json jOffers = GetLocalJson(oPC, RUM_LVAR_OFFERS);
    if(nIdx < 0 || nIdx >= JsonGetLength(jOffers)) return;

    json jRow = JsonArrayGet(jOffers, nIdx);
    int nId = JsonGetInt(JsonObjectGet(jRow, "id"));
    int nGrade = JsonGetInt(JsonObjectGet(jRow, "grade"));
    int nPrice = RumPriceFor(oPC, nGrade);
    int bOwned = RumLedgerHas(oPC, nId);

    SetLocalInt(oPC, RUM_LVAR_SEL_OFFER, nId);
    SetLocalInt(oPC, RUM_LVAR_SEL_LEDGER, 0);

    string sText = "Źródło: " + RumGradeName(nGrade) + "\nMiejsce: " + JsonGetString(JsonObjectGet(jRow, "area_name")) + "\n\n" + JsonGetString(JsonObjectGet(jRow, "body"));
    sText += "\n\nWieść zwietrzeje za: " + RumHoursLeft(JsonGetInt(JsonObjectGet(jRow, "expires_at")));
    NuiSetBind(oPC, nToken, RUM_BIND_DETAIL, JsonString(sText));

    json jEncs = JsonArray();
    int i;
    int nCount = JsonGetLength(jOffers);
    for(i = 0; i < nCount; i++)
        jEncs = JsonArrayInsert(jEncs, JsonBool(i == nIdx));
    NuiSetBind(oPC, nToken, RUM_BIND_OFF_ENC, jEncs);

    int nLedCount = JsonGetLength(GetLocalJson(oPC, RUM_LVAR_LEDGER));
    json jNone = JsonArray();
    for(i = 0; i < nLedCount; i++)
        jNone = JsonArrayInsert(jNone, JsonBool(FALSE));
    NuiSetBind(oPC, nToken, RUM_BIND_LED_ENC, jNone);

    RumFeedButtons(oPC, nToken, !bOwned, "Kup za " + IntToString(nPrice) + " zł", FALSE, "Zamelduj wynik");
}

void RumSelectLedger(object oPC, int nToken, int nIdx)
{
    json jLedger = GetLocalJson(oPC, RUM_LVAR_LEDGER);
    if(nIdx < 0 || nIdx >= JsonGetLength(jLedger)) return;

    json jRow = JsonArrayGet(jLedger, nIdx);
    int nId = JsonGetInt(JsonObjectGet(jRow, "id"));
    int nState = JsonGetInt(JsonObjectGet(jRow, "state"));
    int nPrice = JsonGetInt(JsonObjectGet(jRow, "price"));

    SetLocalInt(oPC, RUM_LVAR_SEL_LEDGER, nId);
    SetLocalInt(oPC, RUM_LVAR_SEL_OFFER, 0);

    string sText = "Miejsce: " + JsonGetString(JsonObjectGet(jRow, "area_name")) + "\n\n" + JsonGetString(JsonObjectGet(jRow, "body")) + "\n\n";
    string sReportLbl = "Zamelduj wynik";
    int bCanReport = FALSE;

    if(nState == RUM_STATE_HELD)
        sText += "Udaj się tam osobiście. Informator nie ręczy za nikogo, kto siedzi w karczmie.\nWieść zwietrzeje za: " + RumHoursLeft(JsonGetInt(JsonObjectGet(jRow, "expires_at")));
    else if(nState == RUM_STATE_CONFIRMED)
    {
        sText += "Znalazłeś to, o czym szeptano. Informator dopłaci za potwierdzenie.";
        sReportLbl = "Zamelduj (+" + IntToString(nPrice * RUM_REPORT_BONUS_PCT / 100) + " zł)";
        bCanReport = TRUE;
    }
    else if(nState == RUM_STATE_REFUTED)
    {
        sText += "Kłamstwo albo pomyłka. Informator zwróci część ceny temu, kto mu o tym doniesie.";
        sReportLbl = "Zamelduj (zwrot " + IntToString(nPrice * RUM_REFUND_PCT / 100) + " zł)";
        bCanReport = TRUE;
    }
    else
        sText += "Ślad zimny jak grób. Nikt już o tym nie mówi.";

    NuiSetBind(oPC, nToken, RUM_BIND_DETAIL, JsonString(sText));

    json jEncs = JsonArray();
    int i;
    int nCount = JsonGetLength(jLedger);
    for(i = 0; i < nCount; i++)
        jEncs = JsonArrayInsert(jEncs, JsonBool(i == nIdx));
    NuiSetBind(oPC, nToken, RUM_BIND_LED_ENC, jEncs);

    int nOffCount = JsonGetLength(GetLocalJson(oPC, RUM_LVAR_OFFERS));
    json jNone = JsonArray();
    for(i = 0; i < nOffCount; i++)
        jNone = JsonArrayInsert(jNone, JsonBool(FALSE));
    NuiSetBind(oPC, nToken, RUM_BIND_OFF_ENC, jNone);

    RumFeedButtons(oPC, nToken, FALSE, "Kup wieść", bCanReport, sReportLbl);
}

void OpenRumorWindow(object oPC)
{
    RumCreatePlayerTables(oPC);

    if(NuiFindWindow(oPC, RUM_WINDOW) != 0) return;

    json jWin = NuiWindow(RumBuildLayout(oPC),
        JsonString("Szept Karczmy"),
        NuiBind(RUM_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE),
        JsonBool(TRUE));

    int nToken = NuiCreate(oPC, jWin, RUM_WINDOW, RUM_EV_SCRIPT);
    NuiSetBind(oPC, nToken, RUM_WIN_GEOM, NuiRect(-1.0, -1.0, GetNuiScaleDimension(oPC, RUM_W), GetNuiScaleDimension(oPC, RUM_H)));
    RumRefresh(oPC, nToken);
}

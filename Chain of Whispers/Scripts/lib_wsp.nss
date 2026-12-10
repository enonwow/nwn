// ----------------------------------------------------------------
// Chain of Whispers - core: NUI layout, feed functions, capture
// ----------------------------------------------------------------

#include "lib_wsp_def"
#include "sql_wsp"
#include "lib_nui"

void WspOpenWindow(object oPC);
void FeedWspCabinet(object oPC, int nToken);
void FeedWspDetail(object oPC, int nToken, int nIdx);
void FeedWspHauntBar(object oPC, int nToken);
void WspCaptureSpirit(object oPC, string sName, int nType);
void WspApplyHauntEffects(object oPC);
void WspClearHauntEffects(object oPC);
void WspApplySpiritBuff(object oPC, int nType);
void CreateWspReleasePopup(object oPC, int nId);

// ----------------------------------------------------------------
// Haunt tracking local var on PC
// ----------------------------------------------------------------

const string WSP_TAG_HAUNT = "WSP_HAUNT_EFFECT";

// ----------------------------------------------------------------
// NUI layout
// ----------------------------------------------------------------

json WspBuildLayout(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, 28.0);
    float fRowH  = GetNuiScaleDimension(oPC, 26.0);
    float fListH = GetNuiScaleDimension(oPC, 182.0);
    float fDetH  = GetNuiScaleDimension(oPC, 150.0);

    // ---- Title row ----
    json jTitle = NuiLabel(NuiBind(WSP_BIND_TITLE), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiHeight(jTitle, fBtnH);

    json jClose = NuiButton(JsonString("Zamknij"));
    jClose = NuiId(jClose, WSP_BTN_CLOSE);
    jClose = NuiWidth(jClose, GetNuiScaleDimension(oPC, 80.0));
    jClose = NuiHeight(jClose, fBtnH);

    json jTopRow = JsonArray();
    jTopRow = JsonArrayInsert(jTopRow, jTitle);
    jTopRow = JsonArrayInsert(jTopRow, NuiSpacer());
    jTopRow = JsonArrayInsert(jTopRow, jClose);

    // ---- Haunt bar ----
    json jHauntLbl = NuiLabel(NuiBind(WSP_BIND_HAUNT_LBL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jHauntLbl = NuiStyleForegroundColor(jHauntLbl, NuiBind(WSP_BIND_HAUNT_COLOR));
    jHauntLbl = NuiHeight(jHauntLbl, GetNuiScaleDimension(oPC, 22.0));

    // ---- Spirit list ----
    json jNameLbl = NuiLabel(NuiBind(WSP_BIND_ROW_NAME), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jNameLbl = NuiStyleForegroundColor(jNameLbl, NuiBind(WSP_BIND_ROW_COLOR));

    json jTypeLbl = NuiLabel(NuiBind(WSP_BIND_ROW_TYPE), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jTypeLbl = NuiWidth(jTypeLbl, GetNuiScaleDimension(oPC, 160.0));
    jTypeLbl = NuiStyleForegroundColor(jTypeLbl, NuiBind(WSP_BIND_ROW_COLOR));

    json jChargeLbl = NuiLabel(NuiBind(WSP_BIND_ROW_CHARGE), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jChargeLbl = NuiWidth(jChargeLbl, GetNuiScaleDimension(oPC, 60.0));
    jChargeLbl = NuiStyleForegroundColor(jChargeLbl, NuiBind(WSP_BIND_ROW_COLOR));

    json jRowCols = JsonArray();
    jRowCols = JsonArrayInsert(jRowCols, jNameLbl);
    jRowCols = JsonArrayInsert(jRowCols, jTypeLbl);
    jRowCols = JsonArrayInsert(jRowCols, jChargeLbl);

    json jCell = NuiGroup(NuiRow(jRowCols), TRUE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, WSP_BTN_ROW);
    jCell = NuiEncouraged(jCell, NuiBind(WSP_BIND_ROW_ENC));

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind(WSP_BIND_ROWCOUNT), fRowH);
    jList = NuiHeight(jList, fListH);

    // ---- Detail panel ----
    json jDetName = NuiLabel(NuiBind(WSP_BIND_DETAIL_NAME), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jDetName = NuiHeight(jDetName, fBtnH);

    json jDetLore = NuiGroup(NuiText(NuiBind(WSP_BIND_DETAIL_LORE), FALSE), TRUE, NUI_SCROLLBARS_NONE);
    jDetLore = NuiHeight(jDetLore, GetNuiScaleDimension(oPC, 70.0));

    json jDetEff = NuiLabel(NuiBind(WSP_BIND_DETAIL_EFF), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jDetEff = NuiHeight(jDetEff, GetNuiScaleDimension(oPC, 22.0));

    // ---- Action buttons ----
    float fActW = GetNuiScaleDimension(oPC, 160.0);

    json jBtnQuery = NuiButton(JsonString("Przesłuchaj"));
    jBtnQuery = NuiId(jBtnQuery, WSP_BTN_QUERY);
    jBtnQuery = NuiEnabled(jBtnQuery, NuiBind(WSP_BIND_BTN_QUERY_EN));
    jBtnQuery = NuiWidth(jBtnQuery, fActW);
    jBtnQuery = NuiHeight(jBtnQuery, fBtnH);
    jBtnQuery = NuiTooltip(jBtnQuery, JsonString("Kosztuje " + IntToString(WSP_QUERY_COST_HP) + " PW. Zużywa 1 ładunek ducha."));

    json jBtnBind = NuiButton(JsonString("Sprzęż z przedmiotem"));
    jBtnBind = NuiId(jBtnBind, WSP_BTN_BIND_ITM);
    jBtnBind = NuiEnabled(jBtnBind, NuiBind(WSP_BIND_BTN_BIND_EN));
    jBtnBind = NuiWidth(jBtnBind, fActW);
    jBtnBind = NuiHeight(jBtnBind, fBtnH);
    jBtnBind = NuiTooltip(jBtnBind, JsonString("Zużywa 1 ładunek. Nadaje broni/zbroi czasowy efekt ducha."));

    json jBtnFree = NuiButton(JsonString("Uwolnij"));
    jBtnFree = NuiId(jBtnFree, WSP_BTN_FREE);
    jBtnFree = NuiEnabled(jBtnFree, NuiBind(WSP_BIND_BTN_FREE_EN));
    jBtnFree = NuiWidth(jBtnFree, GetNuiScaleDimension(oPC, 80.0));
    jBtnFree = NuiHeight(jBtnFree, fBtnH);
    jBtnFree = NuiTooltip(jBtnFree, JsonString("Zwalnia ducha. Zyskujesz " + IntToString(WSP_FREE_XP) + " PD."));

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, jBtnQuery);
    jBtnRow = JsonArrayInsert(jBtnRow, jBtnBind);
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());
    jBtnRow = JsonArrayInsert(jBtnRow, jBtnFree);

    // ---- Assemble detail column ----
    json jDetCol = JsonArray();
    jDetCol = JsonArrayInsert(jDetCol, jDetName);
    jDetCol = JsonArrayInsert(jDetCol, jDetLore);
    jDetCol = JsonArrayInsert(jDetCol, jDetEff);
    jDetCol = JsonArrayInsert(jDetCol, NuiRow(jBtnRow));

    json jDetPanel = NuiGroup(NuiCol(jDetCol), TRUE, NUI_SCROLLBARS_NONE);
    jDetPanel = NuiHeight(jDetPanel, fDetH);

    // ---- Main column ----
    json jMainCol = JsonArray();
    jMainCol = JsonArrayInsert(jMainCol, NuiRow(jTopRow));
    jMainCol = JsonArrayInsert(jMainCol, jHauntLbl);
    jMainCol = JsonArrayInsert(jMainCol, jList);
    jMainCol = JsonArrayInsert(jMainCol, jDetPanel);

    float fContentW = GetNuiScaleDimension(oPC, 680.0);
    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    json jFullRow = JsonArray();
    jFullRow = JsonArrayInsert(jFullRow, jSide);
    jFullRow = JsonArrayInsert(jFullRow, NuiWidth(NuiCol(jMainCol), fContentW));
    jFullRow = JsonArrayInsert(jFullRow, jSide);
    return NuiRow(jFullRow);
}

// ----------------------------------------------------------------
// Window open
// ----------------------------------------------------------------

void WspOpenWindow(object oPC)
{
    int nToken = NuiFindWindow(oPC, WSP_WINDOW);
    if(nToken != 0)
    {
        NuiSetFocus(oPC, nToken);
        return;
    }

    float fW = GetNuiScaleDimension(oPC, WSP_W);
    float fH = GetNuiScaleDimension(oPC, WSP_H);

    json jGeom = NuiRect(
        GetNuiScaleDimension(oPC, 50.0),
        GetNuiScaleDimension(oPC, 50.0),
        fW, fH);

    json jWin = NuiWindow(
        WspBuildLayout(oPC),
        NuiBind(WSP_BIND_TITLE),
        NuiBind(WSP_WIN_GEOM),
        JsonBool(TRUE),
        JsonBool(FALSE));

    nToken = NuiCreate(oPC, jWin, WSP_WINDOW);
    NuiSetBind(oPC, nToken, WSP_WIN_GEOM, jGeom);

    FeedWspCabinet(oPC, nToken);
    FeedWspDetail(oPC, nToken, -1);
    FeedWspHauntBar(oPC, nToken);

    SetLocalString(oPC, "WSP_NUI_EV", WSP_EV_SCRIPT);
}

// ----------------------------------------------------------------
// Feed: list of spirits
// ----------------------------------------------------------------

void FeedWspCabinet(object oPC, int nToken)
{
    json jCabinet = WspGetCabinet(oPC);
    int nCount    = JsonGetLength(jCabinet);

    json jNames    = JsonArray();
    json jTypes    = JsonArray();
    json jCharges  = JsonArray();
    json jEncs     = JsonArray();
    json jColors   = JsonArray();

    json cNormal = NuiColor(220, 200, 170, 255);
    json cDimmed = NuiColor(130, 110, 90, 255);

    int i;
    for(i = 0; i < nCount; i++)
    {
        json jRow    = JsonArrayGet(jCabinet, i);
        int  nCharge = JsonGetInt(JsonObjectGet(jRow, "charges"));
        int  nType   = JsonGetInt(JsonObjectGet(jRow, "type"));
        string sName = JsonGetString(JsonObjectGet(jRow, "name"));

        jNames   = JsonArrayInsert(jNames,   JsonString(sName));
        jTypes   = JsonArrayInsert(jTypes,   JsonString(WspTypeName(nType)));
        jCharges = JsonArrayInsert(jCharges, JsonString(IntToString(nCharge) + " ład."));
        jEncs    = JsonArrayInsert(jEncs,    JsonBool(FALSE));
        jColors  = JsonArrayInsert(jColors,  (nCharge > 0 ? cNormal : cDimmed));
    }

    NuiSetBind(oPC, nToken, WSP_BIND_ROW_NAME,   jNames);
    NuiSetBind(oPC, nToken, WSP_BIND_ROW_TYPE,   jTypes);
    NuiSetBind(oPC, nToken, WSP_BIND_ROW_CHARGE, jCharges);
    NuiSetBind(oPC, nToken, WSP_BIND_ROW_ENC,    jEncs);
    NuiSetBind(oPC, nToken, WSP_BIND_ROW_COLOR,  jColors);
    NuiSetBind(oPC, nToken, WSP_BIND_ROWCOUNT,   JsonInt(nCount));
    NuiSetBind(oPC, nToken, WSP_BIND_TITLE,      JsonString("Gabinet Duchów [" + IntToString(nCount) + "/" + IntToString(WSP_MAX_SPIRITS) + "]"));
}

// ----------------------------------------------------------------
// Feed: detail panel for selected spirit
// ----------------------------------------------------------------

void FeedWspDetail(object oPC, int nToken, int nIdx)
{
    SetLocalInt(oPC, WSP_LVAR_SEL_IDX, nIdx);

    if(nIdx < 0)
    {
        NuiSetBind(oPC, nToken, WSP_BIND_DETAIL_NAME, JsonString("— Wybierz ducha —"));
        NuiSetBind(oPC, nToken, WSP_BIND_DETAIL_LORE, JsonString(""));
        NuiSetBind(oPC, nToken, WSP_BIND_DETAIL_EFF,  JsonString(""));
        NuiSetBind(oPC, nToken, WSP_BIND_BTN_QUERY_EN, JsonBool(FALSE));
        NuiSetBind(oPC, nToken, WSP_BIND_BTN_BIND_EN,  JsonBool(FALSE));
        NuiSetBind(oPC, nToken, WSP_BIND_BTN_FREE_EN,  JsonBool(FALSE));
        return;
    }

    json jCabinet = WspGetCabinet(oPC);
    if(nIdx >= JsonGetLength(jCabinet)) return;

    json jRow    = JsonArrayGet(jCabinet, nIdx);
    int  nType   = JsonGetInt   (JsonObjectGet(jRow, "type"));
    int  nCharge = JsonGetInt   (JsonObjectGet(jRow, "charges"));
    string sName = JsonGetString(JsonObjectGet(jRow, "name"));

    NuiSetBind(oPC, nToken, WSP_BIND_DETAIL_NAME, JsonString(sName + " [" + WspTypeName(nType) + "]"));
    NuiSetBind(oPC, nToken, WSP_BIND_DETAIL_LORE, JsonString(WspTypeLoreEntry(nType, sName)));
    NuiSetBind(oPC, nToken, WSP_BIND_DETAIL_EFF,  JsonString(WspTypeEffect(nType)));

    int bHasCharge = (nCharge > 0);
    NuiSetBind(oPC, nToken, WSP_BIND_BTN_QUERY_EN, JsonBool(bHasCharge));
    NuiSetBind(oPC, nToken, WSP_BIND_BTN_BIND_EN,  JsonBool(bHasCharge));
    NuiSetBind(oPC, nToken, WSP_BIND_BTN_FREE_EN,  JsonBool(TRUE));

    // Highlight selected row
    json jCabNow = WspGetCabinet(oPC);
    int nTotal   = JsonGetLength(jCabNow);
    json jEncs   = JsonArray();
    int i;
    for(i = 0; i < nTotal; i++)
        jEncs = JsonArrayInsert(jEncs, JsonBool(i == nIdx));
    NuiSetBind(oPC, nToken, WSP_BIND_ROW_ENC, jEncs);
}

// ----------------------------------------------------------------
// Feed: haunt bar
// ----------------------------------------------------------------

void FeedWspHauntBar(object oPC, int nToken)
{
    int nCount = WspCountSpirits(oPC);
    string sLbl;
    json jColor;

    if(nCount == 0)
    {
        sLbl   = "Gabinet pusty. Schwytaj ducha za pomocą Łańcucha Ducha.";
        jColor = NuiColor(160, 160, 160, 200);
    }
    else if(nCount < WSP_HAUNT_THRESHOLD)
    {
        sLbl   = "Duchy spokojne. Uwięzione: " + IntToString(nCount) + ".";
        jColor = NuiColor(160, 220, 160, 255);
    }
    else if(nCount < WSP_MAX_SPIRITS)
    {
        sLbl   = "Nawiedzone! Duchy niepokojące. Uwięzione: " + IntToString(nCount) + ".";
        jColor = NuiColor(220, 150, 50, 255);
    }
    else
    {
        sLbl   = "GABINET PEŁNY. Duchy rozrywają cię od środka!";
        jColor = NuiColor(220, 60, 60, 255);
    }

    NuiSetBind(oPC, nToken, WSP_BIND_HAUNT_LBL,   JsonString(sLbl));
    NuiSetBind(oPC, nToken, WSP_BIND_HAUNT_COLOR,  jColor);
}

// ----------------------------------------------------------------
// Release confirmation popup
// ----------------------------------------------------------------

void CreateWspReleasePopup(object oPC, int nSpiritId)
{
    json jRow = WspGetSpirit(nSpiritId);
    if(JsonGetType(jRow) == JSON_TYPE_NULL) return;
    string sName = JsonGetString(JsonObjectGet(jRow, "name"));

    SetLocalInt(oPC, "WSP_PENDING_FREE", nSpiritId);

    float fBtnH = GetNuiScaleDimension(oPC, 28.0);
    float fW    = GetNuiScaleDimension(oPC, 320.0);
    float fH    = GetNuiScaleDimension(oPC, 120.0);

    json jLbl = NuiLabel(JsonString("Uwolnić ducha \"" + sName + "\"? Zysk: " + IntToString(WSP_FREE_XP) + " PD."),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jLbl = NuiHeight(jLbl, GetNuiScaleDimension(oPC, 50.0));

    json jOk = NuiButton(JsonString("Uwolnij"));
    jOk = NuiId(jOk, WSP_BTN_FREE_OK);
    jOk = NuiWidth(jOk, GetNuiScaleDimension(oPC, 100.0));
    jOk = NuiHeight(jOk, fBtnH);

    json jNo = NuiButton(JsonString("Anuluj"));
    jNo = NuiId(jNo, WSP_BTN_FREE_NO);
    jNo = NuiWidth(jNo, GetNuiScaleDimension(oPC, 100.0));
    jNo = NuiHeight(jNo, fBtnH);

    json jBtns = JsonArray();
    jBtns = JsonArrayInsert(jBtns, NuiSpacer());
    jBtns = JsonArrayInsert(jBtns, jOk);
    jBtns = JsonArrayInsert(jBtns, jNo);
    jBtns = JsonArrayInsert(jBtns, NuiSpacer());

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jLbl);
    jCol = JsonArrayInsert(jCol, NuiRow(jBtns));

    json jGeom = NuiRect(
        GetNuiScaleDimension(oPC, 200.0),
        GetNuiScaleDimension(oPC, 200.0),
        fW, fH);

    json jWin = NuiWindow(
        NuiCol(jCol),
        JsonString("Uwolnić ducha?"),
        NuiBind("wsp_rel_geom"),
        JsonBool(FALSE),
        JsonBool(FALSE));

    int nTok = NuiCreate(oPC, jWin, WSP_WIN_RELEASE);
    NuiSetBind(oPC, nTok, "wsp_rel_geom", jGeom);
}

// ----------------------------------------------------------------
// Capture a spirit (called from sys_on_target or placeable OnUsed)
// ----------------------------------------------------------------

void WspCaptureSpirit(object oPC, string sName, int nType)
{
    int nCount = WspCountSpirits(oPC);
    if(nCount >= WSP_MAX_SPIRITS)
    {
        SendMessageToPC(oPC, "[Łańcuch Duchów] Gabinet pełny. Uwolnij ducha przed schwytaniem nowego.");
        FloatingTextStringOnCreature("Gabinet pełny!", oPC, FALSE);
        return;
    }

    WspAddSpirit(oPC, sName, nType);
    WspLogEvent(oPC, "capture", sName);

    string sFlavour;
    if(nType == WSP_TYPE_DAMNED)   sFlavour = "Coś zimnego wcisnęło się do łańcucha.";
    else if(nType == WSP_TYPE_BEAST) sFlavour = "Duch szarpie się, zacieśniasz ogniwo.";
    else                           sFlavour = "Duch oporuje, lecz łańcuch go więzi.";

    SendMessageToPC(oPC, "[Łańcuch Duchów] Schwytano: " + sName + " (" + WspTypeName(nType) + "). " + sFlavour);
    FloatingTextStringOnCreature("Schwytano ducha!", oPC, FALSE);

    int nNewCount = nCount + 1;
    if(nNewCount >= WSP_HAUNT_THRESHOLD)
        WspApplyHauntEffects(oPC);

    // Refresh window if open
    int nToken = NuiFindWindow(oPC, WSP_WINDOW);
    if(nToken != 0)
    {
        FeedWspCabinet(oPC, nToken);
        FeedWspHauntBar(oPC, nToken);
    }
}

// ----------------------------------------------------------------
// Haunt effects: applied when >= WSP_HAUNT_THRESHOLD spirits held
// ----------------------------------------------------------------

void WspApplyHauntEffects(object oPC)
{
    WspClearHauntEffects(oPC);

    int nCount  = WspCountSpirits(oPC);
    int nStacks = nCount - WSP_HAUNT_THRESHOLD + 1;
    if(nStacks <= 0) return;

    int nPenalty = nStacks;
    effect eHaunt = EffectAbilityDecrease(ABILITY_WISDOM, nPenalty);
    eHaunt = TagEffect(eHaunt, WSP_TAG_HAUNT);
    eHaunt = ExtraordinaryEffect(eHaunt);
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, eHaunt, oPC);

    if(nStacks >= 2)
    {
        effect eHaunt2 = EffectAbilityDecrease(ABILITY_CHARISMA, nStacks - 1);
        eHaunt2 = TagEffect(eHaunt2, WSP_TAG_HAUNT);
        eHaunt2 = ExtraordinaryEffect(eHaunt2);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, eHaunt2, oPC);
    }

    string sMsg = "[Łańcuch Duchów] Duchy szepcą głośniej. Tracisz " + IntToString(nPenalty) + " MĄD";
    if(nStacks >= 2) sMsg += " i " + IntToString(nStacks - 1) + " cha";
    sMsg += ".";
    SendMessageToPC(oPC, sMsg);
}

void WspClearHauntEffects(object oPC)
{
    effect e = GetFirstEffect(oPC);
    while(GetIsEffectValid(e))
    {
        if(GetEffectTag(e) == WSP_TAG_HAUNT)
            RemoveEffect(oPC, e);
        e = GetNextEffect(oPC);
    }
}

// ----------------------------------------------------------------
// Apply spirit buff to PC (from binding action)
// ----------------------------------------------------------------

void WspApplySpiritBuff(object oPC, int nType)
{
    float fDur = HoursToSeconds(WSP_BIND_HOURS);
    effect eBuff;
    string sMsg = "[Łańcuch Duchów] Esencja ducha przenika przedmiot. ";

    switch(nType)
    {
        case WSP_TYPE_WARRIOR:
            eBuff = EffectAbilityIncrease(ABILITY_STRENGTH, 2);
            sMsg += "Czujesz siłę martwej ręki.";
            break;
        case WSP_TYPE_MAGE:
            eBuff = EffectAbilityIncrease(ABILITY_INTELLIGENCE, 2);
            sMsg += "Myśli przepływają szybciej — zbyt szybko.";
            break;
        case WSP_TYPE_ROGUE:
            eBuff = EffectAbilityIncrease(ABILITY_DEXTERITY, 2);
            sMsg += "Palce pamiętają ruchy, których nie uczyłeś się.";
            break;
        case WSP_TYPE_PRIEST:
            eBuff = EffectAbilityIncrease(ABILITY_WISDOM, 2);
            sMsg += "Spokój, który nie należy do ciebie.";
            break;
        case WSP_TYPE_BEAST:
            eBuff = EffectAbilityIncrease(ABILITY_CONSTITUTION, 2);
            sMsg += "Skóra cierpnie. Coś prymitywnego budzi się.";
            break;
        case WSP_TYPE_DAMNED:
            eBuff = EffectImmunity(IMMUNITY_TYPE_FEAR);
            sMsg += "Strach znika. Na jego miejsce wchodzi coś gorszego.";
            break;
        default:
            return;
    }

    eBuff = SupernaturalEffect(eBuff);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eBuff, oPC, fDur);
    SendMessageToPC(oPC, sMsg);
    FloatingTextStringOnCreature(WspTypeName(nType) + " sprzężony!", oPC, FALSE);
}

// ----------------------------------------------------------------
// Query action: PC pays HP, learns lore, spirit loses a charge
// ----------------------------------------------------------------

void WspHandleQuery(object oPC, int nIdx)
{
    json jCabinet = WspGetCabinet(oPC);
    if(nIdx < 0 || nIdx >= JsonGetLength(jCabinet)) return;

    int nCurHP = GetCurrentHitPoints(oPC);
    if(nCurHP <= WSP_QUERY_COST_HP)
    {
        SendMessageToPC(oPC, "[Łańcuch Duchów] Za mało PW, by przesłuchać ducha.");
        return;
    }

    json jRow   = JsonArrayGet(jCabinet, nIdx);
    int  nId    = JsonGetInt   (JsonObjectGet(jRow, "id"));
    int  nCharge= JsonGetInt   (JsonObjectGet(jRow, "charges"));
    int  nType  = JsonGetInt   (JsonObjectGet(jRow, "type"));
    string sName= JsonGetString(JsonObjectGet(jRow, "name"));

    if(nCharge <= 0)
    {
        SendMessageToPC(oPC, "[Łańcuch Duchów] Duch wyczerpany — brak ładunków.");
        return;
    }

    effect eDmg = EffectDamage(WSP_QUERY_COST_HP, DAMAGE_TYPE_PSYCHIC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eDmg, oPC);

    WspConsumeCharge(nId);
    WspLogEvent(oPC, "query", sName);

    string sLore = WspTypeLoreEntry(nType, sName);
    SendMessageToPC(oPC, "[Łańcuch Duchów] " + sLore);

    int nNewCharge = nCharge - 1;
    if(nNewCharge == 0)
        SendMessageToPC(oPC, "[Łańcuch Duchów] Duch milknie. Nie odpowie już na pytania.");
}

// ----------------------------------------------------------------
// Bind action: PC selects item, spirit loses a charge, buff applied
// ----------------------------------------------------------------

void WspHandleBind(object oPC, int nIdx)
{
    json jCabinet = WspGetCabinet(oPC);
    if(nIdx < 0 || nIdx >= JsonGetLength(jCabinet)) return;

    json jRow   = JsonArrayGet(jCabinet, nIdx);
    int  nId    = JsonGetInt   (JsonObjectGet(jRow, "id"));
    int  nCharge= JsonGetInt   (JsonObjectGet(jRow, "charges"));
    int  nType  = JsonGetInt   (JsonObjectGet(jRow, "type"));
    string sName= JsonGetString(JsonObjectGet(jRow, "name"));

    if(nCharge <= 0)
    {
        SendMessageToPC(oPC, "[Łańcuch Duchów] Duch wyczerpany — brak ładunków.");
        return;
    }

    WspConsumeCharge(nId);
    WspLogEvent(oPC, "bind", sName);
    WspApplySpiritBuff(oPC, nType);
}

// ----------------------------------------------------------------
// Free action: release spirit, grant XP
// ----------------------------------------------------------------

void WspHandleFree(object oPC, int nId)
{
    json jRow = WspGetSpirit(nId);
    if(JsonGetType(jRow) == JSON_TYPE_NULL) return;

    string sName = JsonGetString(JsonObjectGet(jRow, "name"));
    int    nType = JsonGetInt   (JsonObjectGet(jRow, "type"));

    WspDeleteSpirit(nId);
    WspLogEvent(oPC, "free", sName);
    GiveXPToCreature(oPC, WSP_FREE_XP);

    string sFlavour;
    if(nType == WSP_TYPE_DAMNED)
        sFlavour = "Duch odpływa bez słowa — może z ulgą, może z pogardą.";
    else if(nType == WSP_TYPE_PRIEST)
        sFlavour = "Duch szepce modlitwę na pożegnanie. Nie dla siebie.";
    else
        sFlavour = "Łańcuch odpada. Duch rozpływa się w powietrzu.";

    SendMessageToPC(oPC, "[Łańcuch Duchów] Uwolniono: " + sName + ". " + sFlavour);
    FloatingTextStringOnCreature("+" + IntToString(WSP_FREE_XP) + " PD", oPC, FALSE);

    int nNewCount = WspCountSpirits(oPC);
    if(nNewCount < WSP_HAUNT_THRESHOLD)
        WspClearHauntEffects(oPC);
    else
        WspApplyHauntEffects(oPC);

    int nToken = NuiFindWindow(oPC, WSP_WINDOW);
    if(nToken != 0)
    {
        FeedWspCabinet(oPC, nToken);
        FeedWspDetail(oPC, nToken, -1);
        FeedWspHauntBar(oPC, nToken);
    }
}

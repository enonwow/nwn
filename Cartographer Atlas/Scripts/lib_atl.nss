#include "sql_atl"

void AtlRefresh(object oPC, int nToken);

void AtlMsg(object oPC, string sMsg)
{
    SendMessageToPC(oPC, "[Atlas] " + sMsg);
}

// ----------------------------------------------------------------
// Ink
// ----------------------------------------------------------------

object AtlGetInkwell(object oPC)
{
    return GetItemPossessedBy(oPC, ATL_TAG_INKWELL);
}

int AtlGetInk(object oPC)
{
    object oWell = AtlGetInkwell(oPC);
    if(!GetIsObjectValid(oWell)) return 0;
    return GetLocalInt(oWell, ATL_VAR_INK);
}

int AtlSpendInk(object oPC, int nAmount)
{
    object oWell = AtlGetInkwell(oPC);
    if(!GetIsObjectValid(oWell)) return FALSE;
    int nInk = GetLocalInt(oWell, ATL_VAR_INK);
    if(nInk < nAmount) return FALSE;
    SetLocalInt(oWell, ATL_VAR_INK, nInk - nAmount);
    return TRUE;
}

int AtlAddInk(object oPC, int nAmount)
{
    object oWell = AtlGetInkwell(oPC);
    if(!GetIsObjectValid(oWell)) return 0;
    int nInk = GetLocalInt(oWell, ATL_VAR_INK);
    int nNew = nInk + nAmount;
    if(nNew > ATL_INK_MAX) nNew = ATL_INK_MAX;
    SetLocalInt(oWell, ATL_VAR_INK, nNew);
    return nNew - nInk;
}

// ----------------------------------------------------------------
// Pin kinds
// ----------------------------------------------------------------

string AtlPinKindName(int nKind)
{
    switch(nKind)
    {
        case ATL_PIN_CAMP:     return "Oboz";
        case ATL_PIN_DANGER:   return "Zagrozenie";
        case ATL_PIN_TREASURE: return "Skarb";
        case ATL_PIN_SHRINE:   return "Sanktuarium";
        case ATL_PIN_TRAP:     return "Pulapka";
    }
    return "Notatka";
}

string AtlPinGlyph(int nKind)
{
    switch(nKind)
    {
        case ATL_PIN_CAMP:     return "o";
        case ATL_PIN_DANGER:   return "!";
        case ATL_PIN_TREASURE: return "$";
        case ATL_PIN_SHRINE:   return "+";
        case ATL_PIN_TRAP:     return "x";
    }
    return "?";
}

json AtlPinColor(int nKind)
{
    switch(nKind)
    {
        case ATL_PIN_CAMP:     return NuiColor(120, 170, 90);
        case ATL_PIN_DANGER:   return NuiColor(200, 60, 50);
        case ATL_PIN_TREASURE: return NuiColor(230, 190, 60);
        case ATL_PIN_SHRINE:   return NuiColor(120, 170, 220);
        case ATL_PIN_TRAP:     return NuiColor(210, 120, 40);
    }
    return NuiColor(190, 180, 160);
}

// ----------------------------------------------------------------
// Familiarity: knowing an area well is worth a little in the field
// ----------------------------------------------------------------

int AtlGetCoveragePct(object oPC, string sArea)
{
    json jMeta = AtlGetAreaMeta(sArea);
    if(JsonGetType(jMeta) == JSON_TYPE_NULL) return 0;

    int nCells = JsonGetInt(JsonObjectGet(jMeta, "w")) * JsonGetInt(JsonObjectGet(jMeta, "h"));
    if(nCells <= 0) return 0;

    int nPct = FloatToInt(100.0 * AtlCountFresh(oPC, sArea) / (nCells * ATL_COVERAGE_TARGET));
    return nPct > 100 ? 100 : nPct;
}

int AtlPctToTier(int nPct)
{
    if(nPct >= ATL_TIER_3_PCT) return 3;
    if(nPct >= ATL_TIER_2_PCT) return 2;
    if(nPct >= ATL_TIER_1_PCT) return 1;
    return 0;
}

string AtlTierName(int nTier)
{
    switch(nTier)
    {
        case 1: return "Rozpoznajesz okolice";
        case 2: return "Znasz tu kazda sciezke";
        case 3: return "Pan tych ziem";
    }
    return "Obce tereny";
}

void AtlClearFamiliarity(object oPC)
{
    effect eEff = GetFirstEffect(oPC);
    while(GetIsEffectValid(eEff))
    {
        if(GetEffectTag(eEff) == ATL_EFFECT_TAG)
            RemoveEffect(oPC, eEff);
        eEff = GetNextEffect(oPC);
    }
}

void AtlApplyFamiliarity(object oPC, int nTier)
{
    AtlClearFamiliarity(oPC);
    SetLocalInt(oPC, ATL_LVAR_TIER, nTier);
    if(nTier <= 0) return;

    effect eEff = EffectSkillIncrease(SKILL_SPOT, 2);
    eEff = EffectLinkEffects(eEff, EffectSkillIncrease(SKILL_LISTEN, 2));
    if(nTier >= 2)
    {
        eEff = EffectLinkEffects(eEff, EffectSkillIncrease(SKILL_SEARCH, 2));
        eEff = EffectLinkEffects(eEff, EffectSkillIncrease(SKILL_MOVE_SILENTLY, 2));
    }
    if(nTier >= 3)
        eEff = EffectLinkEffects(eEff, EffectACIncrease(1, AC_DODGE_BONUS));

    eEff = TagEffect(SupernaturalEffect(eEff), ATL_EFFECT_TAG);
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, eEff, oPC);
}

void AtlUpdateFamiliarity(object oPC, string sArea)
{
    int nTier = AtlPctToTier(AtlGetCoveragePct(oPC, sArea));
    int nOld = GetLocalInt(oPC, ATL_LVAR_TIER);
    if(nTier == nOld && GetLocalString(oPC, ATL_LVAR_LAST_AREA) == sArea) return;

    AtlApplyFamiliarity(oPC, nTier);
    if(nTier > nOld)
        AtlMsg(oPC, "Linie na pergaminie ukladaja sie w znajomy wzor. " + AtlTierName(nTier) + ".");
    else if(nTier < nOld)
        AtlMsg(oPC, "Wspomnienie tych drog blaknie... " + AtlTierName(nTier) + ".");
}

// ----------------------------------------------------------------
// Charting
// ----------------------------------------------------------------

// Charts the cells around the PC; returns the number of cells that changed.
int AtlChartSurroundings(object oPC, object oArea, string sArea)
{
    int nW = GetAreaSize(AREA_WIDTH, oArea);
    int nH = GetAreaSize(AREA_HEIGHT, oArea);
    vector vPos = GetPosition(oPC);
    int nCX = FloatToInt(vPos.x / ATL_TILE_SIZE);
    int nCY = FloatToInt(vPos.y / ATL_TILE_SIZE);

    int nChanged = 0;
    int nDX;
    int nDY;
    for(nDY = -ATL_REVEAL_RADIUS; nDY <= ATL_REVEAL_RADIUS; nDY++)
    {
        for(nDX = -ATL_REVEAL_RADIUS; nDX <= ATL_REVEAL_RADIUS; nDX++)
        {
            if(nDX * nDX + nDY * nDY > ATL_REVEAL_RADIUS * ATL_REVEAL_RADIUS + 1) continue;

            int nX = nCX + nDX;
            int nY = nCY + nDY;
            if(nX < 0 || nX >= nW || nY < 0 || nY >= nH) continue;

            if(AtlHasCell(oPC, sArea, nX, nY))
            {
                nChanged += AtlRefreshCell(oPC, sArea, nX, nY);
            }
            else if(AtlSpendInk(oPC, ATL_INK_PER_CELL))
            {
                AtlInsertCell(oPC, sArea, nX, nY);
                nChanged++;
            }
            else if(!GetLocalInt(oPC, ATL_LVAR_DRY_WARNED))
            {
                SetLocalInt(oPC, ATL_LVAR_DRY_WARNED, TRUE);
                if(GetIsObjectValid(AtlGetInkwell(oPC)))
                    AtlMsg(oPC, "Kalamarz jest pusty. Pioro skrobie sucho po pergaminie - ta ziemia pozostanie nieznana.");
                else
                    AtlMsg(oPC, "Bez kalamarza nie naniesiesz na mape ani kreski.");
            }
        }
    }
    return nChanged;
}

void AtlTick(object oPC)
{
    if(!GetIsObjectValid(oPC))
        return;

    DelayCommand(ATL_TICK_SECONDS, AtlTick(oPC));

    if(GetIsDead(oPC) || GetIsDM(oPC)) return;

    object oArea = GetArea(oPC);
    if(!GetIsObjectValid(oArea)) return;

    string sArea = GetResRef(oArea);
    int nChanged = AtlChartSurroundings(oPC, oArea, sArea);

    if(nChanged > 0 || GetLocalString(oPC, ATL_LVAR_LAST_AREA) != sArea)
    {
        AtlUpdateFamiliarity(oPC, sArea);
        SetLocalString(oPC, ATL_LVAR_LAST_AREA, sArea);
        DeleteLocalInt(oPC, ATL_LVAR_DRY_WARNED);

        int nToken = NuiFindWindow(oPC, ATL_WINDOW);
        if(nToken != 0 && GetLocalString(oPC, ATL_LVAR_VIEW_AREA) == sArea)
            AtlRefresh(oPC, nToken);
    }
}

void AtlStart(object oPC)
{
    if(GetLocalInt(oPC, ATL_LVAR_TICKING)) return;
    SetLocalInt(oPC, ATL_LVAR_TICKING, TRUE);
    DelayCommand(ATL_TICK_SECONDS, AtlTick(oPC));
}

// ----------------------------------------------------------------
// Map rendering
// ----------------------------------------------------------------

json AtlRectPoints(float fX, float fY, float fW, float fH)
{
    json jPts = JsonArray();
    jPts = JsonArrayInsert(jPts, JsonFloat(fX));
    jPts = JsonArrayInsert(jPts, JsonFloat(fY));
    jPts = JsonArrayInsert(jPts, JsonFloat(fX + fW));
    jPts = JsonArrayInsert(jPts, JsonFloat(fY));
    jPts = JsonArrayInsert(jPts, JsonFloat(fX + fW));
    jPts = JsonArrayInsert(jPts, JsonFloat(fY + fH));
    jPts = JsonArrayInsert(jPts, JsonFloat(fX));
    jPts = JsonArrayInsert(jPts, JsonFloat(fY + fH));
    jPts = JsonArrayInsert(jPts, JsonFloat(fX));
    jPts = JsonArrayInsert(jPts, JsonFloat(fY));
    return jPts;
}

json AtlDrawRect(json jDraw, json jColor, float fX, float fY, float fW, float fH, int bFill)
{
    json jItem = NuiDrawListPolyLine(JsonBool(TRUE), jColor, JsonBool(bFill),
        JsonFloat(1.5), AtlRectPoints(fX, fY, fW, fH));
    return JsonArrayInsert(jDraw, jItem);
}

json AtlDrawDot(json jDraw, json jColor, float fCX, float fCY, float fRadius, int bFill)
{
    json jItem = NuiDrawListCircle(JsonBool(TRUE), jColor, JsonBool(bFill), JsonFloat(2.0),
        NuiRect(fCX - fRadius, fCY - fRadius, fRadius * 2.0, fRadius * 2.0));
    return JsonArrayInsert(jDraw, jItem);
}

json AtlDrawText(json jDraw, json jColor, float fX, float fY, float fW, float fH, string sText)
{
    json jItem = NuiDrawListText(JsonBool(TRUE), jColor, NuiRect(fX, fY, fW, fH), JsonString(sText));
    return JsonArrayInsert(jDraw, jItem);
}

json AtlBuildDrawList(object oPC, string sArea, json jMeta, json jPins)
{
    int nW = JsonGetInt(JsonObjectGet(jMeta, "w"));
    int nH = JsonGetInt(JsonObjectGet(jMeta, "h"));
    json jDraw = JsonArray();
    if(nW <= 0 || nH <= 0) return jDraw;

    float fCell = ATL_CANVAS / IntToFloat(nW > nH ? nW : nH);
    float fMapW = fCell * nW;
    float fMapH = fCell * nH;

    jDraw = AtlDrawRect(jDraw, NuiColor(22, 18, 14), 0.0, 0.0, fMapW, fMapH, TRUE);

    json jGrid = AtlGetGrid(oPC, sArea, nW, nH);
    json jFresh = NuiColor(158, 128, 78);
    json jStale = NuiColor(88, 72, 52);

    // North is up, so rows are drawn bottom-to-top; adjacent cells of equal state become one rectangle.
    int nRow;
    int nCol;
    for(nRow = 0; nRow < nH; nRow++)
    {
        float fY = (nH - 1 - nRow) * fCell;
        nCol = 0;
        while(nCol < nW)
        {
            int nState = JsonGetInt(JsonArrayGet(jGrid, nRow * nW + nCol));
            if(nState == 0)
            {
                nCol++;
                continue;
            }
            int nRunStart = nCol;
            while(nCol < nW && JsonGetInt(JsonArrayGet(jGrid, nRow * nW + nCol)) == nState)
                nCol++;
            jDraw = AtlDrawRect(jDraw, nState == 1 ? jFresh : jStale,
                nRunStart * fCell, fY, (nCol - nRunStart) * fCell, fCell, TRUE);
        }
    }

    jDraw = AtlDrawRect(jDraw, NuiColor(110, 90, 60), 0.0, 0.0, fMapW, fMapH, FALSE);

    float fScale = fCell / ATL_TILE_SIZE;
    int nPins = JsonGetLength(jPins);
    int i;
    for(i = 0; i < nPins; i++)
    {
        json jPin = JsonArrayGet(jPins, i);
        int nKind = JsonGetInt(JsonObjectGet(jPin, "kind"));
        float fPX = JsonGetFloat(JsonObjectGet(jPin, "x")) * fScale;
        float fPY = fMapH - JsonGetFloat(JsonObjectGet(jPin, "y")) * fScale;
        jDraw = AtlDrawDot(jDraw, AtlPinColor(nKind), fPX, fPY, 7.0, TRUE);
        jDraw = AtlDrawText(jDraw, NuiColor(15, 12, 10), fPX - 3.5, fPY - 7.0, 14.0, 14.0, AtlPinGlyph(nKind));
    }

    if(GetResRef(GetArea(oPC)) == sArea)
    {
        vector vPos = GetPosition(oPC);
        float fX = vPos.x * fScale;
        float fY = fMapH - vPos.y * fScale;
        jDraw = AtlDrawDot(jDraw, NuiColor(230, 230, 230), fX, fY, 6.0, FALSE);
        jDraw = AtlDrawDot(jDraw, NuiColor(190, 40, 30), fX, fY, 3.0, TRUE);
    }
    return jDraw;
}

// ----------------------------------------------------------------
// Window
// ----------------------------------------------------------------

json AtlKindCombo()
{
    json jEntries = JsonArray();
    int i;
    for(i = 0; i < ATL_PIN_KINDS; i++)
        jEntries = JsonArrayInsert(jEntries, NuiComboEntry(AtlPinKindName(i), i));
    return NuiCombo(jEntries, NuiBind(ATL_BIND_KIND_SEL));
}

json AtlBuildWindow()
{
    json jCanvas = NuiDrawList(NuiSpacer(), JsonBool(FALSE), NuiBind(ATL_BIND_DRAW));
    jCanvas = NuiWidth(jCanvas, ATL_CANVAS);
    jCanvas = NuiHeight(jCanvas, ATL_CANVAS);

    json jNav = JsonArray();
    json jPrev = NuiEnabled(NuiId(NuiButton(JsonString("<")), ATL_BTN_PREV), NuiBind(ATL_BIND_PREV_ENA));
    json jNext = NuiEnabled(NuiId(NuiButton(JsonString(">")), ATL_BTN_NEXT), NuiBind(ATL_BIND_NEXT_ENA));
    jNav = JsonArrayInsert(jNav, NuiWidth(jPrev, 34.0));
    jNav = JsonArrayInsert(jNav, NuiLabel(NuiBind(ATL_BIND_AREA_NAME), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE)));
    jNav = JsonArrayInsert(jNav, NuiWidth(jNext, 34.0));

    json jPinCell = JsonArray();
    json jPinLabel = NuiLabel(NuiBind(ATL_BIND_PIN_LABEL), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jPinLabel = NuiForegroundColor(jPinLabel, NuiBind(ATL_BIND_PIN_COLOR));
    jPinCell = JsonArrayInsert(jPinCell, NuiListTemplateCell(jPinLabel, 0.0, TRUE));
    jPinCell = JsonArrayInsert(jPinCell, NuiListTemplateCell(NuiId(NuiButton(JsonString("X")), ATL_BTN_PIN_DEL), 28.0, FALSE));
    json jPinList = NuiList(jPinCell, NuiBind(ATL_BIND_PIN_COUNT), 24.0);

    json jKindRow = JsonArray();
    jKindRow = JsonArrayInsert(jKindRow, AtlKindCombo());

    json jNoteRow = JsonArray();
    jNoteRow = JsonArrayInsert(jNoteRow, NuiTextEdit(JsonString("Notatka na marginesie..."), NuiBind(ATL_BIND_NOTE), ATL_NOTE_MAX, FALSE));

    json jPlaceBtn = NuiEnabled(NuiId(NuiButton(JsonString("Zaznacz miejsce")), ATL_BTN_PLACE), NuiBind(ATL_BIND_PLACE_ENA));
    json jShareBtn = NuiEnabled(NuiId(NuiButton(JsonString("Przerysuj dla towarzysza")), ATL_BTN_SHARE), NuiBind(ATL_BIND_SHARE_ENA));

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, NuiId(NuiButton(JsonString("Dolej atramentu")), ATL_BTN_VIAL));
    jBtnRow = JsonArrayInsert(jBtnRow, NuiId(NuiButton(JsonString("Zamknij")), ATL_BTN_CLOSE));

    json jPanel = JsonArray();
    jPanel = JsonArrayInsert(jPanel, NuiRow(jNav));
    jPanel = JsonArrayInsert(jPanel, NuiLabel(NuiBind(ATL_BIND_STATS), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE)));
    jPanel = JsonArrayInsert(jPanel, NuiLabel(NuiBind(ATL_BIND_TIER), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE)));
    jPanel = JsonArrayInsert(jPanel, NuiLabel(NuiBind(ATL_BIND_INK), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE)));
    jPanel = JsonArrayInsert(jPanel, NuiRow(jKindRow));
    jPanel = JsonArrayInsert(jPanel, NuiRow(jNoteRow));
    jPanel = JsonArrayInsert(jPanel, jPlaceBtn);
    jPanel = JsonArrayInsert(jPanel, jPinList);
    jPanel = JsonArrayInsert(jPanel, jShareBtn);
    jPanel = JsonArrayInsert(jPanel, NuiRow(jBtnRow));

    json jPanelCol = NuiWidth(NuiCol(jPanel), ATL_PANEL_W);

    json jRoot = JsonArray();
    jRoot = JsonArrayInsert(jRoot, jCanvas);
    jRoot = JsonArrayInsert(jRoot, jPanelCol);

    return NuiWindow(NuiRow(jRoot), NuiBind(ATL_BIND_WIN_TITLE), NuiRect(-1.0, -1.0, ATL_WIN_W, ATL_WIN_H),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(TRUE), JsonBool(FALSE), JsonBool(FALSE));
}

string AtlAreaDisplayName(json jMeta, string sArea)
{
    if(JsonGetType(jMeta) == JSON_TYPE_NULL) return sArea;
    return JsonGetString(JsonObjectGet(jMeta, "name"));
}

void AtlRefresh(object oPC, int nToken)
{
    string sArea = GetLocalString(oPC, ATL_LVAR_VIEW_AREA);
    json jMeta = AtlGetAreaMeta(sArea);
    json jPins = AtlGetPins(oPC, sArea);
    SetLocalJson(oPC, ATL_LVAR_PINS, jPins);

    NuiSetBind(oPC, nToken, ATL_BIND_DRAW, AtlBuildDrawList(oPC, sArea, jMeta, jPins));
    NuiSetBind(oPC, nToken, ATL_BIND_AREA_NAME, JsonString(AtlAreaDisplayName(jMeta, sArea)));

    int nPct = AtlGetCoveragePct(oPC, sArea);
    NuiSetBind(oPC, nToken, ATL_BIND_STATS, JsonString("Skartowane: " + IntToString(nPct) + "%"));
    NuiSetBind(oPC, nToken, ATL_BIND_TIER, JsonString(AtlTierName(AtlPctToTier(nPct))));

    object oWell = AtlGetInkwell(oPC);
    string sInk = GetIsObjectValid(oWell)
        ? "Atrament: " + IntToString(AtlGetInk(oPC)) + " / " + IntToString(ATL_INK_MAX)
        : "Brak kalamarza";
    NuiSetBind(oPC, nToken, ATL_BIND_INK, JsonString(sInk));

    int nPinCount = JsonGetLength(jPins);
    json jLabels = JsonArray();
    json jColors = JsonArray();
    int i;
    for(i = 0; i < nPinCount; i++)
    {
        json jPin = JsonArrayGet(jPins, i);
        int nKind = JsonGetInt(JsonObjectGet(jPin, "kind"));
        string sNote = JsonGetString(JsonObjectGet(jPin, "note"));
        string sLabel = "[" + AtlPinGlyph(nKind) + "] " + AtlPinKindName(nKind);
        if(sNote != "") sLabel += ": " + sNote;
        jLabels = JsonArrayInsert(jLabels, JsonString(sLabel));
        jColors = JsonArrayInsert(jColors, AtlPinColor(nKind));
    }
    NuiSetBind(oPC, nToken, ATL_BIND_PIN_COUNT, JsonInt(nPinCount));
    NuiSetBind(oPC, nToken, ATL_BIND_PIN_LABEL, jLabels);
    NuiSetBind(oPC, nToken, ATL_BIND_PIN_COLOR, jColors);

    int bHere = GetResRef(GetArea(oPC)) == sArea;
    NuiSetBind(oPC, nToken, ATL_BIND_PLACE_ENA,
        JsonBool(bHere && nPinCount < ATL_MAX_PINS && AtlGetInk(oPC) >= ATL_INK_PER_PIN));
    NuiSetBind(oPC, nToken, ATL_BIND_SHARE_ENA, JsonBool(AtlGetInk(oPC) >= ATL_INK_PER_SHARE && nPct > 0));

    json jAreas = GetLocalJson(oPC, ATL_LVAR_AREAS);
    int nIdx = 0;
    int nCount = JsonGetLength(jAreas);
    for(i = 0; i < nCount; i++)
        if(JsonGetString(JsonArrayGet(jAreas, i)) == sArea) nIdx = i;
    NuiSetBind(oPC, nToken, ATL_BIND_PREV_ENA, JsonBool(nIdx > 0));
    NuiSetBind(oPC, nToken, ATL_BIND_NEXT_ENA, JsonBool(nIdx < nCount - 1));
}

void AtlOpen(object oPC)
{
    int nOld = NuiFindWindow(oPC, ATL_WINDOW);
    if(nOld != 0) NuiDestroy(oPC, nOld);

    string sHere = GetResRef(GetArea(oPC));
    json jAreas = AtlListChartedAreas(oPC);
    int bKnown = FALSE;
    int i;
    for(i = 0; i < JsonGetLength(jAreas); i++)
        if(JsonGetString(JsonArrayGet(jAreas, i)) == sHere) bKnown = TRUE;
    if(!bKnown && JsonGetType(AtlGetAreaMeta(sHere)) != JSON_TYPE_NULL)
        jAreas = JsonArrayInsert(jAreas, JsonString(sHere), 0);

    if(JsonGetLength(jAreas) == 0)
    {
        AtlMsg(oPC, "Pergamin jest czysty. Ruszaj w droge - kazdy krok zostawi slad atramentu.");
        return;
    }

    SetLocalJson(oPC, ATL_LVAR_AREAS, jAreas);
    SetLocalString(oPC, ATL_LVAR_VIEW_AREA, JsonGetString(JsonArrayGet(jAreas, 0)));
    if(JsonGetString(JsonArrayGet(jAreas, 0)) != sHere)
        for(i = 0; i < JsonGetLength(jAreas); i++)
            if(JsonGetString(JsonArrayGet(jAreas, i)) == sHere)
                SetLocalString(oPC, ATL_LVAR_VIEW_AREA, sHere);

    int nToken = NuiCreate(oPC, AtlBuildWindow(), ATL_WINDOW, ATL_EV_SCRIPT);
    NuiSetBind(oPC, nToken, ATL_BIND_WIN_TITLE, JsonString("Atlas Wedrowca"));
    NuiSetBind(oPC, nToken, ATL_BIND_KIND_SEL, JsonInt(ATL_PIN_NOTE));
    NuiSetBind(oPC, nToken, ATL_BIND_NOTE, JsonString(""));
    AtlRefresh(oPC, nToken);
}

// ----------------------------------------------------------------
// Targeting
// ----------------------------------------------------------------

void AtlBeginTarget(object oPC, int nMode, int nObjectTypes)
{
    SetLocalInt(oPC, ATL_LVAR_TARGET_MODE, nMode);
    EnterTargetingMode(oPC, nObjectTypes);
}

void AtlHandlePinTarget(object oPC)
{
    object oArea = GetArea(oPC);
    string sArea = GetResRef(oArea);
    vector vPos = GetTargetingModeSelectedPosition();
    float fW = GetAreaSize(AREA_WIDTH, oArea) * ATL_TILE_SIZE;
    float fH = GetAreaSize(AREA_HEIGHT, oArea) * ATL_TILE_SIZE;
    if(vPos.x < 0.0 || vPos.y < 0.0 || vPos.x > fW || vPos.y > fH) return;

    if(AtlCountPins(oPC, sArea) >= ATL_MAX_PINS)
    {
        AtlMsg(oPC, "Na tym pergaminie nie zostalo miejsca na kolejne znaki.");
        return;
    }
    if(!AtlSpendInk(oPC, ATL_INK_PER_PIN))
    {
        AtlMsg(oPC, "Brakuje atramentu na nowy znak.");
        return;
    }

    int nKind = GetLocalInt(oPC, ATL_LVAR_PEND_KIND);
    AtlAddPin(oPC, sArea, vPos.x, vPos.y, nKind, GetLocalString(oPC, ATL_LVAR_PEND_NOTE));
    AtlMsg(oPC, "Znak \"" + AtlPinKindName(nKind) + "\" wsiaka w pergamin.");
}

void AtlHandleShareTarget(object oPC)
{
    object oTarget = GetTargetingModeSelectedObject();
    if(!GetIsObjectValid(oTarget) || !GetIsPC(oTarget) || oTarget == oPC)
    {
        AtlMsg(oPC, "Mape mozna przerysowac tylko dla innego wedrowca.");
        return;
    }
    if(GetArea(oTarget) != GetArea(oPC) || GetDistanceBetween(oPC, oTarget) > ATL_SHARE_RANGE)
    {
        AtlMsg(oPC, "Towarzysz musi stac tuz obok, by zajrzec ci przez ramie.");
        return;
    }
    string sArea = GetLocalString(oPC, ATL_LVAR_VIEW_AREA);
    if(!AtlSpendInk(oPC, ATL_INK_PER_SHARE))
    {
        AtlMsg(oPC, "Brakuje atramentu na przerysowanie mapy.");
        return;
    }

    AtlCreateTables(oTarget);
    int nCopied = AtlCopyCells(oPC, oTarget, sArea);
    AtlMsg(oPC, "Przerysowujesz " + IntToString(nCopied) + " pol dla " + GetName(oTarget) + ".");
    AtlMsg(oTarget, GetName(oPC) + " podaje ci kopie mapy. Obce wspomnienia - blakna szybciej niz wlasne.");
}

void AtlHandleVialTarget(object oPC)
{
    object oVial = GetTargetingModeSelectedObject();
    if(!GetIsObjectValid(oVial) || GetTag(oVial) != ATL_TAG_VIAL || GetItemPossessor(oVial) != oPC)
    {
        AtlMsg(oPC, "To nie jest flakonik atramentu.");
        return;
    }
    int nAdded = AtlAddInk(oPC, ATL_VIAL_INK);
    if(nAdded <= 0)
    {
        AtlMsg(oPC, "Kalamarz jest juz pelny albo go nie masz.");
        return;
    }
    DestroyObject(oVial);
    AtlMsg(oPC, "Czarny jak smola atrament wypelnia kalamarz. (+" + IntToString(nAdded) + ")");
}

void AtlOnPlayerTarget(object oPC)
{
    int nMode = GetLocalInt(oPC, ATL_LVAR_TARGET_MODE);
    DeleteLocalInt(oPC, ATL_LVAR_TARGET_MODE);
    if(nMode == ATL_MODE_NONE) return;

    if(nMode == ATL_MODE_PIN)        AtlHandlePinTarget(oPC);
    else if(nMode == ATL_MODE_SHARE) AtlHandleShareTarget(oPC);
    else if(nMode == ATL_MODE_VIAL)  AtlHandleVialTarget(oPC);

    int nToken = NuiFindWindow(oPC, ATL_WINDOW);
    if(nToken != 0) AtlRefresh(oPC, nToken);
}

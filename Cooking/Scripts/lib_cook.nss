#include "lib_cook_def"

// ----------------------------------------------------------------
// Internal helpers
// ----------------------------------------------------------------

json CookInitSlots()
{
    json jSlots = JsonArray();
    int i;
    for(i = 0; i < COOK_MAX_SLOTS; i++)
        jSlots = JsonArrayInsert(jSlots, JsonNull());
    return jSlots;
}

// ----------------------------------------------------------------
// Window layout builders
// ----------------------------------------------------------------

json CookBuildSlotGrid(object oPC)
{
    float fSlotSz = GetNuiScaleDimension(oPC, 64.0);
    int i;

    json jRow0 = JsonArray();
    json jRow1 = JsonArray();

    for(i = 0; i < COOK_MAX_SLOTS; i++)
    {
        string sId  = COOK_BTN_SLOT + IntToString(i);
        string sImg = COOK_BIND_SLOT_IMG + IntToString(i);
        string sTip = COOK_BIND_SLOT_TIP + IntToString(i);
        string sEna = COOK_BIND_SLOT_ENA + IntToString(i);

        json jBtn = NuiButtonImage(NuiBind(sImg));
        jBtn = NuiId(jBtn, sId);
        jBtn = NuiWidth(jBtn, fSlotSz);
        jBtn = NuiHeight(jBtn, fSlotSz);
        jBtn = NuiTooltip(jBtn, NuiBind(sTip));
        jBtn = NuiEnabled(jBtn, NuiBind(sEna));

        if(i < 3)
            jRow0 = JsonArrayInsert(jRow0, jBtn);
        else
            jRow1 = JsonArrayInsert(jRow1, jBtn);
    }

    json jSpacer = NuiSpacer();
    json jTop    = JsonArray();
    jTop = JsonArrayInsert(jTop, jSpacer);
    jTop = JsonArrayInsert(jTop, NuiRow(jRow0));
    jTop = JsonArrayInsert(jTop, NuiRow(jRow1));
    jTop = JsonArrayInsert(jTop, jSpacer);
    return NuiCol(jTop);
}

json CookBuildRecipePanel(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, 26.0);

    json jHeader = NuiLabel(NuiBind(COOK_BIND_REC_HEADER), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jHeader = NuiHeight(jHeader, fBtnH);
    jHeader = NuiStyleForegroundColor(jHeader, NuiBind(COOK_BIND_REC_COLOR));

    float fDescH = GetNuiScaleDimension(oPC, 80.0);
    json jDesc = NuiGroup(NuiText(NuiBind(COOK_BIND_REC_DESC), FALSE), TRUE, NUI_SCROLLBARS_NONE);
    jDesc = NuiHeight(jDesc, fDescH);

    json jEff = NuiLabel(NuiBind(COOK_BIND_REC_EFF), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jEff = NuiHeight(jEff, fBtnH);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jHeader);
    jCol = JsonArrayInsert(jCol, jDesc);
    jCol = JsonArrayInsert(jCol, jEff);
    return NuiCol(jCol);
}

void CookCreateWindow(object oPC)
{
    if(NuiFindWindow(oPC, COOK_WINDOW) != 0)
    {
        NuiSetGroupLayout(oPC, NuiFindWindow(oPC, COOK_WINDOW), "cook_grp_main",
            CookBuildRecipePanel(oPC));
        FeedSlots(oPC, NuiFindWindow(oPC, COOK_WINDOW));
        return;
    }

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - GetNuiScaleDimension(oPC, COOK_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - GetNuiScaleDimension(oPC, COOK_H)) / 2.0;
    json jGeom = NuiRect(fCX, fCY, GetNuiScaleDimension(oPC, COOK_W), GetNuiScaleDimension(oPC, COOK_H));

    float fBtnH = GetNuiScaleDimension(oPC, 30.0);

    // ---- Title bar ----
    json jTitleLbl = NuiLabel(JsonString("Gotowanie przy Ognisku"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTitleLbl = NuiHeight(jTitleLbl, fBtnH);

    json jCloseBtn = NuiButton(JsonString("X"));
    jCloseBtn = NuiId(jCloseBtn, COOK_BTN_CLOSE);
    jCloseBtn = NuiWidth(jCloseBtn, GetNuiScaleDimension(oPC, 32.0));
    jCloseBtn = NuiHeight(jCloseBtn, fBtnH);

    json jTitleRow = JsonArray();
    jTitleRow = JsonArrayInsert(jTitleRow, jTitleLbl);
    jTitleRow = JsonArrayInsert(jTitleRow, NuiSpacer());
    jTitleRow = JsonArrayInsert(jTitleRow, jCloseBtn);

    // ---- Section header: Składniki ----
    json jIngLbl = NuiLabel(JsonString("Składniki (kliknij slot, by dodać z ekwipunku):"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jIngLbl = NuiHeight(jIngLbl, GetNuiScaleDimension(oPC, 22.0));

    // ---- Ingredient slots grid ----
    json jSlotGrid = CookBuildSlotGrid(oPC);

    // ---- Separator label ----
    json jSep = NuiLabel(JsonString("— Zidentyfikowana receptura —"),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jSep = NuiHeight(jSep, GetNuiScaleDimension(oPC, 22.0));

    // ---- Recipe recognition panel (swappable group) ----
    json jRecipeGrp = NuiGroup(CookBuildRecipePanel(oPC), FALSE, NUI_SCROLLBARS_NONE);
    jRecipeGrp = NuiId(jRecipeGrp, "cook_grp_main");
    jRecipeGrp = NuiHeight(jRecipeGrp, GetNuiScaleDimension(oPC, 155.0));

    // ---- Bottom action bar ----
    json jClearBtn = NuiButton(JsonString("Oczyść"));
    jClearBtn = NuiId(jClearBtn, COOK_BTN_CLEAR);
    jClearBtn = NuiWidth(jClearBtn, GetNuiScaleDimension(oPC, 90.0));
    jClearBtn = NuiHeight(jClearBtn, fBtnH);

    json jRecipesBtn = NuiButton(JsonString("Przepisy"));
    jRecipesBtn = NuiId(jRecipesBtn, COOK_BTN_RECIPES);
    jRecipesBtn = NuiWidth(jRecipesBtn, GetNuiScaleDimension(oPC, 90.0));
    jRecipesBtn = NuiHeight(jRecipesBtn, fBtnH);

    json jCookBtn = NuiButton(JsonString("Gotuj!"));
    jCookBtn = NuiId(jCookBtn, COOK_BTN_COOK);
    jCookBtn = NuiEnabled(jCookBtn, NuiBind(COOK_BIND_COOK_ENA));
    jCookBtn = NuiWidth(jCookBtn, GetNuiScaleDimension(oPC, 90.0));
    jCookBtn = NuiHeight(jCookBtn, fBtnH);

    json jBotRow = JsonArray();
    jBotRow = JsonArrayInsert(jBotRow, jClearBtn);
    jBotRow = JsonArrayInsert(jBotRow, NuiSpacer());
    jBotRow = JsonArrayInsert(jBotRow, jRecipesBtn);
    jBotRow = JsonArrayInsert(jBotRow, NuiSpacer());
    jBotRow = JsonArrayInsert(jBotRow, jCookBtn);

    // ---- Assemble root column ----
    json jRoot = JsonArray();
    jRoot = JsonArrayInsert(jRoot, NuiRow(jTitleRow));
    jRoot = JsonArrayInsert(jRoot, jIngLbl);
    jRoot = JsonArrayInsert(jRoot, jSlotGrid);
    jRoot = JsonArrayInsert(jRoot, jSep);
    jRoot = JsonArrayInsert(jRoot, jRecipeGrp);
    jRoot = JsonArrayInsert(jRoot, NuiSpacer());
    jRoot = JsonArrayInsert(jRoot, NuiRow(jBotRow));

    // ---- Wrap in side spacers for horizontal centering ----
    json jSide    = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    float fInnerW = GetNuiScaleDimension(oPC, 460.0);
    json jOuter   = JsonArray();
    jOuter = JsonArrayInsert(jOuter, jSide);
    jOuter = JsonArrayInsert(jOuter, NuiWidth(NuiCol(jRoot), fInnerW));
    jOuter = JsonArrayInsert(jOuter, jSide);

    json jWin = NuiWindow(
        NuiRow(jOuter),
        JsonBool(FALSE),
        NuiBind(COOK_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE));

    // Initialise slots state
    SetLocalJson(oPC, COOK_LVAR_SLOTS, CookInitSlots());
    SetLocalInt (oPC, COOK_LVAR_MATCH_ID, -1);
    SetLocalInt (oPC, COOK_LVAR_TARGETING, -1);

    int nToken = NuiCreate(oPC, jWin, COOK_WINDOW, COOK_EV_SCRIPT);
    NuiSetBind(oPC, nToken, COOK_WIN_GEOM, jGeom);

    FeedSlots(oPC, nToken);
    FeedRecipePanel(oPC, nToken);
}

// ----------------------------------------------------------------
// Feed: ingredient slots
// ----------------------------------------------------------------

void FeedSlots(object oPC, int nToken)
{
    json jSlots = GetLocalJson(oPC, COOK_LVAR_SLOTS);
    int i;
    for(i = 0; i < COOK_MAX_SLOTS; i++)
    {
        string sImg = COOK_BIND_SLOT_IMG + IntToString(i);
        string sTip = COOK_BIND_SLOT_TIP + IntToString(i);
        string sEna = COOK_BIND_SLOT_ENA + IntToString(i);

        json jSlot = JsonArrayGet(jSlots, i);
        if(JsonGetType(jSlot) != JSON_TYPE_NULL)
        {
            string sIcon = JsonGetString(JsonObjectGet(jSlot, "icon"));
            string sName = JsonGetString(JsonObjectGet(jSlot, "name"));
            NuiSetBind(oPC, nToken, sImg, JsonString(sIcon));
            NuiSetBind(oPC, nToken, sTip, JsonString(sName + " (kliknij, by usunąć)"));
            NuiSetBind(oPC, nToken, sEna, JsonBool(TRUE));
        }
        else
        {
            NuiSetBind(oPC, nToken, sImg, JsonString(COOK_ICON_EMPTY));
            NuiSetBind(oPC, nToken, sTip, JsonString("Pusty slot — kliknij, by dodać składnik"));
            NuiSetBind(oPC, nToken, sEna, JsonBool(TRUE));
        }
    }
}

// ----------------------------------------------------------------
// Feed: recipe recognition panel
// ----------------------------------------------------------------

void FeedRecipePanel(object oPC, int nToken)
{
    int nMatchId = CookGetMatchedRecipeId(oPC);
    SetLocalInt(oPC, COOK_LVAR_MATCH_ID, nMatchId);

    if(nMatchId < 0)
    {
        NuiSetBind(oPC, nToken, COOK_BIND_REC_HEADER, JsonString("Nieznana kombinacja"));
        NuiSetBind(oPC, nToken, COOK_BIND_REC_DESC,   JsonString("Połóż składniki na stosie, by sprawdzić, czy dają znany przepis."));
        NuiSetBind(oPC, nToken, COOK_BIND_REC_EFF,    JsonString(""));
        NuiSetBind(oPC, nToken, COOK_BIND_REC_COLOR,  NuiColor(160, 160, 160));
        NuiSetBind(oPC, nToken, COOK_BIND_COOK_ENA,   JsonBool(FALSE));
        return;
    }

    json jR = CookGetRecipeById(nMatchId);
    NuiSetBind(oPC, nToken, COOK_BIND_REC_HEADER, JsonObjectGet(jR, "name"));
    NuiSetBind(oPC, nToken, COOK_BIND_REC_DESC,   JsonObjectGet(jR, "desc"));
    NuiSetBind(oPC, nToken, COOK_BIND_REC_EFF,    JsonObjectGet(jR, "eff_label"));
    NuiSetBind(oPC, nToken, COOK_BIND_REC_COLOR,  NuiColor(255, 210, 100));
    NuiSetBind(oPC, nToken, COOK_BIND_COOK_ENA,   JsonBool(TRUE));
}

// ----------------------------------------------------------------
// Slot operations
// ----------------------------------------------------------------

// Returns all items to inventory and resets slot array.
void CookClearSlots(object oPC, int nToken)
{
    json jSlots = GetLocalJson(oPC, COOK_LVAR_SLOTS);
    int i;
    for(i = 0; i < COOK_MAX_SLOTS; i++)
    {
        json jSlot = JsonArrayGet(jSlots, i);
        if(JsonGetType(jSlot) == JSON_TYPE_NULL) continue;
        json jObjJson = JsonObjectGet(jSlot, "obj_json");
        JsonToObject(jObjJson, GetLocation(oPC), oPC, TRUE);
    }
    SetLocalJson(oPC, COOK_LVAR_SLOTS, CookInitSlots());
    if(nToken != 0)
    {
        FeedSlots(oPC, nToken);
        FeedRecipePanel(oPC, nToken);
    }
}

// Removes a filled slot's item back to inventory and clears that slot.
void CookRemoveSlot(object oPC, int nToken, int nIdx)
{
    json jSlots = GetLocalJson(oPC, COOK_LVAR_SLOTS);
    json jSlot  = JsonArrayGet(jSlots, nIdx);
    if(JsonGetType(jSlot) == JSON_TYPE_NULL) return;

    json jObjJson = JsonObjectGet(jSlot, "obj_json");
    JsonToObject(jObjJson, GetLocation(oPC), oPC, TRUE);

    jSlots = JsonArraySet(jSlots, nIdx, JsonNull());
    SetLocalJson(oPC, COOK_LVAR_SLOTS, jSlots);

    FeedSlots(oPC, nToken);
    FeedRecipePanel(oPC, nToken);
}

// Adds a targeted item to the first empty slot.  Called from sys_on_target.
void CookOnPlayerTarget(object oPC)
{
    int nToken = NuiFindWindow(oPC, COOK_WINDOW);
    if(nToken == 0) return;

    SetLocalInt(oPC, COOK_LVAR_TARGETING, -1);

    object oItem = GetTargetingModeSelectedObject();
    if(!GetIsObjectValid(oItem) || GetItemPossessor(oItem) != oPC)
    {
        SendMessageToPC(oPC, "[Gotowanie] Możesz dodawać tylko przedmioty ze swojego ekwipunku.");
        return;
    }

    // Find first empty slot
    json jSlots = GetLocalJson(oPC, COOK_LVAR_SLOTS);
    int nEmpty = -1;
    int i;
    for(i = 0; i < COOK_MAX_SLOTS; i++)
    {
        if(JsonGetType(JsonArrayGet(jSlots, i)) == JSON_TYPE_NULL) { nEmpty = i; break; }
    }
    if(nEmpty < 0)
    {
        SendMessageToPC(oPC, "[Gotowanie] Wszystkie sloty są już zajęte. Oczyść, by zacząć od nowa.");
        return;
    }

    string sTag  = GetTag(oItem);
    string sName = GetName(oItem);
    string sIcon = Get2DAString("baseitems", "DefaultIcon", GetBaseItemType(oItem));
    json jObjJson = ObjectToJson(oItem, TRUE);

    json jSlot = JsonObject();
    jSlot = JsonObjectSet(jSlot, "tag",      JsonString(sTag));
    jSlot = JsonObjectSet(jSlot, "name",     JsonString(sName));
    jSlot = JsonObjectSet(jSlot, "icon",     JsonString(sIcon));
    jSlot = JsonObjectSet(jSlot, "obj_json", jObjJson);

    jSlots = JsonArraySet(jSlots, nEmpty, jSlot);
    SetLocalJson(oPC, COOK_LVAR_SLOTS, jSlots);

    DestroyObject(oItem);

    FeedSlots(oPC, nToken);
    FeedRecipePanel(oPC, nToken);
}

// ----------------------------------------------------------------
// Recipe book popup
// ----------------------------------------------------------------

void CookCreateRecipePopup(object oPC)
{
    if(NuiFindWindow(oPC, COOK_WIN_RECIPES) != 0)
    {
        NuiDestroy(oPC, NuiFindWindow(oPC, COOK_WIN_RECIPES));
        return;
    }

    float fW    = GetNuiScaleDimension(oPC, 440.0);
    float fH    = GetNuiScaleDimension(oPC, 340.0);
    float fRowH = GetNuiScaleDimension(oPC, 50.0);
    float fX    = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - fW) / 2.0;
    float fY    = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - fH) / 2.0 + GetNuiScaleDimension(oPC, 80.0);

    // Recipe book uses a NuiList
    // Each row: recipe name (top) + ingredient list (bottom), two lines
    json jNameLbl = NuiLabel(NuiBind(COOK_BIND_BOOK_NAME), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    json jIngLbl  = NuiLabel(NuiBind(COOK_BIND_BOOK_ING),  JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_BOTTOM));
    jIngLbl = NuiStyleForegroundColor(jIngLbl, NuiColor(180, 180, 180));

    json jEffLbl  = NuiLabel(NuiBind(COOK_BIND_BOOK_EFF),  JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_BOTTOM));
    jEffLbl = NuiStyleForegroundColor(jEffLbl, NuiColor(255, 210, 100));

    json jCellCol = JsonArray();
    jCellCol = JsonArrayInsert(jCellCol, jNameLbl);
    jCellCol = JsonArrayInsert(jCellCol, jIngLbl);
    jCellCol = JsonArrayInsert(jCellCol, jEffLbl);

    json jCell = NuiGroup(NuiCol(jCellCol), FALSE, NUI_SCROLLBARS_NONE);
    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind("cook_book_count"), fRowH);
    jList = NuiHeight(jList, GetNuiScaleDimension(oPC, 240.0));

    json jCloseBtn = NuiButton(JsonString("Zamknij"));
    jCloseBtn = NuiId(jCloseBtn, COOK_BTN_BOOK_CLOSE);
    jCloseBtn = NuiWidth(jCloseBtn, GetNuiScaleDimension(oPC, 100.0));
    jCloseBtn = NuiHeight(jCloseBtn, GetNuiScaleDimension(oPC, 28.0));

    json jBotRow = JsonArray();
    jBotRow = JsonArrayInsert(jBotRow, NuiSpacer());
    jBotRow = JsonArrayInsert(jBotRow, jCloseBtn);
    jBotRow = JsonArrayInsert(jBotRow, NuiSpacer());

    json jRoot = JsonArray();
    jRoot = JsonArrayInsert(jRoot, jList);
    jRoot = JsonArrayInsert(jRoot, NuiRow(jBotRow));

    json jWin = NuiWindow(
        NuiCol(jRoot),
        JsonString("Znane Receptury"),
        NuiRect(fX, fY, fW, fH),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(TRUE),
        JsonBool(FALSE), JsonBool(TRUE));

    int nPopToken = NuiCreate(oPC, jWin, COOK_WIN_RECIPES, COOK_EV_SCRIPT);

    CookFeedRecipePopup(oPC, nPopToken);
}

void CookFeedRecipePopup(object oPC, int nToken)
{
    json jDiscIds = CookGetDiscoveredIds(oPC);
    int nDisc = JsonGetLength(jDiscIds);

    json jNames = JsonArray();
    json jIngs  = JsonArray();
    json jEffs  = JsonArray();

    int i;
    for(i = 0; i < nDisc; i++)
    {
        int nId   = JsonGetInt(JsonArrayGet(jDiscIds, i));
        json jR   = CookGetRecipeById(nId);
        if(JsonGetType(jR) == JSON_TYPE_NULL) continue;
        jNames = JsonArrayInsert(jNames, JsonObjectGet(jR, "name"));
        jIngs  = JsonArrayInsert(jIngs,  JsonObjectGet(jR, "ing_label"));
        jEffs  = JsonArrayInsert(jEffs,  JsonObjectGet(jR, "eff_label"));
    }

    if(nDisc == 0)
    {
        jNames = JsonArrayInsert(jNames, JsonString("Żadnych receptur nie odkryto jeszcze."));
        jIngs  = JsonArrayInsert(jIngs,  JsonString(""));
        jEffs  = JsonArrayInsert(jEffs,  JsonString(""));
        nDisc  = 1;
    }

    NuiSetBind(oPC, nToken, COOK_BIND_BOOK_NAME, jNames);
    NuiSetBind(oPC, nToken, COOK_BIND_BOOK_ING,  jIngs);
    NuiSetBind(oPC, nToken, COOK_BIND_BOOK_EFF,  jEffs);
    NuiSetBind(oPC, nToken, "cook_book_count",   JsonInt(nDisc));
}

#include "lib_rseal_def"

void RsealFeedGrid(object oPC, int nToken);
void RsealCheckWin(object oPC, int nToken);

// ---- DrawList for the 3x3 grid ----
// Builds all amber pipe-segment draw items. Visibility is controlled per cell
// via NuiBind booleans (RSEAL_BIND_LINE_{dir}{idx}); positions are baked in.
json RsealBuildDrawList(object oPC)
{
    json  jDl       = JsonArray();
    float fCS       = GetNuiScaleDimension(oPC, RSEAL_CELL);
    float fHS       = GetNuiScaleDimension(oPC, RSEAL_CELL * 0.5);
    float fLW       = GetNuiScaleDimension(oPC, RSEAL_LINE_W);
    float fBW       = GetNuiScaleDimension(oPC, 1.5);
    float fDS       = GetNuiScaleDimension(oPC, 9.0);

    json jLineCol   = NuiColor(200, 165,  70);  // amber rune glow
    json jBorderCol = NuiColor( 55,  48,  38);  // dark carved stone
    json jDotCol    = NuiColor(220, 190, 100);  // bright node center

    int i;
    for(i = 0; i < 9; i++)
    {
        int   nCol  = i % 3;
        int   nRow  = i / 3;
        float fX    = IntToFloat(nCol) * fCS;
        float fY    = IntToFloat(nRow) * fCS;
        float fCX   = fX + fHS;
        float fCY   = fY + fHS;
        string sIdx = IntToString(i);

        // Stone cell border (drawn behind the button texture)
        jDl = JsonArrayInsert(jDl, NuiDrawListRect(
            JsonBool(TRUE),
            NuiRect(fX, fY, fCS, fCS),
            JsonBool(FALSE), fBW, jBorderCol,
            NUI_DRAW_LIST_ITEM_ORDER_BEFORE,
            NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));

        // Central node dot (always visible — marks the tile connection hub)
        jDl = JsonArrayInsert(jDl, NuiDrawListRect(
            JsonBool(TRUE),
            NuiRect(fCX - fDS / 2.0, fCY - fDS / 2.0, fDS, fDS),
            JsonBool(TRUE), 1.0, jDotCol,
            NUI_DRAW_LIST_ITEM_ORDER_AFTER,
            NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));

        // North pipe segment
        jDl = JsonArrayInsert(jDl, NuiDrawListLine(
            NuiBind(RSEAL_BIND_LINE_N + sIdx),
            NuiVec2(fCX, fCY - fHS),
            NuiVec2(fCX, fCY),
            fLW, jLineCol,
            NUI_DRAW_LIST_ITEM_ORDER_AFTER,
            NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));

        // East pipe segment
        jDl = JsonArrayInsert(jDl, NuiDrawListLine(
            NuiBind(RSEAL_BIND_LINE_E + sIdx),
            NuiVec2(fCX, fCY),
            NuiVec2(fCX + fHS, fCY),
            fLW, jLineCol,
            NUI_DRAW_LIST_ITEM_ORDER_AFTER,
            NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));

        // South pipe segment
        jDl = JsonArrayInsert(jDl, NuiDrawListLine(
            NuiBind(RSEAL_BIND_LINE_S + sIdx),
            NuiVec2(fCX, fCY),
            NuiVec2(fCX, fCY + fHS),
            fLW, jLineCol,
            NUI_DRAW_LIST_ITEM_ORDER_AFTER,
            NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));

        // West pipe segment
        jDl = JsonArrayInsert(jDl, NuiDrawListLine(
            NuiBind(RSEAL_BIND_LINE_W + sIdx),
            NuiVec2(fCX - fHS, fCY),
            NuiVec2(fCX, fCY),
            fLW, jLineCol,
            NUI_DRAW_LIST_ITEM_ORDER_AFTER,
            NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));
    }
    return jDl;
}

// ---- 3x3 clickable stone-tile grid ----
json RsealBuildGridLayout(object oPC)
{
    float fCS   = GetNuiScaleDimension(oPC, RSEAL_CELL);
    float fGrid = GetNuiScaleDimension(oPC, RSEAL_GRID);

    json jRows = JsonArray();
    int r;
    for(r = 0; r < 3; r++)
    {
        json jCols = JsonArray();
        int c;
        for(c = 0; c < 3; c++)
        {
            int  nIdx = r * 3 + c;
            json jBtn = NuiButton(JsonString(""));
            jBtn = NuiId(jBtn, RSEAL_BTN_TILE + IntToString(nIdx));
            jBtn = NuiWidth(jBtn, fCS);
            jBtn = NuiHeight(jBtn, fCS);
            jBtn = NuiTooltip(jBtn, JsonString("Kliknij, by obrocic rune"));
            jCols = JsonArrayInsert(jCols, jBtn);
        }
        jRows = JsonArrayInsert(jRows, NuiRow(jCols));
    }

    // DrawList on the grid group: pipe lines on top, borders behind
    json jGroup = NuiGroup(NuiCol(jRows), JsonBool(FALSE), NUI_SCROLLBARS_NONE);
    jGroup = NuiId(jGroup, RSEAL_GRP_GRID);
    jGroup = NuiWidth(jGroup, fGrid);
    jGroup = NuiHeight(jGroup, fGrid);
    jGroup = NuiDrawList(jGroup, JsonBool(TRUE), RsealBuildDrawList(oPC));
    return jGroup;
}

// ---- Window creation ----
void RsealOpenWindow(object oPC, object oSeal)
{
    if(NuiFindWindow(oPC, RSEAL_WIN) != 0)
        NuiDestroy(oPC, NuiFindWindow(oPC, RSEAL_WIN));

    int nPuzzle = RsealSelectPuzzle(oSeal);
    SetLocalObject(oPC, RSEAL_LVAR_SEAL,   oSeal);
    SetLocalInt   (oPC, RSEAL_LVAR_PUZZLE, nPuzzle);
    SetLocalJson  (oPC, RSEAL_LVAR_TILES,  RsealBuildInitialTiles(nPuzzle));

    float fBtnH   = GetNuiScaleDimension(oPC,  32.0);
    float fLblH   = GetNuiScaleDimension(oPC,  38.0);
    float fStatH  = GetNuiScaleDimension(oPC,  44.0);
    float fGrid   = GetNuiScaleDimension(oPC, RSEAL_GRID);

    // Title
    json jTitle = NuiLabel(
        JsonString("Pieczen Starozytnych"),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiHeight(jTitle, fLblH);

    // Puzzle flavor text (fed dynamically)
    json jDesc = NuiLabel(
        NuiBind(RSEAL_BIND_DESC),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jDesc = NuiHeight(jDesc, fLblH);

    // Grid centered with spacers on each side
    json jSide    = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    json jGridRow = JsonArray();
    jGridRow = JsonArrayInsert(jGridRow, jSide);
    jGridRow = JsonArrayInsert(jGridRow, RsealBuildGridLayout(oPC));
    jGridRow = JsonArrayInsert(jGridRow, jSide);

    // Status bar: adjacency match count, changes color on win
    json jStatus = NuiLabel(
        NuiBind(RSEAL_BIND_STATUS),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jStatus = NuiHeight(jStatus, fStatH);
    jStatus = NuiStyleForegroundColor(jStatus, NuiBind(RSEAL_BIND_STAT_COL));

    // Close button
    json jClose = NuiButton(JsonString("Zamknij"));
    jClose = NuiId(jClose, RSEAL_BTN_CLOSE);
    jClose = NuiWidth(jClose, GetNuiScaleDimension(oPC, 100.0));
    jClose = NuiHeight(jClose, fBtnH);

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());
    jBtnRow = JsonArrayInsert(jBtnRow, jClose);
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());

    // Assemble column
    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiRow(JsonArrayInsert(JsonArray(), jTitle)));
    jCol = JsonArrayInsert(jCol, NuiRow(JsonArrayInsert(JsonArray(), jDesc)));
    jCol = JsonArrayInsert(jCol, NuiRow(jGridRow));
    jCol = JsonArrayInsert(jCol, NuiRow(JsonArrayInsert(JsonArray(), jStatus)));
    jCol = JsonArrayInsert(jCol, NuiRow(jBtnRow));

    float fW = GetNuiScaleDimension(oPC, RSEAL_WIN_W);
    float fH = GetNuiScaleDimension(oPC, RSEAL_WIN_H);
    float fX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - fW) / 2.0;
    float fY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - fH) / 2.0;

    json jWin = NuiWindow(
        NuiCol(jCol),
        JsonBool(FALSE),
        NuiBind(RSEAL_WIN_GEOM),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(FALSE),
        JsonBool(TRUE),  JsonBool(FALSE));

    int nToken = NuiCreate(oPC, jWin, RSEAL_WIN, RSEAL_EV_SCRIPT);
    NuiSetBind(oPC, nToken, RSEAL_WIN_GEOM, NuiRect(fX, fY, fW, fH));
    RsealFeedGrid(oPC, nToken);
}

// ---- Feed tile bitmasks into NUI binds ----
void RsealFeedGrid(object oPC, int nToken)
{
    json jTiles  = GetLocalJson(oPC, RSEAL_LVAR_TILES);
    int  nCorrect = RsealCountCorrect(jTiles);
    int  nPuzzle  = GetLocalInt(oPC, RSEAL_LVAR_PUZZLE);

    int i;
    for(i = 0; i < 9; i++)
    {
        int    nTile = JsonGetInt(JsonArrayGet(jTiles, i));
        string sIdx  = IntToString(i);
        NuiSetBind(oPC, nToken, RSEAL_BIND_LINE_N + sIdx, JsonBool((nTile & RSEAL_N) != 0));
        NuiSetBind(oPC, nToken, RSEAL_BIND_LINE_E + sIdx, JsonBool((nTile & RSEAL_E) != 0));
        NuiSetBind(oPC, nToken, RSEAL_BIND_LINE_S + sIdx, JsonBool((nTile & RSEAL_S) != 0));
        NuiSetBind(oPC, nToken, RSEAL_BIND_LINE_W + sIdx, JsonBool((nTile & RSEAL_W) != 0));
    }

    // Flavor text per puzzle shape
    string sDesc;
    switch(nPuzzle)
    {
        case 0: sDesc = "Kamienne sigile czekaja na przebudzenie...";     break;
        case 1: sDesc = "Pradawna sciezka musi zostac odtworzona.";       break;
        case 2: sDesc = "Cztery ramiona szukaja serca mocy.";             break;
        case 3: sDesc = "Dwie rzeki musza spotkac sie u podstawy.";       break;
        case 4: sDesc = "Zygzakiem biegnie wedrowna rzeka mroku.";        break;
        default: sDesc = "Runy musza byc ulozone we wlasciwym porzadku."; break;
    }
    NuiSetBind(oPC, nToken, RSEAL_BIND_DESC, JsonString(sDesc));

    if(nCorrect == 12)
    {
        NuiSetBind(oPC, nToken, RSEAL_BIND_STATUS,   JsonString("Pieczen otwarta! (12/12)"));
        NuiSetBind(oPC, nToken, RSEAL_BIND_STAT_COL, NuiColor( 80, 220, 80));
    }
    else
    {
        NuiSetBind(oPC, nToken, RSEAL_BIND_STATUS,
            JsonString("Polaczenia: " + IntToString(nCorrect) + " / 12"));
        NuiSetBind(oPC, nToken, RSEAL_BIND_STAT_COL, NuiColor(200, 165, 70));
    }
}

// ---- Win handling ----
// Called when RsealCheckWin confirms all 12 adjacencies match
void RsealDoUnlock(object oPC, int nToken, object oSeal)
{
    NuiSetBind(oPC, nToken, RSEAL_BIND_DESC,
        JsonString("Pieczen krwi pulsuje slabo... i rozplywa sie w zmroku."));
    NuiSetBind(oPC, nToken, RSEAL_BIND_STATUS,   JsonString("PIECZEN OTWARTA"));
    NuiSetBind(oPC, nToken, RSEAL_BIND_STAT_COL, NuiColor(255, 240, 80));

    string sSealUUID = GetObjectUUID(oSeal);
    int    nPuzzle   = GetLocalInt(oPC, RSEAL_LVAR_PUZZLE);
    RsealMarkSolved(oPC, sSealUUID, nPuzzle);
    SetLocalInt(oSeal, "RSEAL_SOLVED", 1);

    // Unlock the physical container / placeable
    if(GetObjectType(oSeal) == OBJECT_TYPE_PLACEABLE)
    {
        SetLocked  (oSeal, FALSE);
        SetUseable (oSeal, TRUE);
    }

    int nSolveCount = RsealGetSolveCount(oPC);
    GiveXPToCreature(oPC, RSEAL_XP_REWARD);
    FloatingTextStringOnCreature(
        "Pieczen zlezana: +" + IntToString(RSEAL_XP_REWARD) + " PD. "
        "Lacznie rozwiazano: " + IntToString(nSolveCount) + ".",
        oPC, FALSE);

    // Auto-close the window after a brief moment so the player sees the message
    AssignCommand(oPC, DelayCommand(1.5,
        NuiDestroy(oPC, NuiFindWindow(oPC, RSEAL_WIN))));
}

void RsealCheckWin(object oPC, int nToken)
{
    json   jTiles = GetLocalJson(oPC, RSEAL_LVAR_TILES);
    if(RsealCountCorrect(jTiles) != 12) return;

    object oSeal = GetLocalObject(oPC, RSEAL_LVAR_SEAL);
    if(!GetIsObjectValid(oSeal)) return;

    // Guard against double-fire (in case DelayCommand fires another check)
    if(GetLocalInt(oSeal, "RSEAL_SOLVED")) return;

    RsealDoUnlock(oPC, nToken, oSeal);
}

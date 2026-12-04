// lib_dmt.nss — NUI construction, window management, feed functions

#include "lib_dmt_def"

// ----------------------------------------------------------------
// List view layout
// ----------------------------------------------------------------

json DmtBuildListView(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, 28.0);
    float fRowH  = GetNuiScaleDimension(oPC, 26.0);
    float fListH = GetNuiScaleDimension(oPC, 390.0);

    float fNameW = GetNuiScaleDimension(oPC, 180.0);
    float fAreaW = GetNuiScaleDimension(oPC, 150.0);
    float fDateW = GetNuiScaleDimension(oPC, 95.0);
    float fTypeW = GetNuiScaleDimension(oPC, 55.0);

    // Title row
    json jTitleLbl = NuiLabel(NuiBind(DMT_BIND_TITLE), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTitleLbl = NuiHeight(jTitleLbl, fBtnH);

    json jSeekBtn = NuiButton(JsonString("Szukaj..."));
    jSeekBtn = NuiId(jSeekBtn, DMT_BTN_SEEK);
    jSeekBtn = NuiWidth(jSeekBtn, GetNuiScaleDimension(oPC, 85.0));
    jSeekBtn = NuiHeight(jSeekBtn, fBtnH);

    json jTitleRow = JsonArray();
    jTitleRow = JsonArrayInsert(jTitleRow, jTitleLbl);
    jTitleRow = JsonArrayInsert(jTitleRow, NuiSpacer());
    jTitleRow = JsonArrayInsert(jTitleRow, jSeekBtn);

    // List row cell: name (elastic) | killer (elastic) | area | date | type
    json jNameLbl = NuiLabel(NuiBind(DMT_BIND_ROW_NAME), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jNameLbl = NuiStyleForegroundColor(jNameLbl, NuiBind(DMT_BIND_ROW_COLOR));

    json jKillLbl = NuiLabel(NuiBind(DMT_BIND_ROW_KILLER), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jKillLbl = NuiStyleForegroundColor(jKillLbl, NuiBind(DMT_BIND_ROW_COLOR));

    json jAreaLbl = NuiLabel(NuiBind(DMT_BIND_ROW_AREA), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jAreaLbl = NuiStyleForegroundColor(jAreaLbl, NuiBind(DMT_BIND_ROW_COLOR));
    jAreaLbl = NuiWidth(jAreaLbl, fAreaW);

    json jDateLbl = NuiLabel(NuiBind(DMT_BIND_ROW_DATE), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jDateLbl = NuiStyleForegroundColor(jDateLbl, NuiBind(DMT_BIND_ROW_COLOR));
    jDateLbl = NuiWidth(jDateLbl, fDateW);

    json jTypeLbl = NuiLabel(NuiBind(DMT_BIND_ROW_TYPE_LBL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jTypeLbl = NuiStyleForegroundColor(jTypeLbl, NuiBind(DMT_BIND_ROW_TYPE_COL));
    jTypeLbl = NuiWidth(jTypeLbl, fTypeW);

    json jCellRow = JsonArray();
    jCellRow = JsonArrayInsert(jCellRow, NuiWidth(NuiCol(JsonArrayInsert(JsonArray(), jNameLbl)), fNameW));
    jCellRow = JsonArrayInsert(jCellRow, NuiCol(JsonArrayInsert(JsonArray(), jKillLbl)));
    jCellRow = JsonArrayInsert(jCellRow, NuiWidth(NuiCol(JsonArrayInsert(JsonArray(), jAreaLbl)), fAreaW));
    jCellRow = JsonArrayInsert(jCellRow, NuiWidth(NuiCol(JsonArrayInsert(JsonArray(), jDateLbl)), fDateW));
    jCellRow = JsonArrayInsert(jCellRow, NuiWidth(NuiCol(JsonArrayInsert(JsonArray(), jTypeLbl)), fTypeW));

    json jCell = NuiGroup(NuiRow(jCellRow), TRUE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, DMT_BTN_ROW);
    jCell = NuiEncouraged(jCell, NuiBind(DMT_BIND_ROW_ENC));

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind("dmt_rowcount"), fRowH);
    jList = NuiHeight(jList, fListH);

    // Page navigation row
    json jPrevBtn = NuiButton(JsonString("< Poprz."));
    jPrevBtn = NuiId(jPrevBtn, DMT_BTN_PREV);
    jPrevBtn = NuiEnabled(jPrevBtn, NuiBind(DMT_BIND_PREV_ENA));
    jPrevBtn = NuiWidth(jPrevBtn, GetNuiScaleDimension(oPC, 85.0));
    jPrevBtn = NuiHeight(jPrevBtn, fBtnH);

    json jPageLbl = NuiLabel(NuiBind(DMT_BIND_PAGE_LBL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));

    json jNextBtn = NuiButton(JsonString("Nast. >"));
    jNextBtn = NuiId(jNextBtn, DMT_BTN_NEXT);
    jNextBtn = NuiEnabled(jNextBtn, NuiBind(DMT_BIND_NEXT_ENA));
    jNextBtn = NuiWidth(jNextBtn, GetNuiScaleDimension(oPC, 85.0));
    jNextBtn = NuiHeight(jNextBtn, fBtnH);

    json jPageRow = JsonArray();
    jPageRow = JsonArrayInsert(jPageRow, jPrevBtn);
    jPageRow = JsonArrayInsert(jPageRow, NuiSpacer());
    jPageRow = JsonArrayInsert(jPageRow, jPageLbl);
    jPageRow = JsonArrayInsert(jPageRow, NuiSpacer());
    jPageRow = JsonArrayInsert(jPageRow, jNextBtn);

    // Assemble column
    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiRow(jTitleRow));
    jCol = JsonArrayInsert(jCol, jList);
    jCol = JsonArrayInsert(jCol, NuiRow(jPageRow));

    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    float fContentW = GetNuiScaleDimension(oPC, 780.0);
    json jMainRow = JsonArray();
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    jMainRow = JsonArrayInsert(jMainRow, NuiWidth(NuiCol(jCol), fContentW));
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    return NuiRow(jMainRow);
}

// ----------------------------------------------------------------
// Detail view layout
// ----------------------------------------------------------------

json DmtBuildDetailView(object oPC)
{
    float fBtnH   = GetNuiScaleDimension(oPC, 28.0);
    float fHdrH   = GetNuiScaleDimension(oPC, 80.0);
    float fBodyH  = GetNuiScaleDimension(oPC, 320.0);

    json jHdr = NuiGroup(NuiText(NuiBind(DMT_BIND_DET_HDR), FALSE), TRUE, NUI_SCROLLBARS_NONE);
    jHdr = NuiHeight(jHdr, fHdrH);

    json jBody = NuiGroup(NuiText(NuiBind(DMT_BIND_DET_BODY), FALSE), TRUE, NUI_SCROLLBARS_AUTO);
    jBody = NuiHeight(jBody, fBodyH);

    // Bottom row
    json jBackBtn = NuiButton(JsonString("< Powrot"));
    jBackBtn = NuiId(jBackBtn, DMT_BTN_BACK);
    jBackBtn = NuiWidth(jBackBtn, GetNuiScaleDimension(oPC, 100.0));
    jBackBtn = NuiHeight(jBackBtn, fBtnH);

    json jTransBtn = NuiButton(JsonString("Przepisz zeznanie"));
    jTransBtn = NuiId(jTransBtn, DMT_BTN_TRANSCRIBE);
    jTransBtn = NuiEnabled(jTransBtn, NuiBind(DMT_BIND_TRANS_ENA));
    jTransBtn = NuiWidth(jTransBtn, GetNuiScaleDimension(oPC, 160.0));
    jTransBtn = NuiHeight(jTransBtn, fBtnH);
    jTransBtn = NuiTooltip(jTransBtn, JsonString("Wyslij zeznanie do okna czatu."));

    json jBotRow = JsonArray();
    jBotRow = JsonArrayInsert(jBotRow, jBackBtn);
    jBotRow = JsonArrayInsert(jBotRow, NuiSpacer());
    jBotRow = JsonArrayInsert(jBotRow, jTransBtn);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jHdr);
    jCol = JsonArrayInsert(jCol, jBody);
    jCol = JsonArrayInsert(jCol, NuiRow(jBotRow));

    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    float fContentW = GetNuiScaleDimension(oPC, 780.0);
    json jMainRow = JsonArray();
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    jMainRow = JsonArrayInsert(jMainRow, NuiWidth(NuiCol(jCol), fContentW));
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    return NuiRow(jMainRow);
}

// ----------------------------------------------------------------
// Window lifecycle
// ----------------------------------------------------------------

void CreateDmtWindow(object oPC)
{
    if(NuiFindWindow(oPC, DMT_WINDOW) != 0)
    {
        DmtSwapToListView(oPC, NuiFindWindow(oPC, DMT_WINDOW));
        return;
    }

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))
                - GetNuiScaleDimension(oPC, DMT_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT))
                - GetNuiScaleDimension(oPC, DMT_H)) / 2.0;
    json jGeom = NuiRect(fCX, fCY, GetNuiScaleDimension(oPC, DMT_W), GetNuiScaleDimension(oPC, DMT_H));

    float fBtnH = GetNuiScaleDimension(oPC, 28.0);
    json jCloseBtn = NuiButton(JsonString("X"));
    jCloseBtn = NuiId(jCloseBtn, DMT_BTN_CLOSE);
    jCloseBtn = NuiWidth(jCloseBtn, GetNuiScaleDimension(oPC, 28.0));
    jCloseBtn = NuiHeight(jCloseBtn, fBtnH);

    json jTopBarRow = JsonArray();
    jTopBarRow = JsonArrayInsert(jTopBarRow, NuiSpacer());
    jTopBarRow = JsonArrayInsert(jTopBarRow, jCloseBtn);

    json jSwapGrp = NuiGroup(DmtBuildListView(oPC), FALSE, NUI_SCROLLBARS_NONE);
    jSwapGrp = NuiId(jSwapGrp, DMT_GRP_SWAP);

    json jRootChildren = JsonArray();
    jRootChildren = JsonArrayInsert(jRootChildren, NuiRow(jTopBarRow));
    jRootChildren = JsonArrayInsert(jRootChildren, jSwapGrp);
    json jRoot = NuiCol(jRootChildren);

    json jWin = NuiWindow(jRoot,
        JsonBool(FALSE),
        NuiBind(DMT_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE));

    int nToken = NuiCreate(oPC, jWin, DMT_WINDOW, DMT_EV_SCRIPT);
    NuiSetBind(oPC, nToken, DMT_WIN_GEOM, jGeom);

    SetLocalInt(oPC, DMT_LVAR_PAGE, 0);
    SetLocalInt(oPC, DMT_LVAR_SEL_ID, 0);
    DmtSwapToListView(oPC, nToken);
}

void DmtSwapToListView(object oPC, int nToken)
{
    NuiSetGroupLayout(oPC, nToken, DMT_GRP_SWAP, DmtBuildListView(oPC));
    DmtFeedList(oPC, nToken);
}

void DmtSwapToDetailView(object oPC, int nToken, int nId)
{
    SetLocalInt(oPC, DMT_LVAR_SEL_ID, nId);
    NuiSetGroupLayout(oPC, nToken, DMT_GRP_SWAP, DmtBuildDetailView(oPC));
    DmtFeedDetail(oPC, nToken, nId);
}

// ----------------------------------------------------------------
// Feed functions
// ----------------------------------------------------------------

void DmtFeedList(object oPC, int nToken)
{
    int nPage   = GetLocalInt(oPC, DMT_LVAR_PAGE);
    int nOffset = nPage * DMT_PAGE_SIZE;
    int nTotal  = DmtGetTotalCount();
    int nPages  = nTotal > 0 ? (nTotal + DMT_PAGE_SIZE - 1) / DMT_PAGE_SIZE : 1;

    json jRows  = DmtGetRecentDeaths(DMT_PAGE_SIZE, nOffset);
    int  nCount = JsonGetLength(jRows);

    string sPageLbl = "Strona " + IntToString(nPage + 1) + " / " + IntToString(nPages)
                    + "  (" + IntToString(nTotal) + " wpisow)";

    NuiSetBind(oPC, nToken, DMT_BIND_TITLE,    JsonString("Kronika Smierci"));
    NuiSetBind(oPC, nToken, DMT_BIND_PAGE_LBL, JsonString(sPageLbl));
    NuiSetBind(oPC, nToken, DMT_BIND_PREV_ENA, JsonBool(nPage > 0));
    NuiSetBind(oPC, nToken, DMT_BIND_NEXT_ENA, JsonBool(nOffset + nCount < nTotal));

    json jNames      = JsonArray();
    json jKillers    = JsonArray();
    json jAreas      = JsonArray();
    json jDates      = JsonArray();
    json jTypeLabels = JsonArray();
    json jColors     = JsonArray();
    json jTypeColors = JsonArray();
    json jEncs       = JsonArray();

    json jWhite  = NuiColor(220, 220, 220);
    int  nSelId  = GetLocalInt(oPC, DMT_LVAR_SEL_ID);

    int i;
    for(i = 0; i < nCount; i++)
    {
        json   jRow  = JsonArrayGet(jRows, i);
        int    nId   = JsonGetInt   (JsonObjectGet(jRow, "id"));
        int    nType = JsonGetInt   (JsonObjectGet(jRow, "death_type"));
        string sKill = JsonGetString(JsonObjectGet(jRow, "killer_name"));

        jNames      = JsonArrayInsert(jNames,      JsonString(JsonGetString(JsonObjectGet(jRow, "victim_name"))));
        jKillers    = JsonArrayInsert(jKillers,    JsonString(sKill != "" ? sKill : "—"));
        jAreas      = JsonArrayInsert(jAreas,      JsonString(JsonGetString(JsonObjectGet(jRow, "area_name"))));
        jDates      = JsonArrayInsert(jDates,      JsonString(DmtFormatDate(
                          JsonGetInt(JsonObjectGet(jRow, "game_day")),
                          JsonGetInt(JsonObjectGet(jRow, "game_month")),
                          JsonGetInt(JsonObjectGet(jRow, "game_year")),
                          JsonGetInt(JsonObjectGet(jRow, "game_hour")))));
        jTypeLabels = JsonArrayInsert(jTypeLabels, JsonString(DmtDeathTypeLabel(nType)));
        jColors     = JsonArrayInsert(jColors,     jWhite);
        jTypeColors = JsonArrayInsert(jTypeColors, DmtDeathTypeColor(nType));
        jEncs       = JsonArrayInsert(jEncs,       JsonBool(nSelId > 0 && nId == nSelId));
    }

    NuiSetBind(oPC, nToken, DMT_BIND_ROW_NAME,     jNames);
    NuiSetBind(oPC, nToken, DMT_BIND_ROW_KILLER,   jKillers);
    NuiSetBind(oPC, nToken, DMT_BIND_ROW_AREA,     jAreas);
    NuiSetBind(oPC, nToken, DMT_BIND_ROW_DATE,     jDates);
    NuiSetBind(oPC, nToken, DMT_BIND_ROW_TYPE_LBL, jTypeLabels);
    NuiSetBind(oPC, nToken, DMT_BIND_ROW_COLOR,    jColors);
    NuiSetBind(oPC, nToken, DMT_BIND_ROW_TYPE_COL, jTypeColors);
    NuiSetBind(oPC, nToken, DMT_BIND_ROW_ENC,      jEncs);
    NuiSetBind(oPC, nToken, "dmt_rowcount",          JsonInt(nCount));
}

void DmtFeedDetail(object oPC, int nToken, int nId)
{
    json jRec = DmtGetDeathById(nId);
    if(JsonGetType(jRec) == JSON_TYPE_NULL)
    {
        NuiSetBind(oPC, nToken, DMT_BIND_DET_HDR,  JsonString("Zapis nie istnieje lub zostal utracony."));
        NuiSetBind(oPC, nToken, DMT_BIND_DET_BODY, JsonString(""));
        NuiSetBind(oPC, nToken, DMT_BIND_TRANS_ENA, JsonBool(FALSE));
        return;
    }

    string sName   = JsonGetString(JsonObjectGet(jRec, "victim_name"));
    string sKiller = JsonGetString(JsonObjectGet(jRec, "killer_name"));
    string sArea   = JsonGetString(JsonObjectGet(jRec, "area_name"));
    float  fCR     = JsonGetFloat (JsonObjectGet(jRec, "victim_cr"));
    string sWeapon = JsonGetString(JsonObjectGet(jRec, "weapon_name"));
    int    nType   = JsonGetInt   (JsonObjectGet(jRec, "death_type"));
    int    nDay    = JsonGetInt   (JsonObjectGet(jRec, "game_day"));
    int    nMonth  = JsonGetInt   (JsonObjectGet(jRec, "game_month"));
    int    nYear   = JsonGetInt   (JsonObjectGet(jRec, "game_year"));
    int    nHour   = JsonGetInt   (JsonObjectGet(jRec, "game_hour"));

    string sDate   = DmtFormatDate(nDay, nMonth, nYear, nHour);
    string sTypeStr= DmtDeathTypeLabel(nType);

    string sHdr =
        "Ofiara:  " + sName + "\n"
        + "Sprawca: " + (sKiller != "" ? sKiller : "Nieznany") + "\n"
        + "Miejsce: " + sArea + "\n"
        + "Czas:    " + sDate + "  |  Rodzaj smierci: " + sTypeStr;

    string sFlavor = DmtGenerateFlavor(nType, sName, sKiller, fCR, sWeapon);
    string sBody   =
        "\n"
        + sFlavor + "\n\n"
        + "— Zapis nr " + IntToString(nId) + " z Kroniki Smierci";

    NuiSetBind(oPC, nToken, DMT_BIND_DET_HDR,   JsonString(sHdr));
    NuiSetBind(oPC, nToken, DMT_BIND_DET_BODY,  JsonString(sBody));
    NuiSetBind(oPC, nToken, DMT_BIND_TRANS_ENA, JsonBool(TRUE));
}

// ----------------------------------------------------------------
// Seek popup
// ----------------------------------------------------------------

void DmtCreateSeekPopup(object oPC)
{
    if(NuiFindWindow(oPC, DMT_WIN_SEEK) != 0)
        NuiDestroy(oPC, NuiFindWindow(oPC, DMT_WIN_SEEK));

    float fW    = GetNuiScaleDimension(oPC, 440.0);
    float fH    = GetNuiScaleDimension(oPC, 320.0);
    float fRowH = GetNuiScaleDimension(oPC, 26.0);
    float fBtnH = GetNuiScaleDimension(oPC, 28.0);
    float fX    = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - fW) / 2.0;
    float fY    = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - fH) / 2.0;

    json jTextField = NuiTextEdit(JsonString("Szukaj po imieniu..."), NuiBind(DMT_BIND_SEEK_TXT), 60, FALSE);
    jTextField = NuiHeight(jTextField, fBtnH);

    json jGoBtn = NuiButton(JsonString("Szukaj"));
    jGoBtn = NuiId(jGoBtn, DMT_BTN_SEARCH_GO);
    jGoBtn = NuiWidth(jGoBtn, GetNuiScaleDimension(oPC, 70.0));
    jGoBtn = NuiHeight(jGoBtn, fBtnH);

    json jSearchRow = JsonArray();
    jSearchRow = JsonArrayInsert(jSearchRow, jTextField);
    jSearchRow = JsonArrayInsert(jSearchRow, jGoBtn);

    json jResLbl = NuiLabel(NuiBind(DMT_BIND_SEEK_NAME), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    json jResCell = NuiGroup(NuiRow(JsonArrayInsert(JsonArray(), jResLbl)), TRUE, NUI_SCROLLBARS_NONE);
    jResCell = NuiId(jResCell, DMT_BTN_SEEK_ROW);
    jResCell = NuiEncouraged(jResCell, NuiBind(DMT_BIND_SEEK_ENC));

    json jResTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jResCell, 0.0, TRUE));
    json jResList = NuiList(jResTmpl, NuiBind("dmt_seek_count"), fRowH);
    jResList = NuiHeight(jResList, GetNuiScaleDimension(oPC, 220.0));

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiRow(jSearchRow));
    jCol = JsonArrayInsert(jCol, jResList);

    json jWin = NuiWindow(NuiCol(jCol),
        JsonString("Szukaj w Kronice"),
        NuiRect(fX, fY, fW, fH),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(TRUE),
        JsonBool(FALSE), JsonBool(TRUE));

    int nToken = NuiCreate(oPC, jWin, DMT_WIN_SEEK, DMT_EV_SCRIPT);
    NuiSetBind(oPC, nToken, DMT_BIND_SEEK_TXT,  JsonString(""));
    NuiSetBind(oPC, nToken, DMT_BIND_SEEK_NAME, JsonArray());
    NuiSetBind(oPC, nToken, DMT_BIND_SEEK_ENC,  JsonArray());
    NuiSetBind(oPC, nToken, "dmt_seek_count",    JsonInt(0));
}

void DmtFeedSeekResults(object oPC, int nToken, json jResults)
{
    int nCount = JsonGetLength(jResults);
    SetLocalJson(oPC, DMT_LVAR_SEEK_RES, jResults);

    json jNames = JsonArray();
    json jEncs  = JsonArray();

    int i;
    for(i = 0; i < nCount; i++)
    {
        json   jRow  = JsonArrayGet(jResults, i);
        string sName = JsonGetString(JsonObjectGet(jRow, "victim_name"));
        string sKill = JsonGetString(JsonObjectGet(jRow, "killer_name"));
        int    nDay  = JsonGetInt   (JsonObjectGet(jRow, "game_day"));
        int    nMon  = JsonGetInt   (JsonObjectGet(jRow, "game_month"));
        int    nYear = JsonGetInt   (JsonObjectGet(jRow, "game_year"));
        int    nHour = JsonGetInt   (JsonObjectGet(jRow, "game_hour"));
        string sEntry = sName + " — " + (sKill != "" ? sKill : "?")
                      + " — " + DmtFormatDate(nDay, nMon, nYear, nHour);
        jNames = JsonArrayInsert(jNames, JsonString(sEntry));
        jEncs  = JsonArrayInsert(jEncs,  JsonBool(FALSE));
    }

    NuiSetBind(oPC, nToken, DMT_BIND_SEEK_NAME, jNames);
    NuiSetBind(oPC, nToken, DMT_BIND_SEEK_ENC,  jEncs);
    NuiSetBind(oPC, nToken, "dmt_seek_count",    JsonInt(nCount));
}

#include "lib_hunt_def"

// ----------------------------------------------------------------
// Tab bar builder
// ----------------------------------------------------------------

json HuntBuildTabBar(object oPC, int nActiveTab)
{
    string sTabs[3];
    sTabs[0] = "Tropienie";
    sTabs[1] = "Pułapki";
    sTabs[2] = "Zdobycze";

    float fBtnH = GetNuiScaleDimension(oPC, 28.0);
    float fBtnW = GetNuiScaleDimension(oPC, 150.0);

    json jRow = JsonArray();
    int i;
    for(i = 0; i < HUNT_TAB_COUNT; i++)
    {
        json jBtn = NuiButton(JsonString(sTabs[i]));
        jBtn = NuiId(jBtn, HUNT_BTN_TAB + IntToString(i));
        jBtn = NuiWidth(jBtn, fBtnW);
        jBtn = NuiHeight(jBtn, fBtnH);
        jBtn = NuiEncouraged(jBtn, JsonBool(i == nActiveTab));
        jRow = JsonArrayInsert(jRow, jBtn);
    }
    jRow = JsonArrayInsert(jRow, NuiSpacer());

    json jCloseBtn = NuiButton(JsonString("X"));
    jCloseBtn = NuiId(jCloseBtn, HUNT_BTN_CLOSE);
    jCloseBtn = NuiWidth(jCloseBtn, GetNuiScaleDimension(oPC, 32.0));
    jCloseBtn = NuiHeight(jCloseBtn, fBtnH);
    jRow = JsonArrayInsert(jRow, jCloseBtn);

    return NuiRow(jRow);
}

// ----------------------------------------------------------------
// TRACK tab view
// ----------------------------------------------------------------

json HuntBuildTrackView(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, 30.0);
    float fLblH  = GetNuiScaleDimension(oPC, 22.0);
    float fDescH = GetNuiScaleDimension(oPC, 80.0);

    // Area name row
    json jAreaLbl = NuiLabel(NuiBind(HUNT_BIND_AREA_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jAreaLbl = NuiHeight(jAreaLbl, fLblH);

    // Track result message
    json jTrackMsg = NuiGroup(
        NuiText(NuiBind(HUNT_BIND_TRACK_MSG), FALSE),
        TRUE, NUI_SCROLLBARS_NONE);
    jTrackMsg = NuiHeight(jTrackMsg, fDescH);

    // Search button
    json jSearchBtn = NuiButton(JsonString("Szukaj tropów"));
    jSearchBtn = NuiId(jSearchBtn, HUNT_BTN_SEARCH);
    jSearchBtn = NuiEnabled(jSearchBtn, NuiBind(HUNT_BIND_TRACK_BTN_ENA));
    jSearchBtn = NuiWidth(jSearchBtn, GetNuiScaleDimension(oPC, 160.0));
    jSearchBtn = NuiHeight(jSearchBtn, fBtnH);

    json jSearchRow = JsonArray();
    jSearchRow = JsonArrayInsert(jSearchRow, jSearchBtn);
    jSearchRow = JsonArrayInsert(jSearchRow, NuiSpacer());

    // Prey info (visible when TRACKED)
    json jPreyLbl = NuiLabel(NuiBind(HUNT_BIND_PREY_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jPreyLbl = NuiHeight(jPreyLbl, fLblH);
    jPreyLbl = NuiVisible(jPreyLbl, NuiBind(HUNT_BIND_PREY_VIS));

    json jPreyDesc = NuiGroup(
        NuiText(NuiBind(HUNT_BIND_PREY_DESC), FALSE),
        TRUE, NUI_SCROLLBARS_NONE);
    jPreyDesc = NuiHeight(jPreyDesc, GetNuiScaleDimension(oPC, 70.0));
    jPreyDesc = NuiVisible(jPreyDesc, NuiBind(HUNT_BIND_PREY_VIS));

    // Action buttons (visible when TRACKED or TRAPPING)
    float fActBtnW = GetNuiScaleDimension(oPC, 160.0);

    json jStalkBtn = NuiButton(JsonString("Tropić"));
    jStalkBtn = NuiId(jStalkBtn, HUNT_BTN_STALK);
    jStalkBtn = NuiWidth(jStalkBtn, fActBtnW);
    jStalkBtn = NuiHeight(jStalkBtn, fBtnH);
    jStalkBtn = NuiTooltip(jStalkBtn, JsonString("Podejdź bliżej zwierzyny — szybciej, lecz bardziej ryzykownie."));

    json jSetTrapBtn = NuiButton(JsonString("Zastawić pułapkę"));
    jSetTrapBtn = NuiId(jSetTrapBtn, HUNT_BTN_SET_TRAP);
    jSetTrapBtn = NuiWidth(jSetTrapBtn, fActBtnW);
    jSetTrapBtn = NuiHeight(jSetTrapBtn, fBtnH);
    jSetTrapBtn = NuiTooltip(jSetTrapBtn, JsonString("Zostaw pułapkę i wróć później."));

    json jActionRow = JsonArray();
    jActionRow = JsonArrayInsert(jActionRow, jStalkBtn);
    jActionRow = JsonArrayInsert(jActionRow, NuiSpacer());
    jActionRow = JsonArrayInsert(jActionRow, jSetTrapBtn);
    json jActionRowVis = NuiRow(jActionRow);
    jActionRowVis = NuiVisible(jActionRowVis, NuiBind(HUNT_BIND_ACTION_VIS));

    // Trap config row (visible when player chose Set Trap)
    json jTrapLbl = NuiLabel(JsonString("Typ pułapki:"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTrapLbl = NuiWidth(jTrapLbl, GetNuiScaleDimension(oPC, 120.0));

    json jTrapValLbl = NuiLabel(NuiBind(HUNT_BIND_TRAP_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTrapValLbl = NuiWidth(jTrapValLbl, GetNuiScaleDimension(oPC, 130.0));

    json jNextTrapBtn = NuiButton(JsonString("►"));
    jNextTrapBtn = NuiId(jNextTrapBtn, HUNT_BTN_NEXT_TRAP);
    jNextTrapBtn = NuiWidth(jNextTrapBtn, GetNuiScaleDimension(oPC, 32.0));
    jNextTrapBtn = NuiHeight(jNextTrapBtn, fBtnH);

    json jTrapRow = JsonArray();
    jTrapRow = JsonArrayInsert(jTrapRow, jTrapLbl);
    jTrapRow = JsonArrayInsert(jTrapRow, jTrapValLbl);
    jTrapRow = JsonArrayInsert(jTrapRow, jNextTrapBtn);

    json jBaitLbl = NuiLabel(JsonString("Przynęta:"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jBaitLbl = NuiWidth(jBaitLbl, GetNuiScaleDimension(oPC, 120.0));

    json jBaitValLbl = NuiLabel(NuiBind(HUNT_BIND_BAIT_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jBaitValLbl = NuiWidth(jBaitValLbl, GetNuiScaleDimension(oPC, 130.0));

    json jNextBaitBtn = NuiButton(JsonString("►"));
    jNextBaitBtn = NuiId(jNextBaitBtn, HUNT_BTN_NEXT_BAIT);
    jNextBaitBtn = NuiWidth(jNextBaitBtn, GetNuiScaleDimension(oPC, 32.0));
    jNextBaitBtn = NuiHeight(jNextBaitBtn, fBtnH);

    json jBaitRow = JsonArray();
    jBaitRow = JsonArrayInsert(jBaitRow, jBaitLbl);
    jBaitRow = JsonArrayInsert(jBaitRow, jBaitValLbl);
    jBaitRow = JsonArrayInsert(jBaitRow, jNextBaitBtn);

    json jConfirmBtn = NuiButton(JsonString("Potwierdź pułapkę"));
    jConfirmBtn = NuiId(jConfirmBtn, HUNT_BTN_CONFIRM_TRAP);
    jConfirmBtn = NuiEnabled(jConfirmBtn, NuiBind(HUNT_BIND_CONFIRM_ENA));
    jConfirmBtn = NuiWidth(jConfirmBtn, GetNuiScaleDimension(oPC, 200.0));
    jConfirmBtn = NuiHeight(jConfirmBtn, fBtnH);

    json jTrapCfgCol = JsonArray();
    jTrapCfgCol = JsonArrayInsert(jTrapCfgCol, NuiRow(jTrapRow));
    jTrapCfgCol = JsonArrayInsert(jTrapCfgCol, NuiRow(jBaitRow));
    jTrapCfgCol = JsonArrayInsert(jTrapCfgCol, CreateEmptyRow(oPC, 6.0));
    jTrapCfgCol = JsonArrayInsert(jTrapCfgCol, NuiRow(JsonArrayInsert(JsonArray(), jConfirmBtn)));

    json jTrapCfgGrp = NuiGroup(NuiCol(jTrapCfgCol), TRUE, NUI_SCROLLBARS_NONE);
    jTrapCfgGrp = NuiHeight(jTrapCfgGrp, GetNuiScaleDimension(oPC, 160.0));
    jTrapCfgGrp = NuiVisible(jTrapCfgGrp, NuiBind("hunt_trapcfg_vis"));

    // Assemble column
    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jAreaLbl);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 6.0));
    jCol = JsonArrayInsert(jCol, jTrackMsg);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 6.0));
    jCol = JsonArrayInsert(jCol, NuiRow(jSearchRow));
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 8.0));
    jCol = JsonArrayInsert(jCol, jPreyLbl);
    jCol = JsonArrayInsert(jCol, jPreyDesc);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 8.0));
    jCol = JsonArrayInsert(jCol, jActionRowVis);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 8.0));
    jCol = JsonArrayInsert(jCol, jTrapCfgGrp);

    float fContentW = GetNuiScaleDimension(oPC, 640.0);
    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    json jMainRow = JsonArray();
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    jMainRow = JsonArrayInsert(jMainRow, NuiWidth(NuiCol(jCol), fContentW));
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    return NuiRow(jMainRow);
}

// ----------------------------------------------------------------
// TRAPS tab view
// ----------------------------------------------------------------

json HuntBuildTrapsView(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, 28.0);
    float fRowH  = GetNuiScaleDimension(oPC, 26.0);
    float fListH = GetNuiScaleDimension(oPC, 320.0);

    // List columns: area, type, age, check button
    float fAreaW = GetNuiScaleDimension(oPC, 160.0);
    float fTypeW = GetNuiScaleDimension(oPC, 100.0);
    float fAgeW  = GetNuiScaleDimension(oPC, 80.0);

    json jAreaLbl = NuiLabel(NuiBind(HUNT_BIND_TRAP_ROW_AREA),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jAreaLbl = NuiWidth(jAreaLbl, fAreaW);

    json jTypeLbl = NuiLabel(NuiBind(HUNT_BIND_TRAP_ROW_TYPE),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jTypeLbl = NuiWidth(jTypeLbl, fTypeW);

    json jAgeLbl = NuiLabel(NuiBind(HUNT_BIND_TRAP_ROW_AGE),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jAgeLbl = NuiWidth(jAgeLbl, fAgeW);

    json jCellRow = JsonArray();
    jCellRow = JsonArrayInsert(jCellRow, jAreaLbl);
    jCellRow = JsonArrayInsert(jCellRow, jTypeLbl);
    jCellRow = JsonArrayInsert(jCellRow, jAgeLbl);

    json jCell = NuiGroup(NuiRow(jCellRow), TRUE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, HUNT_BTN_TRAP_ROW);
    jCell = NuiEncouraged(jCell, NuiBind(HUNT_BIND_TRAP_ROW_ENC));

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind(HUNT_BIND_TRAP_CNT), fRowH);
    jList = NuiHeight(jList, fListH);

    // Check selected trap button
    json jCheckBtn = NuiButton(JsonString("Sprawdź zaznaczoną pułapkę"));
    jCheckBtn = NuiId(jCheckBtn, HUNT_BTN_CHECK_TRAP);
    jCheckBtn = NuiWidth(jCheckBtn, GetNuiScaleDimension(oPC, 240.0));
    jCheckBtn = NuiHeight(jCheckBtn, fBtnH);

    json jCountLbl = NuiLabel(NuiBind(HUNT_BIND_TRAP_CNT + "_lbl"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));

    json jBotRow = JsonArray();
    jBotRow = JsonArrayInsert(jBotRow, jCountLbl);
    jBotRow = JsonArrayInsert(jBotRow, NuiSpacer());
    jBotRow = JsonArrayInsert(jBotRow, jCheckBtn);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jList);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 8.0));
    jCol = JsonArrayInsert(jCol, NuiRow(jBotRow));

    float fContentW = GetNuiScaleDimension(oPC, 640.0);
    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    json jMainRow = JsonArray();
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    jMainRow = JsonArrayInsert(jMainRow, NuiWidth(NuiCol(jCol), fContentW));
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    return NuiRow(jMainRow);
}

// ----------------------------------------------------------------
// SPOILS tab view
// ----------------------------------------------------------------

json HuntBuildSpoilsView(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, 28.0);
    float fRowH  = GetNuiScaleDimension(oPC, 26.0);
    float fListH = GetNuiScaleDimension(oPC, 280.0);

    float fAnimalW = GetNuiScaleDimension(oPC, 130.0);
    float fAreaW   = GetNuiScaleDimension(oPC, 120.0);
    float fDateW   = GetNuiScaleDimension(oPC, 55.0);

    json jAnimalLbl = NuiLabel(NuiBind(HUNT_BIND_LOG_ANIMAL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jAnimalLbl = NuiWidth(jAnimalLbl, fAnimalW);

    json jAreaLbl = NuiLabel(NuiBind(HUNT_BIND_LOG_AREA),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jAreaLbl = NuiWidth(jAreaLbl, fAreaW);

    json jCompLbl = NuiLabel(NuiBind(HUNT_BIND_LOG_COMP),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));

    json jDateLbl = NuiLabel(NuiBind(HUNT_BIND_LOG_DATE),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jDateLbl = NuiWidth(jDateLbl, fDateW);

    json jCellRow = JsonArray();
    jCellRow = JsonArrayInsert(jCellRow, jAnimalLbl);
    jCellRow = JsonArrayInsert(jCellRow, jAreaLbl);
    jCellRow = JsonArrayInsert(jCellRow, jCompLbl);
    jCellRow = JsonArrayInsert(jCellRow, jDateLbl);

    json jCell = NuiGroup(NuiRow(jCellRow), TRUE, NUI_SCROLLBARS_NONE);
    jCell = NuiEncouraged(jCell, NuiBind(HUNT_BIND_LOG_ENC));

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind(HUNT_BIND_LOG_CNT), fRowH);
    jList = NuiHeight(jList, fListH);

    json jTotalLbl = NuiLabel(NuiBind(HUNT_BIND_TOTAL_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTotalLbl = NuiHeight(jTotalLbl, GetNuiScaleDimension(oPC, 22.0));

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jList);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 6.0));
    jCol = JsonArrayInsert(jCol, jTotalLbl);

    float fContentW = GetNuiScaleDimension(oPC, 640.0);
    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    json jMainRow = JsonArray();
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    jMainRow = JsonArrayInsert(jMainRow, NuiWidth(NuiCol(jCol), fContentW));
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    return NuiRow(jMainRow);
}

// ----------------------------------------------------------------
// HARVEST overlay view (shown over spoils tab during harvest state)
// ----------------------------------------------------------------

json HuntBuildHarvestView(object oPC, int nAnimalType)
{
    float fBtnH   = GetNuiScaleDimension(oPC, 30.0);
    float fBtnW   = GetNuiScaleDimension(oPC, 160.0);
    float fMsgH   = GetNuiScaleDimension(oPC, 50.0);

    json jTitle = NuiLabel(NuiBind(HUNT_BIND_HARV_TITLE),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiHeight(jTitle, GetNuiScaleDimension(oPC, 24.0));

    json jMsg = NuiGroup(NuiText(NuiBind(HUNT_BIND_HARV_MSG), FALSE),
        TRUE, NUI_SCROLLBARS_NONE);
    jMsg = NuiHeight(jMsg, fMsgH);

    json jComps = HuntGetComponents(nAnimalType);
    int nCount = JsonGetLength(jComps);
    json jBtnRows = JsonArray();
    int i;
    for(i = 0; i < nCount; i++)
    {
        json jComp  = JsonArrayGet(jComps, i);
        string sLbl = JsonGetString(JsonObjectGet(jComp, "label"));
        int nDC     = JsonGetInt(JsonObjectGet(jComp, "dc"));

        json jBtn = NuiButton(JsonString(sLbl + "  (ST " + IntToString(nDC) + ")"));
        jBtn = NuiId(jBtn, HUNT_BTN_HARV_COMP + IntToString(i));
        jBtn = NuiEnabled(jBtn, NuiBind(HUNT_BIND_HARV_COMP_ENA + IntToString(i)));
        jBtn = NuiWidth(jBtn, fBtnW);
        jBtn = NuiHeight(jBtn, fBtnH);
        jBtnRows = JsonArrayInsert(jBtnRows, jBtn);
    }

    json jDoneBtn = NuiButton(JsonString("Zakończ ćwiartowanie"));
    jDoneBtn = NuiId(jDoneBtn, HUNT_BTN_HARV_DONE);
    jDoneBtn = NuiWidth(jDoneBtn, fBtnW);
    jDoneBtn = NuiHeight(jDoneBtn, fBtnH);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jTitle);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 4.0));
    jCol = JsonArrayInsert(jCol, jMsg);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 6.0));

    int j;
    for(j = 0; j < JsonGetLength(jBtnRows); j++)
        jCol = JsonArrayInsert(jCol, NuiRow(JsonArrayInsert(JsonArray(), JsonArrayGet(jBtnRows, j))));

    jCol = JsonArrayInsert(jCol, NuiSpacer());
    jCol = JsonArrayInsert(jCol, NuiRow(JsonArrayInsert(JsonArray(), jDoneBtn)));

    float fContentW = GetNuiScaleDimension(oPC, 640.0);
    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    json jMainRow = JsonArray();
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    jMainRow = JsonArrayInsert(jMainRow, NuiWidth(NuiCol(jCol), fContentW));
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    return NuiRow(jMainRow);
}

// ----------------------------------------------------------------
// Window create / tab switch
// ----------------------------------------------------------------

void HuntOpenWindow(object oPC)
{
    if(NuiFindWindow(oPC, HUNT_WINDOW) != 0)
    {
        int nToken = NuiFindWindow(oPC, HUNT_WINDOW);
        int nTab = GetLocalInt(oPC, HUNT_LVAR_TAB);
        HuntFeedTab(oPC, nToken, nTab);
        return;
    }

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - GetNuiScaleDimension(oPC, HUNT_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - GetNuiScaleDimension(oPC, HUNT_H)) / 2.0;
    json jGeom = NuiRect(fCX, fCY, GetNuiScaleDimension(oPC, HUNT_W), GetNuiScaleDimension(oPC, HUNT_H));

    int nTab = GetLocalInt(oPC, HUNT_LVAR_TAB);
    json jSwapGrp = NuiGroup(HuntBuildTrackView(oPC), FALSE, NUI_SCROLLBARS_NONE);
    jSwapGrp = NuiId(jSwapGrp, HUNT_GRP_SWAP);

    json jTabBar = HuntBuildTabBar(oPC, nTab);

    json jRootChildren = JsonArray();
    jRootChildren = JsonArrayInsert(jRootChildren, jTabBar);
    jRootChildren = JsonArrayInsert(jRootChildren, jSwapGrp);
    json jRoot = NuiCol(jRootChildren);

    json jWin = NuiWindow(jRoot,
        JsonString("Łowy"),
        NuiBind(HUNT_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE));

    int nToken = NuiCreate(oPC, jWin, HUNT_WINDOW, HUNT_EV_SCRIPT);
    NuiSetBind(oPC, nToken, HUNT_WIN_GEOM, jGeom);

    HuntFeedTab(oPC, nToken, nTab);
}

void HuntSwitchTab(object oPC, int nToken, int nTab)
{
    SetLocalInt(oPC, HUNT_LVAR_TAB, nTab);

    json jNewLayout;
    int nState = GetLocalInt(oPC, HUNT_LVAR_STATE);

    switch(nTab)
    {
        case HUNT_TAB_TRAPS:
            jNewLayout = HuntBuildTrapsView(oPC);
            break;
        case HUNT_TAB_SPOILS:
            if(nState == HUNT_STATE_HARVESTING)
                jNewLayout = HuntBuildHarvestView(oPC, GetLocalInt(oPC, HUNT_LVAR_HARV_ANIMAL));
            else
                jNewLayout = HuntBuildSpoilsView(oPC);
            break;
        default:
            jNewLayout = HuntBuildTrackView(oPC);
            break;
    }

    NuiSetGroupLayout(oPC, nToken, HUNT_GRP_SWAP, jNewLayout);

    // Rebuild tab bar to update encouraged state
    // (Workaround: tab bar is outside the swap group so we re-feed binds)
    HuntFeedTab(oPC, nToken, nTab);
}

// ----------------------------------------------------------------
// Data feeds
// ----------------------------------------------------------------

void HuntFeedTab(object oPC, int nToken, int nTab)
{
    switch(nTab)
    {
        case HUNT_TAB_TRACK:  HuntFeedTrackTab(oPC, nToken);  break;
        case HUNT_TAB_TRAPS:  HuntFeedTrapsTab(oPC, nToken);  break;
        case HUNT_TAB_SPOILS: HuntFeedSpoilsTab(oPC, nToken); break;
    }
}

void HuntFeedTrackTab(object oPC, int nToken)
{
    int nState = GetLocalInt(oPC, HUNT_LVAR_STATE);
    string sArea = GetName(GetArea(oPC));

    NuiSetBind(oPC, nToken, HUNT_BIND_AREA_LBL, JsonString("Okolica: " + sArea));

    int bTrackEnabled = TRUE;
    int nNow = FloatToInt(IntToFloat(GetTimeSecond()) + GetTimeMinute() * 60);
    // Cooldown check via local var stored as unix-equivalent
    int nLastTrack = GetLocalInt(oPC, HUNT_LVAR_TRACK_COOLDOWN);
    // We use GetTimeSecond() — not unix time, but good enough for in-session cooldown
    // Actual time comparison handled in event handler

    string sMsg;
    switch(nState)
    {
        case HUNT_STATE_IDLE:
            sMsg = "Nasłuchujesz. Wiatr przynosi zapachy lasu.\nPoszukaj świeżych tropów, by namierzyć zwierzynę.";
            break;
        case HUNT_STATE_TRACKED:
            sMsg = "Tropy są świeże. Masz wybór: tropić albo zastawić pułapkę.";
            bTrackEnabled = FALSE;
            break;
        case HUNT_STATE_TRAPPING:
            sMsg = "Wybrałeś pułapkę. Skonfiguruj typ i przynętę, potem potwierdź.";
            bTrackEnabled = FALSE;
            break;
        case HUNT_STATE_HARVESTING:
            sMsg = "Zwierzyna leży martwa. Przejdź do karty Zdobycze, by ją poćwiartować.";
            bTrackEnabled = FALSE;
            break;
    }
    NuiSetBind(oPC, nToken, HUNT_BIND_TRACK_MSG, JsonString(sMsg));
    NuiSetBind(oPC, nToken, HUNT_BIND_TRACK_BTN_ENA, JsonBool(bTrackEnabled && nState == HUNT_STATE_IDLE));

    int bPreyVisible = (nState == HUNT_STATE_TRACKED || nState == HUNT_STATE_TRAPPING);
    int nPreyType    = GetLocalInt(oPC, HUNT_LVAR_PREY_TYPE);
    NuiSetBind(oPC, nToken, HUNT_BIND_PREY_VIS,  JsonBool(bPreyVisible));
    NuiSetBind(oPC, nToken, HUNT_BIND_PREY_LBL,  JsonString("Namierzono: " + HuntAnimalName(nPreyType)));
    NuiSetBind(oPC, nToken, HUNT_BIND_PREY_DESC, JsonString(HuntAnimalDesc(nPreyType)));

    int bActionVis = (nState == HUNT_STATE_TRACKED);
    NuiSetBind(oPC, nToken, HUNT_BIND_ACTION_VIS, JsonBool(bActionVis));

    int bTrapCfgVis = (nState == HUNT_STATE_TRAPPING);
    NuiSetBind(oPC, nToken, "hunt_trapcfg_vis", JsonBool(bTrapCfgVis));

    if(bTrapCfgVis)
    {
        int nTrapType = GetLocalInt(oPC, HUNT_LVAR_TRAP_TYPE);
        int nBaitType = GetLocalInt(oPC, HUNT_LVAR_BAIT_TYPE);
        if(nTrapType == 0) nTrapType = HUNT_TRAP_SNARE;
        if(nBaitType == 0) nBaitType = HUNT_BAIT_NONE;
        NuiSetBind(oPC, nToken, HUNT_BIND_TRAP_LBL,   JsonString(HuntTrapName(nTrapType)));
        NuiSetBind(oPC, nToken, HUNT_BIND_BAIT_LBL,   JsonString(HuntBaitName(nBaitType)));
        int nActiveTraps = HuntCountActiveTraps(GetObjectUUID(oPC));
        NuiSetBind(oPC, nToken, HUNT_BIND_CONFIRM_ENA, JsonBool(nActiveTraps < HUNT_MAX_TRAPS));
    }
}

void HuntFeedTrapsTab(object oPC, int nToken)
{
    json jTraps   = HuntGetActiveTraps(GetObjectUUID(oPC));
    int nCount    = JsonGetLength(jTraps);

    json jAreas   = JsonArray();
    json jTypes   = JsonArray();
    json jAges    = JsonArray();
    json jEncs    = JsonArray();

    int nSelId = GetLocalInt(oPC, HUNT_LVAR_SEL_TRAP_ID);
    int i;
    for(i = 0; i < nCount; i++)
    {
        json jRow    = JsonArrayGet(jTraps, i);
        int nId      = JsonGetInt(JsonObjectGet(jRow, "id"));
        string sArea = JsonGetString(JsonObjectGet(jRow, "area_tag"));
        int nType    = JsonGetInt(JsonObjectGet(jRow, "trap_type"));
        int nPlaced  = JsonGetInt(JsonObjectGet(jRow, "placed_at"));
        int nAge     = HuntTrapAgeMinutes(nPlaced);
        string sAge  = IntToString(nAge) + " min";

        jAreas = JsonArrayInsert(jAreas, JsonString(sArea));
        jTypes = JsonArrayInsert(jTypes, JsonString(HuntTrapName(nType)));
        jAges  = JsonArrayInsert(jAges,  JsonString(sAge));
        jEncs  = JsonArrayInsert(jEncs,  JsonBool(nId == nSelId));
    }

    NuiSetBind(oPC, nToken, HUNT_BIND_TRAP_ROW_AREA, jAreas);
    NuiSetBind(oPC, nToken, HUNT_BIND_TRAP_ROW_TYPE, jTypes);
    NuiSetBind(oPC, nToken, HUNT_BIND_TRAP_ROW_AGE,  jAges);
    NuiSetBind(oPC, nToken, HUNT_BIND_TRAP_ROW_ENC,  jEncs);
    NuiSetBind(oPC, nToken, HUNT_BIND_TRAP_CNT,       JsonInt(nCount));
    NuiSetBind(oPC, nToken, HUNT_BIND_TRAP_CNT + "_lbl",
        JsonString("Aktywne pułapki: " + IntToString(nCount) + "/" + IntToString(HUNT_MAX_TRAPS)));
}

void HuntFeedSpoilsTab(object oPC, int nToken)
{
    json jLog    = HuntGetKillLog(GetObjectUUID(oPC));
    int nCount   = JsonGetLength(jLog);
    int nTotal   = HuntGetTotalKills(GetObjectUUID(oPC));

    json jAnimals = JsonArray();
    json jAreas   = JsonArray();
    json jComps   = JsonArray();
    json jDates   = JsonArray();
    json jEncs    = JsonArray();

    int i;
    for(i = 0; i < nCount; i++)
    {
        json jRow        = JsonArrayGet(jLog, i);
        int nAnimal      = JsonGetInt   (JsonObjectGet(jRow, "animal_type"));
        string sArea     = JsonGetString(JsonObjectGet(jRow, "area_tag"));
        string sCompRaw  = JsonGetString(JsonObjectGet(jRow, "components"));
        int nDate        = JsonGetInt   (JsonObjectGet(jRow, "killed_at"));

        // Build compact component summary from JSON array
        json jCompArr    = JsonParse(sCompRaw);
        string sCompSummary = "";
        int j;
        for(j = 0; j < JsonGetLength(jCompArr); j++)
        {
            if(j > 0) sCompSummary = sCompSummary + ", ";
            sCompSummary = sCompSummary + JsonGetString(JsonArrayGet(jCompArr, j));
        }
        if(sCompSummary == "") sCompSummary = "—";

        jAnimals = JsonArrayInsert(jAnimals, JsonString(HuntAnimalName(nAnimal)));
        jAreas   = JsonArrayInsert(jAreas,   JsonString(sArea));
        jComps   = JsonArrayInsert(jComps,   JsonString(sCompSummary));
        jDates   = JsonArrayInsert(jDates,   JsonString(HuntFormatDate(nDate)));
        jEncs    = JsonArrayInsert(jEncs,    JsonBool(FALSE));
    }

    NuiSetBind(oPC, nToken, HUNT_BIND_LOG_ANIMAL, jAnimals);
    NuiSetBind(oPC, nToken, HUNT_BIND_LOG_AREA,   jAreas);
    NuiSetBind(oPC, nToken, HUNT_BIND_LOG_COMP,   jComps);
    NuiSetBind(oPC, nToken, HUNT_BIND_LOG_DATE,   jDates);
    NuiSetBind(oPC, nToken, HUNT_BIND_LOG_ENC,    jEncs);
    NuiSetBind(oPC, nToken, HUNT_BIND_LOG_CNT,    JsonInt(nCount));
    NuiSetBind(oPC, nToken, HUNT_BIND_TOTAL_LBL,
        JsonString("Łącznie upolowanych: " + IntToString(nTotal)));
}

void HuntBeginHarvest(object oPC, int nToken, int nAnimalType)
{
    SetLocalInt(oPC, HUNT_LVAR_STATE,       HUNT_STATE_HARVESTING);
    SetLocalInt(oPC, HUNT_LVAR_HARV_ANIMAL, nAnimalType);
    SetLocalJson(oPC, HUNT_LVAR_HARV_JSON,  JsonArray());

    // Switch to spoils tab with harvest overlay
    SetLocalInt(oPC, HUNT_LVAR_TAB, HUNT_TAB_SPOILS);
    NuiSetGroupLayout(oPC, nToken, HUNT_GRP_SWAP,
        HuntBuildHarvestView(oPC, nAnimalType));
    HuntFeedHarvestView(oPC, nToken, nAnimalType);
}

void HuntFeedHarvestView(object oPC, int nToken, int nAnimalType)
{
    NuiSetBind(oPC, nToken, HUNT_BIND_HARV_TITLE,
        JsonString("Ćwiartowanie: " + HuntAnimalName(nAnimalType)));
    NuiSetBind(oPC, nToken, HUNT_BIND_HARV_MSG,
        JsonString("Wybierz, co chcesz zebrać ze zwłok. Każda próba to test Zręczności."));

    json jComps  = HuntGetComponents(nAnimalType);
    int nCount   = JsonGetLength(jComps);
    json jHarvested = GetLocalJson(oPC, HUNT_LVAR_HARV_JSON);

    int i;
    for(i = 0; i < nCount; i++)
    {
        json jComp  = JsonArrayGet(jComps, i);
        string sLbl = JsonGetString(JsonObjectGet(jComp, "label"));

        // Check if already harvested
        int bDone = FALSE;
        int j;
        for(j = 0; j < JsonGetLength(jHarvested); j++)
        {
            if(JsonGetString(JsonArrayGet(jHarvested, j)) == sLbl)
            {
                bDone = TRUE;
                break;
            }
        }
        NuiSetBind(oPC, nToken, HUNT_BIND_HARV_COMP_ENA + IntToString(i), JsonBool(!bDone));
    }
}

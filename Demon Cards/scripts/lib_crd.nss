// lib_crd.nss — Zakrwawione Karty / Demon Cards — NUI layout, game logic, combat

#include "lib_crd_def"

// Forward declarations
void CrdFeedGameBoard(object oPC, int nToken, json jState);
void CrdFeedDetail(object oPC, int nToken, json jState);
void CrdFeedCollection(object oPC, int nToken);
void CrdFeedDeckBuilder(object oPC, int nToken);
void CrdEndGame(object oPC, int nResult);
json CrdAfterPlayerTurn(object oPC, json jState);

// ----------------------------------------------------------------
// NUI helpers
// ----------------------------------------------------------------

// A compact card-slot group: clickable, shows two text lines, can be highlighted
json CrdBuildCardCell(object oPC, string sBtnId, string sNameBind, string sStatBind, string sEncBind)
{
    float fW = GetNuiScaleDimension(oPC, 136.0);
    float fH = GetNuiScaleDimension(oPC, 72.0);
    float fLH = GetNuiScaleDimension(oPC, 20.0);

    json jName = NuiLabel(NuiBind(sNameBind), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jName = NuiHeight(jName, fLH);

    json jStat = NuiLabel(NuiBind(sStatBind), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jStat = NuiHeight(jStat, fLH);

    json jInner = JsonArray();
    jInner = JsonArrayInsert(jInner, NuiSpacer());
    jInner = JsonArrayInsert(jInner, jName);
    jInner = JsonArrayInsert(jInner, jStat);
    jInner = JsonArrayInsert(jInner, NuiSpacer());

    json jGroup = NuiGroup(NuiCol(jInner), TRUE, NUI_SCROLLBARS_NONE);
    jGroup = NuiId(jGroup, sBtnId);
    jGroup = NuiEncouraged(jGroup, NuiBind(sEncBind));
    jGroup = NuiWidth(jGroup, fW);
    jGroup = NuiHeight(jGroup, fH);
    return jGroup;
}

// Row of three card cells
json CrdBuildCardRow(object oPC, string sBtnPfx, string sNamePfx, string sStatPfx, string sEncPfx)
{
    json jRow = JsonArray();
    int i;
    for(i = 0; i < CRD_FIELD_SIZE; i++)
    {
        string sI = IntToString(i);
        jRow = JsonArrayInsert(jRow, CrdBuildCardCell(oPC,
            sBtnPfx + sI, sNamePfx + sI, sStatPfx + sI, sEncPfx + sI));
        if(i < CRD_FIELD_SIZE - 1)
            jRow = JsonArrayInsert(jRow, NuiSpacer());
    }
    return NuiRow(jRow);
}

// ----------------------------------------------------------------
// Game board window layout
// ----------------------------------------------------------------

json CrdBuildGameWindow(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, 28.0);
    float fLblH  = GetNuiScaleDimension(oPC, 22.0);
    float fLogH  = GetNuiScaleDimension(oPC, 46.0);
    float fFlvH  = GetNuiScaleDimension(oPC, 72.0);

    // ---- LEFT: game board ----

    // Opponent header
    json jOppName = NuiLabel(NuiBind(CRD_BIND_OPP_NAME), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jOppName = NuiHeight(jOppName, fLblH);
    json jOppHp = NuiLabel(NuiBind(CRD_BIND_OPP_HP), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jOppHp = NuiHeight(jOppHp, fLblH);
    json jOppHdr = JsonArray();
    jOppHdr = JsonArrayInsert(jOppHdr, jOppName);
    jOppHdr = JsonArrayInsert(jOppHdr, jOppHp);

    // Opponent field row
    json jOppField = CrdBuildCardRow(oPC,
        CRD_BTN_OF_PFX, CRD_BIND_OF_NAME_PFX, CRD_BIND_OF_STAT_PFX, CRD_BIND_OF_ENC_PFX);

    // Log area (2 lines in a fixed-height group)
    json jLog1 = NuiLabel(NuiBind(CRD_BIND_LOG1), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_BOTTOM));
    jLog1 = NuiHeight(jLog1, fLblH);
    json jLog2 = NuiLabel(NuiBind(CRD_BIND_LOG2), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_TOP));
    jLog2 = NuiHeight(jLog2, fLblH);
    json jLogCol = JsonArray();
    jLogCol = JsonArrayInsert(jLogCol, jLog1);
    jLogCol = JsonArrayInsert(jLogCol, jLog2);
    json jLogGrp = NuiGroup(NuiCol(jLogCol), FALSE, NUI_SCROLLBARS_NONE);
    jLogGrp = NuiHeight(jLogGrp, fLogH);

    // Player field row
    json jPlrField = CrdBuildCardRow(oPC,
        CRD_BTN_PF_PFX, CRD_BIND_PF_NAME_PFX, CRD_BIND_PF_STAT_PFX, CRD_BIND_PF_ENC_PFX);

    // Phase label
    json jPhaseLbl = NuiLabel(NuiBind(CRD_BIND_PHASE_LBL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jPhaseLbl = NuiHeight(jPhaseLbl, fLblH);

    // Player hand row
    json jPlrHand = CrdBuildCardRow(oPC,
        CRD_BTN_PH_PFX, CRD_BIND_PH_NAME_PFX, CRD_BIND_PH_STAT_PFX, CRD_BIND_PH_ENC_PFX);

    // Player HP
    json jPlrHp = NuiLabel(NuiBind(CRD_BIND_PLR_HP), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jPlrHp = NuiHeight(jPlrHp, fLblH);

    // Assemble left column
    float fLeftW = GetNuiScaleDimension(oPC, 440.0);
    json jLeft = JsonArray();
    jLeft = JsonArrayInsert(jLeft, NuiRow(jOppHdr));
    jLeft = JsonArrayInsert(jLeft, jOppField);
    jLeft = JsonArrayInsert(jLeft, jLogGrp);
    jLeft = JsonArrayInsert(jLeft, jPlrField);
    jLeft = JsonArrayInsert(jLeft, jPhaseLbl);
    jLeft = JsonArrayInsert(jLeft, jPlrHand);
    jLeft = JsonArrayInsert(jLeft, jPlrHp);

    // ---- RIGHT: detail panel + action buttons ----

    json jDetName = NuiLabel(NuiBind(CRD_BIND_DET_NAME), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jDetName = NuiHeight(jDetName, fLblH);
    json jDetRar = NuiLabel(NuiBind(CRD_BIND_DET_RARITY), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jDetRar = NuiHeight(jDetRar, fLblH);
    json jDetAtk = NuiLabel(NuiBind(CRD_BIND_DET_ATK), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jDetAtk = NuiHeight(jDetAtk, fLblH);
    json jDetDef = NuiLabel(NuiBind(CRD_BIND_DET_DEF), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jDetDef = NuiHeight(jDetDef, fLblH);
    json jAtkDefRow = JsonArray();
    jAtkDefRow = JsonArrayInsert(jAtkDefRow, jDetAtk);
    jAtkDefRow = JsonArrayInsert(jAtkDefRow, jDetDef);
    json jDetEff = NuiLabel(NuiBind(CRD_BIND_DET_EFFECT), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jDetEff = NuiHeight(jDetEff, fLblH);
    json jDetFlv = NuiGroup(NuiText(NuiBind(CRD_BIND_DET_FLAVOR), FALSE), FALSE, NUI_SCROLLBARS_NONE);
    jDetFlv = NuiHeight(jDetFlv, fFlvH);

    // Action buttons
    json jEndTurnBtn = NuiButton(JsonString("Zakończ turę"));
    jEndTurnBtn = NuiId(jEndTurnBtn, CRD_BTN_ENDTURN);
    jEndTurnBtn = NuiEnabled(jEndTurnBtn, NuiBind(CRD_BIND_ENDTURN_ENA));
    jEndTurnBtn = NuiHeight(jEndTurnBtn, fBtnH);

    json jConcedeBtn = NuiButton(JsonString("Poddaj się"));
    jConcedeBtn = NuiId(jConcedeBtn, CRD_BTN_CONCEDE);
    jConcedeBtn = NuiEnabled(jConcedeBtn, NuiBind(CRD_BIND_CONCEDE_ENA));
    jConcedeBtn = NuiHeight(jConcedeBtn, fBtnH);

    json jCollBtn = NuiButton(JsonString("Kolekcja"));
    jCollBtn = NuiId(jCollBtn, CRD_BTN_COLL);
    jCollBtn = NuiHeight(jCollBtn, fBtnH);

    json jDeckBtn = NuiButton(JsonString("Talia"));
    jDeckBtn = NuiId(jDeckBtn, CRD_BTN_DECK);
    jDeckBtn = NuiHeight(jDeckBtn, fBtnH);

    json jBtnRow1 = JsonArray();
    jBtnRow1 = JsonArrayInsert(jBtnRow1, jEndTurnBtn);
    jBtnRow1 = JsonArrayInsert(jBtnRow1, jConcedeBtn);
    json jBtnRow2 = JsonArray();
    jBtnRow2 = JsonArrayInsert(jBtnRow2, jCollBtn);
    jBtnRow2 = JsonArrayInsert(jBtnRow2, jDeckBtn);

    // Assemble right column
    float fRightW = GetNuiScaleDimension(oPC, 240.0);
    json jRight = JsonArray();
    jRight = JsonArrayInsert(jRight, jDetName);
    jRight = JsonArrayInsert(jRight, jDetRar);
    jRight = JsonArrayInsert(jRight, NuiRow(jAtkDefRow));
    jRight = JsonArrayInsert(jRight, jDetEff);
    jRight = JsonArrayInsert(jRight, jDetFlv);
    jRight = JsonArrayInsert(jRight, NuiSpacer());
    jRight = JsonArrayInsert(jRight, NuiRow(jBtnRow1));
    jRight = JsonArrayInsert(jRight, NuiRow(jBtnRow2));

    // Root row
    json jRoot = JsonArray();
    jRoot = JsonArrayInsert(jRoot, NuiWidth(NuiCol(jLeft),  fLeftW));
    jRoot = JsonArrayInsert(jRoot, NuiWidth(NuiCol(jRight), fRightW));
    return NuiRow(jRoot);
}

// ----------------------------------------------------------------
// Open / close the game window
// ----------------------------------------------------------------

void CrdOpenGameWindow(object oPC)
{
    if(NuiFindWindow(oPC, CRD_WINDOW) != 0)
    {
        int nToken = NuiFindWindow(oPC, CRD_WINDOW);
        CrdFeedGameBoard(oPC, nToken, GetLocalJson(oPC, CRD_LVAR_STATE));
        return;
    }

    float fX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))
                - GetNuiScaleDimension(oPC, CRD_W)) / 2.0;
    float fY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT))
                - GetNuiScaleDimension(oPC, CRD_H)) / 2.0;
    json jGeom = NuiRect(fX, fY, GetNuiScaleDimension(oPC, CRD_W), GetNuiScaleDimension(oPC, CRD_H));

    // Close button in title area via outer col
    json jCloseBtn = NuiButton(JsonString("X"));
    jCloseBtn = NuiId(jCloseBtn, CRD_BTN_CLOSE);
    jCloseBtn = NuiWidth(jCloseBtn,  GetNuiScaleDimension(oPC, 28.0));
    jCloseBtn = NuiHeight(jCloseBtn, GetNuiScaleDimension(oPC, 28.0));
    json jTitleRow = JsonArray();
    jTitleRow = JsonArrayInsert(jTitleRow, NuiLabel(JsonString("Zakrwawione Karty"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)));
    jTitleRow = JsonArrayInsert(jTitleRow, NuiSpacer());
    jTitleRow = JsonArrayInsert(jTitleRow, jCloseBtn);

    json jOuter = JsonArray();
    jOuter = JsonArrayInsert(jOuter, NuiRow(jTitleRow));
    jOuter = JsonArrayInsert(jOuter, NuiGroup(CrdBuildGameWindow(oPC), FALSE, NUI_SCROLLBARS_NONE));

    json jWin = NuiWindow(NuiCol(jOuter),
        JsonBool(FALSE),
        jGeom,
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE));

    int nToken = NuiCreate(oPC, jWin, CRD_WINDOW, CRD_EV_SCRIPT);
    CrdFeedGameBoard(oPC, nToken, GetLocalJson(oPC, CRD_LVAR_STATE));
}

// ----------------------------------------------------------------
// Feed game board binds
// ----------------------------------------------------------------

void CrdFeedDetail(object oPC, int nToken, json jState)
{
    int nSel  = JsonGetInt(JsonObjectGet(jState, "plr_sel"));
    json jHand = JsonObjectGet(jState, "plr_hand");
    int bHaveCard = (nSel >= 0 && nSel < JsonGetLength(jHand));

    if(bHaveCard)
    {
        int nId     = JsonGetInt(JsonArrayGet(jHand, nSel));
        int nEffect = CrdGetCardEffect(nId);
        NuiSetBind(oPC, nToken, CRD_BIND_DET_NAME,   JsonString(CrdGetCardName(nId)));
        NuiSetBind(oPC, nToken, CRD_BIND_DET_RARITY, JsonString(CrdGetRarityName(CrdGetCardRarity(nId))));
        NuiSetBind(oPC, nToken, CRD_BIND_DET_ATK,    JsonString("ATK: " + IntToString(CrdGetCardAtk(nId))));
        NuiSetBind(oPC, nToken, CRD_BIND_DET_DEF,    JsonString("OBR: " + IntToString(CrdGetCardDef(nId))));
        string sEff = CrdGetEffectName(nEffect);
        NuiSetBind(oPC, nToken, CRD_BIND_DET_EFFECT, JsonString(sEff != "" ? "Moc: " + sEff : "Brak mocy"));
        NuiSetBind(oPC, nToken, CRD_BIND_DET_FLAVOR, JsonString(CrdGetCardFlavor(nId)));
    }
    else
    {
        NuiSetBind(oPC, nToken, CRD_BIND_DET_NAME,   JsonString("— Wybierz kartę —"));
        NuiSetBind(oPC, nToken, CRD_BIND_DET_RARITY, JsonString(""));
        NuiSetBind(oPC, nToken, CRD_BIND_DET_ATK,    JsonString(""));
        NuiSetBind(oPC, nToken, CRD_BIND_DET_DEF,    JsonString(""));
        NuiSetBind(oPC, nToken, CRD_BIND_DET_EFFECT, JsonString(""));
        NuiSetBind(oPC, nToken, CRD_BIND_DET_FLAVOR, JsonString("Kliknij kartę w ręce, aby zobaczyć jej opis."));
    }
}

void CrdFeedGameBoard(object oPC, int nToken, json jState)
{
    string sPhase  = JsonGetString(JsonObjectGet(jState, "phase"));
    int nPlrHp     = JsonGetInt(JsonObjectGet(jState, "plr_hp"));
    int nOppHp     = JsonGetInt(JsonObjectGet(jState, "opp_hp"));
    string sOppName = JsonGetString(JsonObjectGet(jState, "opp_name"));
    int nPlrSel    = JsonGetInt(JsonObjectGet(jState, "plr_sel"));
    json jPlrHand  = JsonObjectGet(jState, "plr_hand");
    json jOppField = JsonObjectGet(jState, "opp_field");
    json jPlrField = JsonObjectGet(jState, "plr_field");
    json jLog      = JsonObjectGet(jState, "log");
    int nPlrDeck   = JsonGetLength(JsonObjectGet(jState, "plr_deck"));
    int nOppDeck   = JsonGetLength(JsonObjectGet(jState, "opp_deck"));

    NuiSetBind(oPC, nToken, CRD_BIND_OPP_NAME,
        JsonString(sOppName + "  Ręka: " + IntToString(JsonGetLength(JsonObjectGet(jState, "opp_hand")))));
    NuiSetBind(oPC, nToken, CRD_BIND_OPP_HP,
        JsonString("PŻ: " + IntToString(nOppHp) + "/20  Talia: " + IntToString(nOppDeck)));
    NuiSetBind(oPC, nToken, CRD_BIND_PLR_HP,
        JsonString("Twoje PŻ: " + IntToString(nPlrHp) + "/20  Talia: " + IntToString(nPlrDeck)));

    int nLogLen = JsonGetLength(jLog);
    NuiSetBind(oPC, nToken, CRD_BIND_LOG1,
        JsonString(nLogLen > 1 ? JsonGetString(JsonArrayGet(jLog, nLogLen - 2)) : ""));
    NuiSetBind(oPC, nToken, CRD_BIND_LOG2,
        JsonString(nLogLen > 0 ? JsonGetString(JsonArrayGet(jLog, nLogLen - 1)) : ""));

    string sPhaseLbl;
    if(sPhase == "play")          sPhaseLbl = "Twoja tura — zagraj kartę lub zakończ";
    else if(sPhase == "over_win") sPhaseLbl = ">> WYGRAŁEŚ! Nowa karta trafia do kolekcji. <<";
    else if(sPhase == "over_loss")sPhaseLbl = ">> PRZEGRAŁEŚ. Spróbuj ponownie. <<";
    else                          sPhaseLbl = "";
    NuiSetBind(oPC, nToken, CRD_BIND_PHASE_LBL, JsonString(sPhaseLbl));

    int bActive = (sPhase == "play");
    NuiSetBind(oPC, nToken, CRD_BIND_ENDTURN_ENA, JsonBool(bActive));
    NuiSetBind(oPC, nToken, CRD_BIND_CONCEDE_ENA, JsonBool(sPhase == "play" || sPhase == "over_win" || sPhase == "over_loss"));

    int i;

    // Opponent field slots
    for(i = 0; i < CRD_FIELD_SIZE; i++)
    {
        string sI = IntToString(i);
        if(i < JsonGetLength(jOppField))
        {
            json jCard   = JsonArrayGet(jOppField, i);
            int  nId     = JsonGetInt(JsonObjectGet(jCard, "id"));
            int  nCurDef = JsonGetInt(JsonObjectGet(jCard, "cur_def"));
            int  bShield = JsonGetInt(JsonObjectGet(jCard, "shield"));
            NuiSetBind(oPC, nToken, CRD_BIND_OF_NAME_PFX + sI,
                JsonString(CrdGetCardName(nId)));
            NuiSetBind(oPC, nToken, CRD_BIND_OF_STAT_PFX + sI,
                JsonString(CrdFieldCardLabel(nId, nCurDef, bShield)));
            NuiSetBind(oPC, nToken, CRD_BIND_OF_ENC_PFX + sI, JsonBool(FALSE));
        }
        else
        {
            NuiSetBind(oPC, nToken, CRD_BIND_OF_NAME_PFX + sI, JsonString(""));
            NuiSetBind(oPC, nToken, CRD_BIND_OF_STAT_PFX + sI, JsonString("— pusty slot —"));
            NuiSetBind(oPC, nToken, CRD_BIND_OF_ENC_PFX + sI,  JsonBool(FALSE));
        }
    }

    // Player field slots
    for(i = 0; i < CRD_FIELD_SIZE; i++)
    {
        string sI = IntToString(i);
        if(i < JsonGetLength(jPlrField))
        {
            json jCard   = JsonArrayGet(jPlrField, i);
            int  nId     = JsonGetInt(JsonObjectGet(jCard, "id"));
            int  nCurDef = JsonGetInt(JsonObjectGet(jCard, "cur_def"));
            int  bShield = JsonGetInt(JsonObjectGet(jCard, "shield"));
            NuiSetBind(oPC, nToken, CRD_BIND_PF_NAME_PFX + sI,
                JsonString(CrdGetCardName(nId)));
            NuiSetBind(oPC, nToken, CRD_BIND_PF_STAT_PFX + sI,
                JsonString(CrdFieldCardLabel(nId, nCurDef, bShield)));
            NuiSetBind(oPC, nToken, CRD_BIND_PF_ENC_PFX + sI, JsonBool(FALSE));
        }
        else
        {
            NuiSetBind(oPC, nToken, CRD_BIND_PF_NAME_PFX + sI,
                JsonString(nPlrSel >= 0 ? "[ Zagraj tutaj ]" : ""));
            NuiSetBind(oPC, nToken, CRD_BIND_PF_STAT_PFX + sI, JsonString("— pusty slot —"));
            NuiSetBind(oPC, nToken, CRD_BIND_PF_ENC_PFX + sI,  JsonBool(FALSE));
        }
    }

    // Player hand slots
    for(i = 0; i < CRD_HAND_SIZE; i++)
    {
        string sI = IntToString(i);
        if(i < JsonGetLength(jPlrHand))
        {
            int nId = JsonGetInt(JsonArrayGet(jPlrHand, i));
            NuiSetBind(oPC, nToken, CRD_BIND_PH_NAME_PFX + sI, JsonString(CrdGetCardName(nId)));
            NuiSetBind(oPC, nToken, CRD_BIND_PH_STAT_PFX + sI,
                JsonString(CrdHandCardLabel(nId)));
            NuiSetBind(oPC, nToken, CRD_BIND_PH_ENC_PFX + sI,  JsonBool(i == nPlrSel));
        }
        else
        {
            NuiSetBind(oPC, nToken, CRD_BIND_PH_NAME_PFX + sI, JsonString(""));
            NuiSetBind(oPC, nToken, CRD_BIND_PH_STAT_PFX + sI, JsonString("— pusta ręka —"));
            NuiSetBind(oPC, nToken, CRD_BIND_PH_ENC_PFX + sI,  JsonBool(FALSE));
        }
    }

    CrdFeedDetail(oPC, nToken, jState);
}

// ----------------------------------------------------------------
// Collection window
// ----------------------------------------------------------------

json CrdBuildCollectionWindow(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, 26.0);
    float fRowH = GetNuiScaleDimension(oPC, 26.0);
    float fListH = GetNuiScaleDimension(oPC, 340.0);

    json jNameLbl = NuiLabel(NuiBind(CRD_BIND_COLL_NAME), JsonInt(NUI_HALIGN_LEFT),   JsonInt(NUI_VALIGN_MIDDLE));
    json jStatLbl = NuiLabel(NuiBind(CRD_BIND_COLL_STAT), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jStatLbl = NuiWidth(jStatLbl, GetNuiScaleDimension(oPC, 100.0));
    json jQtyLbl  = NuiLabel(NuiBind(CRD_BIND_COLL_QTY),  JsonInt(NUI_HALIGN_RIGHT),  JsonInt(NUI_VALIGN_MIDDLE));
    jQtyLbl = NuiWidth(jQtyLbl, GetNuiScaleDimension(oPC, 36.0));

    json jCellRow = JsonArray();
    jCellRow = JsonArrayInsert(jCellRow, jNameLbl);
    jCellRow = JsonArrayInsert(jCellRow, jStatLbl);
    jCellRow = JsonArrayInsert(jCellRow, jQtyLbl);
    json jCell = NuiGroup(NuiRow(jCellRow), TRUE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, CRD_BTN_COLL_ROW);
    jCell = NuiEncouraged(jCell, NuiBind(CRD_BIND_COLL_ENC));

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind(CRD_BIND_COLL_CNT), fRowH);
    jList = NuiHeight(jList, fListH);

    json jCloseBtn = NuiButton(JsonString("Zamknij"));
    jCloseBtn = NuiId(jCloseBtn, CRD_BTN_COLL_CLOSE);
    jCloseBtn = NuiWidth(jCloseBtn, GetNuiScaleDimension(oPC, 100.0));
    jCloseBtn = NuiHeight(jCloseBtn, fBtnH);

    json jBotRow = JsonArray();
    jBotRow = JsonArrayInsert(jBotRow, NuiSpacer());
    jBotRow = JsonArrayInsert(jBotRow, jCloseBtn);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jList);
    jCol = JsonArrayInsert(jCol, NuiRow(jBotRow));
    return NuiCol(jCol);
}

void CrdOpenCollection(object oPC)
{
    if(NuiFindWindow(oPC, CRD_WIN_COLL) != 0)
        NuiDestroy(oPC, NuiFindWindow(oPC, CRD_WIN_COLL));

    float fW = GetNuiScaleDimension(oPC, 480.0);
    float fH = GetNuiScaleDimension(oPC, 420.0);
    float fX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - fW) / 2.0;
    float fY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - fH) / 2.0;

    json jWin = NuiWindow(CrdBuildCollectionWindow(oPC),
        JsonString("Kolekcja Kart"),
        NuiRect(fX, fY, fW, fH),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(TRUE), JsonBool(FALSE), JsonBool(TRUE));

    int nToken = NuiCreate(oPC, jWin, CRD_WIN_COLL, CRD_EV_SCRIPT);
    CrdFeedCollection(oPC, nToken);
}

void CrdFeedCollection(object oPC, int nToken)
{
    json jColl = CrdGetCollection(oPC);
    int nLen = JsonGetLength(jColl);
    json jNames = JsonArray(), jStats = JsonArray(), jQtys = JsonArray(), jEncs = JsonArray();
    int nSel = GetLocalInt(oPC, CRD_LVAR_COLL_SEL);
    int i;
    for(i = 0; i < nLen; i++)
    {
        json jRow = JsonArrayGet(jColl, i);
        int nId   = JsonGetInt(JsonObjectGet(jRow, "card_id"));
        int nQty  = JsonGetInt(JsonObjectGet(jRow, "quantity"));
        string sStat = "ATK:" + IntToString(CrdGetCardAtk(nId)) +
                       " OBR:" + IntToString(CrdGetCardDef(nId)) +
                       "  " + CrdGetRarityName(CrdGetCardRarity(nId));
        string sEff = CrdGetEffectName(CrdGetCardEffect(nId));
        if(sEff != "") sStat = sStat + " [" + sEff + "]";
        jNames = JsonArrayInsert(jNames, JsonString(CrdGetCardName(nId)));
        jStats = JsonArrayInsert(jStats, JsonString(sStat));
        jQtys  = JsonArrayInsert(jQtys,  JsonString("x" + IntToString(nQty)));
        jEncs  = JsonArrayInsert(jEncs,  JsonBool(i == nSel));
    }
    NuiSetBind(oPC, nToken, CRD_BIND_COLL_NAME, jNames);
    NuiSetBind(oPC, nToken, CRD_BIND_COLL_STAT, jStats);
    NuiSetBind(oPC, nToken, CRD_BIND_COLL_QTY,  jQtys);
    NuiSetBind(oPC, nToken, CRD_BIND_COLL_ENC,  jEncs);
    NuiSetBind(oPC, nToken, CRD_BIND_COLL_CNT,  JsonInt(nLen));
}

// ----------------------------------------------------------------
// Deck builder window
// ----------------------------------------------------------------

json CrdBuildDeckWindow(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, 26.0);
    float fSlotH = GetNuiScaleDimension(oPC, 26.0);
    float fBtnW  = GetNuiScaleDimension(oPC, 32.0);
    float fLblW  = GetNuiScaleDimension(oPC, 160.0);

    json jInfoLbl = NuiLabel(NuiBind(CRD_BIND_DS_INFO), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jInfoLbl = NuiHeight(jInfoLbl, fBtnH);

    // 10 deck slots
    json jSlotCol = JsonArray();
    jSlotCol = JsonArrayInsert(jSlotCol, jInfoLbl);
    int i;
    for(i = 0; i < CRD_DECK_SIZE; i++)
    {
        string sI = IntToString(i);
        json jSlotLbl = NuiLabel(NuiBind(CRD_BIND_DS_SLOT_PFX + sI),
            JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
        jSlotLbl = NuiWidth(jSlotLbl, fLblW);
        jSlotLbl = NuiHeight(jSlotLbl, fSlotH);

        json jAddBtn = NuiButton(JsonString("+"));
        jAddBtn = NuiId(jAddBtn, CRD_BTN_DS_ADD_PFX + sI);
        jAddBtn = NuiEnabled(jAddBtn, NuiBind(CRD_BIND_DS_ADD_PFX + sI));
        jAddBtn = NuiWidth(jAddBtn, fBtnW);
        jAddBtn = NuiHeight(jAddBtn, fSlotH);

        json jRemBtn = NuiButton(JsonString("-"));
        jRemBtn = NuiId(jRemBtn, CRD_BTN_DS_REM_PFX + sI);
        jRemBtn = NuiEnabled(jRemBtn, NuiBind(CRD_BIND_DS_REM_PFX + sI));
        jRemBtn = NuiWidth(jRemBtn, fBtnW);
        jRemBtn = NuiHeight(jRemBtn, fSlotH);

        json jSlotRow = JsonArray();
        jSlotRow = JsonArrayInsert(jSlotRow, NuiLabel(JsonString(IntToString(i + 1) + "."),
            JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE)));
        jSlotRow = JsonArrayInsert(jSlotRow, jSlotLbl);
        jSlotRow = JsonArrayInsert(jSlotRow, jAddBtn);
        jSlotRow = JsonArrayInsert(jSlotRow, jRemBtn);
        jSlotCol = JsonArrayInsert(jSlotCol, NuiRow(jSlotRow));
    }

    json jSaveBtn = NuiButton(JsonString("Zapisz talię"));
    jSaveBtn = NuiId(jSaveBtn, CRD_BTN_DECK_SAVE);
    jSaveBtn = NuiHeight(jSaveBtn, fBtnH);

    json jCloseBtn = NuiButton(JsonString("Anuluj"));
    jCloseBtn = NuiId(jCloseBtn, CRD_BTN_DECK_CLOSE);
    jCloseBtn = NuiHeight(jCloseBtn, fBtnH);

    json jBotRow = JsonArray();
    jBotRow = JsonArrayInsert(jBotRow, jSaveBtn);
    jBotRow = JsonArrayInsert(jBotRow, NuiSpacer());
    jBotRow = JsonArrayInsert(jBotRow, jCloseBtn);
    jSlotCol = JsonArrayInsert(jSlotCol, NuiRow(jBotRow));

    return NuiCol(jSlotCol);
}

void CrdOpenDeckBuilder(object oPC)
{
    if(NuiFindWindow(oPC, CRD_WIN_DECK) != 0)
        NuiDestroy(oPC, NuiFindWindow(oPC, CRD_WIN_DECK));

    // Load current deck into draft
    json jDeck = CrdGetDeck(oPC);
    while(JsonGetLength(jDeck) < CRD_DECK_SIZE)
        jDeck = JsonArrayInsert(jDeck, JsonInt(0));
    SetLocalJson(oPC, CRD_LVAR_DECK_DRAFT, jDeck);

    float fW = GetNuiScaleDimension(oPC, 320.0);
    float fH = GetNuiScaleDimension(oPC, 440.0);
    float fX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - fW) / 2.0;
    float fY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - fH) / 2.0;

    json jWin = NuiWindow(CrdBuildDeckWindow(oPC),
        JsonString("Budowanie Talii"),
        NuiRect(fX, fY, fW, fH),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(TRUE), JsonBool(FALSE), JsonBool(TRUE));

    int nToken = NuiCreate(oPC, jWin, CRD_WIN_DECK, CRD_EV_SCRIPT);
    CrdFeedDeckBuilder(oPC, nToken);
}

void CrdFeedDeckBuilder(object oPC, int nToken)
{
    json jDraft = GetLocalJson(oPC, CRD_LVAR_DECK_DRAFT);
    int nFilled = 0;
    int i;
    for(i = 0; i < CRD_DECK_SIZE; i++)
    {
        int nId = JsonGetInt(JsonArrayGet(jDraft, i));
        string sSlot = (nId > 0) ? CrdGetCardName(nId) : "— (puste) —";
        NuiSetBind(oPC, nToken, CRD_BIND_DS_SLOT_PFX + IntToString(i), JsonString(sSlot));
        NuiSetBind(oPC, nToken, CRD_BIND_DS_ADD_PFX + IntToString(i), JsonBool(FALSE));
        NuiSetBind(oPC, nToken, CRD_BIND_DS_REM_PFX + IntToString(i), JsonBool(nId > 0));
        if(nId > 0) nFilled++;
    }
    // Enable "add" only on the first empty slot
    for(i = 0; i < CRD_DECK_SIZE; i++)
    {
        int nId = JsonGetInt(JsonArrayGet(jDraft, i));
        if(nId == 0)
        {
            NuiSetBind(oPC, nToken, CRD_BIND_DS_ADD_PFX + IntToString(i), JsonBool(TRUE));
            break;
        }
    }
    NuiSetBind(oPC, nToken, CRD_BIND_DS_INFO,
        JsonString("Karty w talii: " + IntToString(nFilled) + "/" + IntToString(CRD_DECK_SIZE)));
}

// ----------------------------------------------------------------
// Game start
// ----------------------------------------------------------------

void CrdStartGame(object oPC, int nDifficulty, string sOppName)
{
    // Build player deck from saved deck, fallback to collection
    json jPlrDeck = CrdGetDeck(oPC);
    if(JsonGetLength(jPlrDeck) < CRD_DECK_SIZE)
    {
        json jColl = CrdGetCollection(oPC);
        jPlrDeck   = JsonArray();
        int i, nLen = JsonGetLength(jColl);
        for(i = 0; i < nLen && JsonGetLength(jPlrDeck) < CRD_DECK_SIZE; i++)
        {
            json jRow = JsonArrayGet(jColl, i);
            int nId   = JsonGetInt(JsonObjectGet(jRow, "card_id"));
            int nQty  = JsonGetInt(JsonObjectGet(jRow, "quantity"));
            int q;
            for(q = 0; q < nQty && JsonGetLength(jPlrDeck) < CRD_DECK_SIZE; q++)
                jPlrDeck = JsonArrayInsert(jPlrDeck, JsonInt(nId));
        }
    }
    jPlrDeck = CrdShuffle(jPlrDeck);

    json jOppDeck = CrdGetNpcDeck(nDifficulty);

    // Deal 3 cards to each player
    json jPlrHand = JsonArray(), jOppHand = JsonArray();
    int i;
    for(i = 0; i < CRD_HAND_SIZE; i++)
    {
        if(JsonGetLength(jPlrDeck) > 0)
        {
            jPlrHand = JsonArrayInsert(jPlrHand, JsonArrayGet(jPlrDeck, 0));
            jPlrDeck = JsonArrayRemove(jPlrDeck, 0);
        }
        if(JsonGetLength(jOppDeck) > 0)
        {
            jOppHand = JsonArrayInsert(jOppHand, JsonArrayGet(jOppDeck, 0));
            jOppDeck = JsonArrayRemove(jOppDeck, 0);
        }
    }

    json jState = JsonObject();
    jState = JsonObjectSet(jState, "phase",     JsonString("play"));
    jState = JsonObjectSet(jState, "plr_hp",    JsonInt(CRD_STARTING_HP));
    jState = JsonObjectSet(jState, "opp_hp",    JsonInt(CRD_STARTING_HP));
    jState = JsonObjectSet(jState, "plr_hand",  jPlrHand);
    jState = JsonObjectSet(jState, "opp_hand",  jOppHand);
    jState = JsonObjectSet(jState, "plr_field", JsonArray());
    jState = JsonObjectSet(jState, "opp_field", JsonArray());
    jState = JsonObjectSet(jState, "plr_deck",  jPlrDeck);
    jState = JsonObjectSet(jState, "opp_deck",  jOppDeck);
    jState = JsonObjectSet(jState, "plr_sel",   JsonInt(-1));
    jState = JsonObjectSet(jState, "opp_name",  JsonString(sOppName));
    jState = JsonObjectSet(jState, "opp_diff",  JsonInt(nDifficulty));
    jState = JsonObjectSet(jState, "log",       JsonArray());

    SetLocalJson(oPC, CRD_LVAR_STATE, jState);
    CrdOpenGameWindow(oPC);
}

// ----------------------------------------------------------------
// Game actions
// ----------------------------------------------------------------

// Hand card clicked: select / deselect
void CrdHandClick(object oPC, int nIdx)
{
    json jState = GetLocalJson(oPC, CRD_LVAR_STATE);
    if(JsonGetString(JsonObjectGet(jState, "phase")) != "play") return;

    json jHand = JsonObjectGet(jState, "plr_hand");
    if(nIdx < 0 || nIdx >= JsonGetLength(jHand)) return;

    int nCurSel = JsonGetInt(JsonObjectGet(jState, "plr_sel"));
    jState = JsonObjectSet(jState, "plr_sel", JsonInt(nCurSel == nIdx ? -1 : nIdx));
    SetLocalJson(oPC, CRD_LVAR_STATE, jState);

    int nToken = NuiFindWindow(oPC, CRD_WINDOW);
    if(nToken) CrdFeedGameBoard(oPC, nToken, jState);
}

// Player field slot clicked: play selected hand card here (if empty)
void CrdFieldClick(object oPC, int nFieldIdx)
{
    json jState = GetLocalJson(oPC, CRD_LVAR_STATE);
    if(JsonGetString(JsonObjectGet(jState, "phase")) != "play") return;

    int nSel = JsonGetInt(JsonObjectGet(jState, "plr_sel"));
    if(nSel < 0) return;  // no card selected

    json jHand  = JsonObjectGet(jState, "plr_hand");
    json jField = JsonObjectGet(jState, "plr_field");

    if(nSel >= JsonGetLength(jHand)) return;
    if(nFieldIdx < JsonGetLength(jField)) return;  // slot already occupied
    if(JsonGetLength(jField) >= CRD_FIELD_SIZE) return;

    int nId = JsonGetInt(JsonArrayGet(jHand, nSel));

    // Remove from hand
    jHand  = JsonArrayRemove(jHand, nSel);

    // Apply immediate Heal effect when played
    if(CrdGetCardEffect(nId) == CRD_EFFECT_HEAL)
    {
        int nHp = JsonGetInt(JsonObjectGet(jState, "plr_hp"));
        nHp = (nHp + CRD_HEAL_AMOUNT > CRD_STARTING_HP) ? CRD_STARTING_HP : nHp + CRD_HEAL_AMOUNT;
        jState = JsonObjectSet(jState, "plr_hp", JsonInt(nHp));
        jState = CrdAddLogMsg(jState, "Leczenie: +" + IntToString(CRD_HEAL_AMOUNT) + " PŻ.");
    }

    jField = JsonArrayInsert(jField, CrdMakeFieldCard(nId));
    jState = JsonObjectSet(jState, "plr_hand",  jHand);
    jState = JsonObjectSet(jState, "plr_field", jField);
    jState = JsonObjectSet(jState, "plr_sel",   JsonInt(-1));
    jState = CrdAddLogMsg(jState, "Grasz: " + CrdGetCardName(nId));

    SetLocalJson(oPC, CRD_LVAR_STATE, jState);

    int nToken = NuiFindWindow(oPC, CRD_WINDOW);
    if(nToken) CrdFeedGameBoard(oPC, nToken, jState);
}

// ----------------------------------------------------------------
// Combat logic
// ----------------------------------------------------------------

// Returns index of best attack target in jField, or -1 if empty
int CrdFindTarget(json jField)
{
    int nLen = JsonGetLength(jField);
    if(nLen == 0) return -1;

    int i, nTauntIdx = -1, nLowestDef = 9999, nLowestIdx = 0;
    for(i = 0; i < nLen; i++)
    {
        json jCard  = JsonArrayGet(jField, i);
        int  nId    = JsonGetInt(JsonObjectGet(jCard, "id"));
        int  nCurDf = JsonGetInt(JsonObjectGet(jCard, "cur_def"));
        if(CrdGetCardEffect(nId) == CRD_EFFECT_TAUNT && nTauntIdx < 0)
            nTauntIdx = i;
        if(nCurDf < nLowestDef) { nLowestDef = nCurDf; nLowestIdx = i; }
    }
    return (nTauntIdx >= 0) ? nTauntIdx : nLowestIdx;
}

// Apply jDmgArr (JsonArray of int damage per slot) to jField; returns surviving cards
json CrdApplyDamage(json jField, json jDmgArr)
{
    json jResult = JsonArray();
    int i, nLen = JsonGetLength(jField);
    for(i = 0; i < nLen; i++)
    {
        json jCard   = JsonArrayGet(jField, i);
        int  nCurDef = JsonGetInt(JsonObjectGet(jCard, "cur_def"));
        int  bShield = JsonGetInt(JsonObjectGet(jCard, "shield"));
        int  nDmg    = (i < JsonGetLength(jDmgArr)) ? JsonGetInt(JsonArrayGet(jDmgArr, i)) : 0;

        if(nDmg <= 0) { jResult = JsonArrayInsert(jResult, jCard); continue; }

        if(bShield)
        {
            // Shield absorbs one lethal hit, then expires
            jCard = JsonObjectSet(jCard, "shield", JsonBool(FALSE));
            jResult = JsonArrayInsert(jResult, jCard);
            continue;
        }

        int nNewDef = nCurDef - nDmg;
        if(nNewDef > 0)
        {
            jCard = JsonObjectSet(jCard, "cur_def", JsonInt(nNewDef));
            jResult = JsonArrayInsert(jResult, jCard);
        }
        // else: card destroyed, not added to result
    }
    return jResult;
}

// Calculate damage arrays and HP overflow for a set of attackers vs defenders
// Returns {dmg_arr: [...], hp_dmg: int}
json CrdCalcDamage(json jAttackers, json jDefenders)
{
    int nDefLen = JsonGetLength(jDefenders);
    json jDmgArr = JsonArray();
    int k;
    for(k = 0; k < nDefLen; k++)
        jDmgArr = JsonArrayInsert(jDmgArr, JsonInt(0));

    int nHpDmg = 0;
    int i, nAttLen = JsonGetLength(jAttackers);
    for(i = 0; i < nAttLen; i++)
    {
        json jCard = JsonArrayGet(jAttackers, i);
        int  nId   = JsonGetInt(JsonObjectGet(jCard, "id"));
        int  nAtk  = CrdGetCardAtk(nId);
        int  nHits = (CrdGetCardEffect(nId) == CRD_EFFECT_DOUBLE) ? 2 : 1;
        int  nTgt  = CrdFindTarget(jDefenders);
        int  s;
        for(s = 0; s < nHits; s++)
        {
            if(nTgt >= 0)
            {
                int nCur = JsonGetInt(JsonArrayGet(jDmgArr, nTgt));
                jDmgArr  = JsonArraySet(jDmgArr, nTgt, JsonInt(nCur + nAtk));
            }
            else
                nHpDmg += nAtk;
        }
    }

    json jResult = JsonObject();
    jResult = JsonObjectSet(jResult, "dmg_arr", jDmgArr);
    jResult = JsonObjectSet(jResult, "hp_dmg",  JsonInt(nHpDmg));
    return jResult;
}

json CrdResolveCombat(json jState)
{
    json jPlrField = JsonObjectGet(jState, "plr_field");
    json jOppField = JsonObjectGet(jState, "opp_field");
    int  nPlrHp    = JsonGetInt(JsonObjectGet(jState, "plr_hp"));
    int  nOppHp    = JsonGetInt(JsonObjectGet(jState, "opp_hp"));

    // Poison: surviving field cards with POISON deal 1 HP damage to the opponent
    int i;
    for(i = 0; i < JsonGetLength(jPlrField); i++)
    {
        int nId = JsonGetInt(JsonObjectGet(JsonArrayGet(jPlrField, i), "id"));
        if(CrdGetCardEffect(nId) == CRD_EFFECT_POISON) nOppHp -= CRD_POISON_DAMAGE;
    }
    for(i = 0; i < JsonGetLength(jOppField); i++)
    {
        int nId = JsonGetInt(JsonObjectGet(JsonArrayGet(jOppField, i), "id"));
        if(CrdGetCardEffect(nId) == CRD_EFFECT_POISON) nPlrHp -= CRD_POISON_DAMAGE;
    }

    // Simultaneous combat — calculate before applying
    json jPlrAtk = CrdCalcDamage(jPlrField, jOppField);
    json jOppAtk = CrdCalcDamage(jOppField, jPlrField);

    nOppHp -= JsonGetInt(JsonObjectGet(jPlrAtk, "hp_dmg"));
    nPlrHp -= JsonGetInt(JsonObjectGet(jOppAtk, "hp_dmg"));

    jOppField = CrdApplyDamage(jOppField, JsonObjectGet(jPlrAtk, "dmg_arr"));
    jPlrField = CrdApplyDamage(jPlrField, JsonObjectGet(jOppAtk, "dmg_arr"));

    jState = JsonObjectSet(jState, "plr_field", jPlrField);
    jState = JsonObjectSet(jState, "opp_field", jOppField);
    jState = JsonObjectSet(jState, "plr_hp",    JsonInt(nPlrHp));
    jState = JsonObjectSet(jState, "opp_hp",    JsonInt(nOppHp));
    return jState;
}

// Returns 1=player wins, -1=player loses, 2=draw, 0=ongoing
int CrdCheckWin(json jState)
{
    int nPlrHp = JsonGetInt(JsonObjectGet(jState, "plr_hp"));
    int nOppHp = JsonGetInt(JsonObjectGet(jState, "opp_hp"));
    if(nPlrHp <= 0 && nOppHp <= 0) return 2;
    if(nOppHp <= 0) return 1;
    if(nPlrHp <= 0) return -1;

    // Both out of cards and HP still positive: whoever leads wins
    int nPlrCards = JsonGetLength(JsonObjectGet(jState, "plr_hand")) +
                    JsonGetLength(JsonObjectGet(jState, "plr_deck")) +
                    JsonGetLength(JsonObjectGet(jState, "plr_field"));
    int nOppCards = JsonGetLength(JsonObjectGet(jState, "opp_hand")) +
                    JsonGetLength(JsonObjectGet(jState, "opp_deck")) +
                    JsonGetLength(JsonObjectGet(jState, "opp_field"));
    if(nPlrCards == 0 && nOppCards == 0)
    {
        if(nPlrHp > nOppHp) return 1;
        if(nOppHp > nPlrHp) return -1;
        return 2;
    }
    return 0;
}

// NPC plays its best card to field
json CrdNpcPlayCard(json jState)
{
    json jOppHand  = JsonObjectGet(jState, "opp_hand");
    json jOppField = JsonObjectGet(jState, "opp_field");
    int  nHandLen  = JsonGetLength(jOppHand);

    if(nHandLen == 0 || JsonGetLength(jOppField) >= CRD_FIELD_SIZE)
        return jState;

    // Pick highest ATK+DEF (simple heuristic)
    int i, nBestIdx = 0, nBestScore = -1;
    for(i = 0; i < nHandLen; i++)
    {
        int nId    = JsonGetInt(JsonArrayGet(jOppHand, i));
        int nScore = CrdGetCardAtk(nId) + CrdGetCardDef(nId);
        if(nScore > nBestScore) { nBestScore = nScore; nBestIdx = i; }
    }

    int nPlayId = JsonGetInt(JsonArrayGet(jOppHand, nBestIdx));
    jOppHand = JsonArrayRemove(jOppHand, nBestIdx);

    if(CrdGetCardEffect(nPlayId) == CRD_EFFECT_HEAL)
    {
        int nHp = JsonGetInt(JsonObjectGet(jState, "opp_hp"));
        nHp = (nHp + CRD_HEAL_AMOUNT > CRD_STARTING_HP) ? CRD_STARTING_HP : nHp + CRD_HEAL_AMOUNT;
        jState = JsonObjectSet(jState, "opp_hp", JsonInt(nHp));
    }

    jOppField = JsonArrayInsert(jOppField, CrdMakeFieldCard(nPlayId));
    jState = JsonObjectSet(jState, "opp_hand",  jOppHand);
    jState = JsonObjectSet(jState, "opp_field", jOppField);
    jState = CrdAddLogMsg(jState, "Wróg gra: " + CrdGetCardName(nPlayId));
    return jState;
}

// Called after player presses End Turn — drives NPC turn + combat + player draw
json CrdAfterPlayerTurn(object oPC, json jState)
{
    // 1. NPC draws
    json jOppHand = JsonObjectGet(jState, "opp_hand");
    json jOppDeck = JsonObjectGet(jState, "opp_deck");
    if(JsonGetLength(jOppHand) < CRD_MAX_HAND && JsonGetLength(jOppDeck) > 0)
    {
        int nId = JsonGetInt(JsonArrayGet(jOppDeck, 0));
        jOppDeck = JsonArrayRemove(jOppDeck, 0);
        jOppHand = JsonArrayInsert(jOppHand, JsonInt(nId));
        jState = JsonObjectSet(jState, "opp_hand", jOppHand);
        jState = JsonObjectSet(jState, "opp_deck", jOppDeck);
    }
    else if(JsonGetLength(jOppDeck) == 0 && JsonGetLength(jOppHand) == 0 &&
            JsonGetLength(JsonObjectGet(jState, "opp_field")) == 0)
    {
        int nHp = JsonGetInt(JsonObjectGet(jState, "opp_hp")) - 1;
        jState = JsonObjectSet(jState, "opp_hp", JsonInt(nHp));
        jState = CrdAddLogMsg(jState, "Talia wroga wyczerpana! -1 PŻ.");
    }

    // 2. NPC plays
    jState = CrdNpcPlayCard(jState);

    // 3. Combat
    jState = CrdResolveCombat(jState);
    jState = CrdAddLogMsg(jState, "— walka rozstrzygnięta —");

    // 4. Win check
    int nWin = CrdCheckWin(jState);
    if(nWin != 0)
    {
        jState = JsonObjectSet(jState, "phase", JsonString(nWin >= 1 ? "over_win" : "over_loss"));
        return jState;
    }

    // 5. Player draws
    json jPlrHand = JsonObjectGet(jState, "plr_hand");
    json jPlrDeck = JsonObjectGet(jState, "plr_deck");
    if(JsonGetLength(jPlrHand) < CRD_MAX_HAND && JsonGetLength(jPlrDeck) > 0)
    {
        int nId = JsonGetInt(JsonArrayGet(jPlrDeck, 0));
        jPlrDeck = JsonArrayRemove(jPlrDeck, 0);
        jPlrHand = JsonArrayInsert(jPlrHand, JsonInt(nId));
        jState = JsonObjectSet(jState, "plr_hand", jPlrHand);
        jState = JsonObjectSet(jState, "plr_deck", jPlrDeck);
        jState = CrdAddLogMsg(jState, "Dobierasz: " + CrdGetCardName(JsonGetInt(JsonArrayGet(jPlrHand, JsonGetLength(jPlrHand)-1))));
    }
    else if(JsonGetLength(jPlrDeck) == 0 && JsonGetLength(jPlrHand) == 0 &&
            JsonGetLength(JsonObjectGet(jState, "plr_field")) == 0)
    {
        int nHp = JsonGetInt(JsonObjectGet(jState, "plr_hp")) - 1;
        jState = JsonObjectSet(jState, "plr_hp", JsonInt(nHp));
        jState = CrdAddLogMsg(jState, "Twoja talia wyczerpana! -1 PŻ.");
        nWin = CrdCheckWin(jState);
        if(nWin != 0)
        {
            jState = JsonObjectSet(jState, "phase", JsonString(nWin >= 1 ? "over_win" : "over_loss"));
            return jState;
        }
    }

    jState = JsonObjectSet(jState, "phase",   JsonString("play"));
    jState = JsonObjectSet(jState, "plr_sel", JsonInt(-1));
    return jState;
}

void CrdEndGame(object oPC, int nResult)
{
    json jState = GetLocalJson(oPC, CRD_LVAR_STATE);
    int nDiff = JsonGetInt(JsonObjectGet(jState, "opp_diff"));

    if(nResult == 1)
        CrdGrantRewardCard(oPC, nDiff);
    else if(nResult == -1)
        SendMessageToPC(oPC, "[Zakrwawione Karty] Przegrałeś. Spróbuj silniejszej talii.");
    else
        SendMessageToPC(oPC, "[Zakrwawione Karty] Remis!");

    if(nResult != 0)
        CrdRecordResult(oPC, nResult == 1);

    DeleteLocalJson(oPC, CRD_LVAR_STATE);
    NuiDestroy(oPC, NuiFindWindow(oPC, CRD_WINDOW));
}

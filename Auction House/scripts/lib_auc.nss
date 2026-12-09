#include "lib_auc_def"

// ----------------------------------------------------------------
// Tab bar (shared across all views)
// ----------------------------------------------------------------

json AucBuildTabRow(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, 28.0);
    float fBtnW = GetNuiScaleDimension(oPC, 130.0);

    json jBrowse = NuiButton(JsonString("Przeglądaj"));
    jBrowse = NuiId(jBrowse, AUC_BTN_BROWSE);
    jBrowse = NuiWidth(jBrowse, fBtnW);
    jBrowse = NuiHeight(jBrowse, fBtnH);

    json jMy = NuiButton(JsonString("Moje aukcje"));
    jMy = NuiId(jMy, AUC_BTN_MY_LISTINGS);
    jMy = NuiWidth(jMy, fBtnW);
    jMy = NuiHeight(jMy, fBtnH);

    json jBids = NuiButton(JsonString("Moje oferty"));
    jBids = NuiId(jBids, AUC_BTN_MY_BIDS);
    jBids = NuiWidth(jBids, fBtnW);
    jBids = NuiHeight(jBids, fBtnH);

    json jClose = NuiButton(JsonString("✕"));
    jClose = NuiId(jClose, AUC_BTN_CLOSE);
    jClose = NuiWidth(jClose, GetNuiScaleDimension(oPC, 32.0));
    jClose = NuiHeight(jClose, fBtnH);

    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, jBrowse);
    jRow = JsonArrayInsert(jRow, jMy);
    jRow = JsonArrayInsert(jRow, jBids);
    jRow = JsonArrayInsert(jRow, NuiSpacer());
    jRow = JsonArrayInsert(jRow, jClose);
    return NuiRow(jRow);
}

// ----------------------------------------------------------------
// Browse view
// ----------------------------------------------------------------

json AucBuildBrowseView(object oPC)
{
    float fRowH    = GetNuiScaleDimension(oPC, 26.0);
    float fBtnH    = GetNuiScaleDimension(oPC, 28.0);
    float fListW   = GetNuiScaleDimension(oPC, 440.0);
    float fIconW   = GetNuiScaleDimension(oPC, 26.0);
    float fSellerW = GetNuiScaleDimension(oPC, 100.0);
    float fPriceW  = GetNuiScaleDimension(oPC, 72.0);
    float fTimeW   = GetNuiScaleDimension(oPC, 46.0);

    // List template row: icon | name | seller | price | time
    json jIcon = NuiImage(NuiBind(AUC_BRW_ICONS));
    jIcon = NuiWidth(jIcon, fIconW);
    jIcon = NuiHeight(jIcon, fIconW);

    json jName = NuiLabel(NuiBind(AUC_BRW_NAMES), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));

    json jSeller = NuiLabel(NuiBind(AUC_BRW_SELLERS), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jSeller = NuiWidth(jSeller, fSellerW);

    json jPrice = NuiLabel(NuiBind(AUC_BRW_PRICES), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jPrice = NuiWidth(jPrice, fPriceW);
    jPrice = NuiStyleForegroundColor(jPrice, NuiColor(185, 150, 100, 255));

    json jTime = NuiLabel(NuiBind(AUC_BRW_TIMES), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jTime = NuiWidth(jTime, fTimeW);

    json jCellRow = JsonArray();
    jCellRow = JsonArrayInsert(jCellRow, NuiWidth(NuiCol(JsonArrayInsert(JsonArray(), jIcon)), fIconW));
    jCellRow = JsonArrayInsert(jCellRow, jName);
    jCellRow = JsonArrayInsert(jCellRow, jSeller);
    jCellRow = JsonArrayInsert(jCellRow, jPrice);
    jCellRow = JsonArrayInsert(jCellRow, jTime);

    json jCell = NuiGroup(NuiRow(jCellRow), FALSE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, AUC_BTN_BROWSE_ROW);
    jCell = NuiEncouraged(jCell, NuiBind(AUC_BRW_ENC));

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    float fListH = GetNuiScaleDimension(oPC, 440.0);
    json jList = NuiList(jTmpl, NuiBind(AUC_BRW_COUNT), fRowH);
    jList = NuiHeight(jList, fListH);

    // Left column: list + List Item button
    json jListBtn = NuiButton(JsonString("Wystaw przedmiot"));
    jListBtn = NuiId(jListBtn, AUC_BTN_LIST_ITEM);
    jListBtn = NuiHeight(jListBtn, fBtnH);

    json jLeftItems = JsonArray();
    jLeftItems = JsonArrayInsert(jLeftItems, jList);
    jLeftItems = JsonArrayInsert(jLeftItems, jListBtn);
    json jLeft = NuiCol(jLeftItems);
    jLeft = NuiWidth(jLeft, fListW);

    // Right column: detail panel
    float fDetLblH = GetNuiScaleDimension(oPC, 24.0);
    float fDetIconH = GetNuiScaleDimension(oPC, 64.0);

    json jDetIcon = NuiImage(NuiBind(AUC_DET_ICON));
    jDetIcon = NuiWidth(jDetIcon, fDetIconH);
    jDetIcon = NuiHeight(jDetIcon, fDetIconH);

    json jDetName = NuiLabel(NuiBind(AUC_DET_NAME), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jDetName = NuiHeight(jDetName, fDetLblH);

    json jDetSeller = NuiLabel(NuiBind(AUC_DET_SELLER), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jDetSeller = NuiHeight(jDetSeller, fDetLblH);

    json jDetBid = NuiLabel(NuiBind(AUC_DET_BID), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jDetBid = NuiHeight(jDetBid, fDetLblH);
    jDetBid = NuiStyleForegroundColor(jDetBid, NuiColor(185, 150, 100, 255));

    json jDetTime = NuiLabel(NuiBind(AUC_DET_TIME), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jDetTime = NuiHeight(jDetTime, fDetLblH);

    json jBidInput = NuiTextEdit(JsonString("Kwota oferty…"), NuiBind(AUC_DET_BID_TXT), 10, FALSE);
    jBidInput = NuiHeight(jBidInput, fBtnH);

    json jBidBtn = NuiButton(JsonString("Złóż ofertę"));
    jBidBtn = NuiId(jBidBtn, AUC_BTN_PLACE_BID);
    jBidBtn = NuiEnabled(jBidBtn, NuiBind(AUC_DET_BID_ENA));
    jBidBtn = NuiHeight(jBidBtn, fBtnH);

    json jBidRow = JsonArray();
    jBidRow = JsonArrayInsert(jBidRow, jBidInput);
    jBidRow = JsonArrayInsert(jBidRow, jBidBtn);

    json jBuyBtn = NuiButton(NuiBind(AUC_DET_BUYOUT_LBL));
    jBuyBtn = NuiId(jBuyBtn, AUC_BTN_BUYOUT);
    jBuyBtn = NuiEnabled(jBuyBtn, NuiBind(AUC_DET_BUYOUT_ENA));
    jBuyBtn = NuiHeight(jBuyBtn, fBtnH);

    json jRightItems = JsonArray();
    jRightItems = JsonArrayInsert(jRightItems, jDetIcon);
    jRightItems = JsonArrayInsert(jRightItems, jDetName);
    jRightItems = JsonArrayInsert(jRightItems, jDetSeller);
    jRightItems = JsonArrayInsert(jRightItems, jDetBid);
    jRightItems = JsonArrayInsert(jRightItems, jDetTime);
    jRightItems = JsonArrayInsert(jRightItems, NuiSpacer());
    jRightItems = JsonArrayInsert(jRightItems, NuiRow(jBidRow));
    jRightItems = JsonArrayInsert(jRightItems, jBuyBtn);
    json jRight = NuiGroup(NuiCol(jRightItems), TRUE, NUI_SCROLLBARS_NONE);

    json jMainRow = JsonArray();
    jMainRow = JsonArrayInsert(jMainRow, jLeft);
    jMainRow = JsonArrayInsert(jMainRow, jRight);

    json jRoot = JsonArray();
    jRoot = JsonArrayInsert(jRoot, AucBuildTabRow(oPC));
    jRoot = JsonArrayInsert(jRoot, NuiRow(jMainRow));
    return NuiCol(jRoot);
}

// ----------------------------------------------------------------
// My Listings view
// ----------------------------------------------------------------

json AucBuildMyListingsView(object oPC)
{
    float fRowH  = GetNuiScaleDimension(oPC, 26.0);
    float fBtnH  = GetNuiScaleDimension(oPC, 28.0);
    float fPriceW = GetNuiScaleDimension(oPC, 80.0);
    float fBidW  = GetNuiScaleDimension(oPC, 80.0);
    float fTimeW = GetNuiScaleDimension(oPC, 50.0);

    json jName = NuiLabel(NuiBind(AUC_LST_NAMES), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));

    json jPrice = NuiLabel(NuiBind(AUC_LST_PRICES), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jPrice = NuiWidth(jPrice, fPriceW);
    jPrice = NuiStyleForegroundColor(jPrice, NuiColor(185, 150, 100, 255));

    json jBid = NuiLabel(NuiBind(AUC_LST_BIDS), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jBid = NuiWidth(jBid, fBidW);
    jBid = NuiStyleForegroundColor(jBid, NuiColor(100, 200, 100, 255));

    json jTime = NuiLabel(NuiBind(AUC_LST_TIMES), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jTime = NuiWidth(jTime, fTimeW);

    json jCellRow = JsonArray();
    jCellRow = JsonArrayInsert(jCellRow, jName);
    jCellRow = JsonArrayInsert(jCellRow, jPrice);
    jCellRow = JsonArrayInsert(jCellRow, jBid);
    jCellRow = JsonArrayInsert(jCellRow, jTime);

    json jCell = NuiGroup(NuiRow(jCellRow), FALSE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, AUC_BTN_LST_ROW);
    jCell = NuiEncouraged(jCell, NuiBind(AUC_LST_ENC));

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    float fListH = GetNuiScaleDimension(oPC, 440.0);
    json jList = NuiList(jTmpl, NuiBind(AUC_LST_COUNT), fRowH);
    jList = NuiHeight(jList, fListH);

    json jCancelBtn = NuiButton(NuiBind(AUC_LST_CANCEL_LBL));
    jCancelBtn = NuiId(jCancelBtn, AUC_BTN_CANCEL_LST);
    jCancelBtn = NuiEnabled(jCancelBtn, NuiBind(AUC_LST_CANCEL_ENA));
    jCancelBtn = NuiHeight(jCancelBtn, fBtnH);

    json jRoot = JsonArray();
    jRoot = JsonArrayInsert(jRoot, AucBuildTabRow(oPC));
    jRoot = JsonArrayInsert(jRoot, jList);
    jRoot = JsonArrayInsert(jRoot, jCancelBtn);
    return NuiCol(jRoot);
}

// ----------------------------------------------------------------
// My Bids view
// ----------------------------------------------------------------

json AucBuildMyBidsView(object oPC)
{
    float fRowH    = GetNuiScaleDimension(oPC, 26.0);
    float fSellerW = GetNuiScaleDimension(oPC, 100.0);
    float fBidW    = GetNuiScaleDimension(oPC, 80.0);
    float fTimeW   = GetNuiScaleDimension(oPC, 50.0);
    float fStatusW = GetNuiScaleDimension(oPC, 80.0);

    json jName = NuiLabel(NuiBind(AUC_BID_NAMES), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));

    json jSeller = NuiLabel(NuiBind(AUC_BID_SELLERS), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jSeller = NuiWidth(jSeller, fSellerW);

    json jBid = NuiLabel(NuiBind(AUC_BID_PRICES), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jBid = NuiWidth(jBid, fBidW);
    jBid = NuiStyleForegroundColor(jBid, NuiColor(185, 150, 100, 255));

    json jTime = NuiLabel(NuiBind(AUC_BID_TIMES), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jTime = NuiWidth(jTime, fTimeW);

    json jStatus = NuiLabel(NuiBind(AUC_BID_STATUS), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jStatus = NuiWidth(jStatus, fStatusW);
    jStatus = NuiStyleForegroundColor(jStatus, NuiColor(100, 200, 100, 255));

    json jCellRow = JsonArray();
    jCellRow = JsonArrayInsert(jCellRow, jName);
    jCellRow = JsonArrayInsert(jCellRow, jSeller);
    jCellRow = JsonArrayInsert(jCellRow, jBid);
    jCellRow = JsonArrayInsert(jCellRow, jTime);
    jCellRow = JsonArrayInsert(jCellRow, jStatus);

    json jCell = NuiGroup(NuiRow(jCellRow), FALSE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, AUC_BTN_BID_ROW);
    jCell = NuiEncouraged(jCell, NuiBind(AUC_BID_ENC));

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    float fListH = GetNuiScaleDimension(oPC, 480.0);
    json jList = NuiList(jTmpl, NuiBind(AUC_BID_COUNT), fRowH);
    jList = NuiHeight(jList, fListH);

    json jHint = NuiLabel(JsonString("Wygrywające oferty zostaną dostarczone przy następnym logowaniu."),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jHint = NuiHeight(jHint, GetNuiScaleDimension(oPC, 20.0));
    jHint = NuiStyleForegroundColor(jHint, NuiColor(160, 160, 160, 200));

    json jRoot = JsonArray();
    jRoot = JsonArrayInsert(jRoot, AucBuildTabRow(oPC));
    jRoot = JsonArrayInsert(jRoot, jList);
    jRoot = JsonArrayInsert(jRoot, jHint);
    return NuiCol(jRoot);
}

// ----------------------------------------------------------------
// Compose (list item) view
// ----------------------------------------------------------------

json AucBuildComposeView(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, 32.0);
    float fLblH  = GetNuiScaleDimension(oPC, 24.0);
    float fDurW  = GetNuiScaleDimension(oPC, 80.0);

    json jTitle = NuiLabel(JsonString("Wystaw przedmiot na aukcji"),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiHeight(jTitle, GetNuiScaleDimension(oPC, 28.0));

    json jItemLbl = NuiLabel(NuiBind(AUC_CMP_ITEM_NAME),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jItemLbl = NuiHeight(jItemLbl, fLblH);
    jItemLbl = NuiStyleForegroundColor(jItemLbl, NuiColor(220, 200, 150, 255));

    json jStartLbl = NuiLabel(JsonString("Cena wywoławcza (sz.):"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jStartLbl = NuiHeight(jStartLbl, fLblH);

    json jStartTxt = NuiTextEdit(JsonString("min. 1"), NuiBind(AUC_CMP_START_TXT), 8, FALSE);
    jStartTxt = NuiHeight(jStartTxt, fBtnH);

    json jBuyoutLbl = NuiLabel(JsonString("Natychmiastowy wykup (sz., 0 = brak):"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jBuyoutLbl = NuiHeight(jBuyoutLbl, fLblH);

    json jBuyoutTxt = NuiTextEdit(JsonString("0"), NuiBind(AUC_CMP_BUYOUT_TXT), 8, FALSE);
    jBuyoutTxt = NuiHeight(jBuyoutTxt, fBtnH);

    json jDurLbl = NuiLabel(JsonString("Czas trwania:"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jDurLbl = NuiHeight(jDurLbl, fLblH);

    json jDur1 = NuiButton(JsonString("1 dzień"));
    jDur1 = NuiId(jDur1, AUC_BTN_DUR_1);
    jDur1 = NuiWidth(jDur1, fDurW);
    jDur1 = NuiHeight(jDur1, fBtnH);

    json jDur3 = NuiButton(JsonString("3 dni"));
    jDur3 = NuiId(jDur3, AUC_BTN_DUR_3);
    jDur3 = NuiWidth(jDur3, fDurW);
    jDur3 = NuiHeight(jDur3, fBtnH);

    json jDur7 = NuiButton(JsonString("7 dni"));
    jDur7 = NuiId(jDur7, AUC_BTN_DUR_7);
    jDur7 = NuiWidth(jDur7, fDurW);
    jDur7 = NuiHeight(jDur7, fBtnH);

    json jDurRow = JsonArray();
    jDurRow = JsonArrayInsert(jDurRow, jDur1);
    jDurRow = JsonArrayInsert(jDurRow, jDur3);
    jDurRow = JsonArrayInsert(jDurRow, jDur7);
    jDurRow = JsonArrayInsert(jDurRow, NuiSpacer());
    jDurRow = JsonArrayInsert(jDurRow, NuiLabel(NuiBind(AUC_CMP_DUR_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)));

    json jFeeLbl = NuiLabel(
        JsonString("Opłata transakcyjna: " + IntToString(AUC_FEE_PERCENT) + "% od ceny sprzedaży."),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jFeeLbl = NuiHeight(jFeeLbl, fLblH);
    jFeeLbl = NuiStyleForegroundColor(jFeeLbl, NuiColor(160, 120, 80, 200));

    json jListBtn = NuiButton(JsonString("Wystaw na licytację"));
    jListBtn = NuiId(jListBtn, AUC_BTN_CMP_LIST);
    jListBtn = NuiEnabled(jListBtn, NuiBind(AUC_CMP_LIST_ENA));
    jListBtn = NuiHeight(jListBtn, fBtnH);

    json jCancelBtn = NuiButton(JsonString("Anuluj"));
    jCancelBtn = NuiId(jCancelBtn, AUC_BTN_CMP_CANCEL);
    jCancelBtn = NuiHeight(jCancelBtn, fBtnH);

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, jListBtn);
    jBtnRow = JsonArrayInsert(jBtnRow, jCancelBtn);

    json jRoot = JsonArray();
    jRoot = JsonArrayInsert(jRoot, jTitle);
    jRoot = JsonArrayInsert(jRoot, NuiSpacer());
    jRoot = JsonArrayInsert(jRoot, jItemLbl);
    jRoot = JsonArrayInsert(jRoot, NuiSpacer());
    jRoot = JsonArrayInsert(jRoot, jStartLbl);
    jRoot = JsonArrayInsert(jRoot, jStartTxt);
    jRoot = JsonArrayInsert(jRoot, jBuyoutLbl);
    jRoot = JsonArrayInsert(jRoot, jBuyoutTxt);
    jRoot = JsonArrayInsert(jRoot, jDurLbl);
    jRoot = JsonArrayInsert(jRoot, NuiRow(jDurRow));
    jRoot = JsonArrayInsert(jRoot, NuiSpacer());
    jRoot = JsonArrayInsert(jRoot, jFeeLbl);
    jRoot = JsonArrayInsert(jRoot, NuiSpacer());
    jRoot = JsonArrayInsert(jRoot, NuiRow(jBtnRow));
    return NuiCol(jRoot);
}

// ----------------------------------------------------------------
// Window creation
// ----------------------------------------------------------------

void AucOpenWindow(object oPC)
{
    if(NuiFindWindow(oPC, AUC_WINDOW) != 0)
    {
        // Already open — just bring to front by destroying and re-opening
        NuiDestroy(oPC, NuiFindWindow(oPC, AUC_WINDOW));
    }

    AucProcessExpired();

    float fW = GetNuiScaleDimension(oPC, AUC_W);
    float fH = GetNuiScaleDimension(oPC, AUC_H);

    json jGeomDefault = NuiRect(-1.0, -1.0, fW, fH);
    json jSavedGeom   = GetLocalJson(oPC, "auc_win_geom");
    json jGeom = (JsonGetType(jSavedGeom) == JSON_TYPE_NULL) ? jGeomDefault : jSavedGeom;

    // Create the outer wrapper group that will be swapped
    json jInner = NuiGroup(AucBuildBrowseView(oPC), FALSE, NUI_SCROLLBARS_NONE);
    jInner = NuiId(jInner, AUC_GRP_MAIN);

    json jWindow = NuiWindow(
        jInner,
        JsonString("Dom Aukcyjny"),
        NuiBind(AUC_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE),
        JsonBool(TRUE)
    );

    int nToken = NuiCreate(oPC, jWindow, AUC_EV_SCRIPT, AUC_WINDOW);
    NuiSetBind(oPC, nToken, AUC_WIN_GEOM, jGeom);

    SetLocalInt(oPC, AUC_LVAR_CMP_DUR, 1);

    FeedBrowseList(oPC, nToken);
    ClearDetailPanel(oPC, nToken);
}

// ----------------------------------------------------------------
// View swap helpers
// ----------------------------------------------------------------

void SwapToBrowse(object oPC, int nToken)
{
    SetLocalString(oPC, AUC_LVAR_VIEW, "browse");
    NuiSetGroupLayout(oPC, nToken, AUC_GRP_MAIN, AucBuildBrowseView(oPC));
    FeedBrowseList(oPC, nToken);
    ClearDetailPanel(oPC, nToken);
}

void SwapToMyListings(object oPC, int nToken)
{
    SetLocalString(oPC, AUC_LVAR_VIEW, "listings");
    NuiSetGroupLayout(oPC, nToken, AUC_GRP_MAIN, AucBuildMyListingsView(oPC));
    FeedMyListings(oPC, nToken);
}

void SwapToMyBids(object oPC, int nToken)
{
    SetLocalString(oPC, AUC_LVAR_VIEW, "bids");
    NuiSetGroupLayout(oPC, nToken, AUC_GRP_MAIN, AucBuildMyBidsView(oPC));
    FeedMyBids(oPC, nToken);
}

void SwapToCompose(object oPC, int nToken)
{
    SetLocalString(oPC, AUC_LVAR_VIEW, "compose");
    NuiSetGroupLayout(oPC, nToken, AUC_GRP_MAIN, AucBuildComposeView(oPC));
    // Pre-populate compose fields
    NuiSetBind(oPC, nToken, AUC_CMP_ITEM_NAME,
        JsonString(GetLocalString(oPC, AUC_LVAR_CMP_NAME)));
    NuiSetBind(oPC, nToken, AUC_CMP_START_TXT, JsonString("1"));
    NuiSetBind(oPC, nToken, AUC_CMP_BUYOUT_TXT, JsonString("0"));
    NuiSetBind(oPC, nToken, AUC_CMP_LIST_ENA, JsonBool(TRUE));
    AucUpdateDurLabel(oPC, nToken);
}

// ----------------------------------------------------------------
// Feed functions — populate NUI binds from SQL
// ----------------------------------------------------------------

void FeedBrowseList(object oPC, int nToken)
{
    json jListings = AucGetListings();
    int nCount = JsonGetLength(jListings);

    json jNames   = JsonArray();
    json jSellers = JsonArray();
    json jPrices  = JsonArray();
    json jTimes   = JsonArray();
    json jIcons   = JsonArray();
    json jEncs    = JsonArray();

    int i;
    for(i = 0; i < nCount; i++)
    {
        json jRow      = JsonArrayGet(jListings, i);
        string sName   = JsonGetString(JsonObjectGet(jRow, "item_name"));
        string sSeller = JsonGetString(JsonObjectGet(jRow, "seller_name"));
        int nBid       = JsonGetInt   (JsonObjectGet(jRow, "current_bid"));
        int nStart     = JsonGetInt   (JsonObjectGet(jRow, "start_price"));
        int nExpiry    = JsonGetInt   (JsonObjectGet(jRow, "expires_at"));
        string sIcon   = JsonGetString(JsonObjectGet(jRow, "item_icon"));

        int nDisplayPrice = (nBid > 0) ? nBid : nStart;

        jNames   = JsonArrayInsert(jNames,   JsonString(sName));
        jSellers = JsonArrayInsert(jSellers, JsonString(sSeller));
        jPrices  = JsonArrayInsert(jPrices,  JsonString(AucFormatPrice(nDisplayPrice)));
        jTimes   = JsonArrayInsert(jTimes,   JsonString(AucFormatTimeLeft(nExpiry)));
        jIcons   = JsonArrayInsert(jIcons,   JsonString(sIcon));
        jEncs    = JsonArrayInsert(jEncs,    JsonBool(FALSE));
    }

    NuiSetBind(oPC, nToken, AUC_BRW_NAMES,   jNames);
    NuiSetBind(oPC, nToken, AUC_BRW_SELLERS, jSellers);
    NuiSetBind(oPC, nToken, AUC_BRW_PRICES,  jPrices);
    NuiSetBind(oPC, nToken, AUC_BRW_TIMES,   jTimes);
    NuiSetBind(oPC, nToken, AUC_BRW_ICONS,   jIcons);
    NuiSetBind(oPC, nToken, AUC_BRW_ENC,     jEncs);
    NuiSetBind(oPC, nToken, AUC_BRW_COUNT,   JsonInt(nCount));
}

void ClearDetailPanel(object oPC, int nToken)
{
    SetLocalInt(oPC, AUC_LVAR_SEL_ID, 0);
    NuiSetBind(oPC, nToken, AUC_DET_ICON,       JsonString(""));
    NuiSetBind(oPC, nToken, AUC_DET_NAME,       JsonString("Wybierz przedmiot z listy"));
    NuiSetBind(oPC, nToken, AUC_DET_SELLER,     JsonString(""));
    NuiSetBind(oPC, nToken, AUC_DET_BID,        JsonString(""));
    NuiSetBind(oPC, nToken, AUC_DET_TIME,       JsonString(""));
    NuiSetBind(oPC, nToken, AUC_DET_BUYOUT_LBL, JsonString("Kup teraz"));
    NuiSetBind(oPC, nToken, AUC_DET_BUYOUT_ENA, JsonBool(FALSE));
    NuiSetBind(oPC, nToken, AUC_DET_BID_ENA,    JsonBool(FALSE));
    NuiSetBind(oPC, nToken, AUC_DET_BID_TXT,    JsonString(""));
}

void FeedDetail(object oPC, int nToken, int nListingId)
{
    json jRow = AucGetListingById(nListingId);
    if(JsonGetType(jRow) == JSON_TYPE_NULL)
    {
        ClearDetailPanel(oPC, nToken);
        return;
    }

    string sSelfUuid = GetObjectUUID(oPC);
    string sSellerUuid = JsonGetString(JsonObjectGet(jRow, "seller_uuid"));
    string sItemName   = JsonGetString(JsonObjectGet(jRow, "item_name"));
    string sItemIcon   = JsonGetString(JsonObjectGet(jRow, "item_icon"));
    string sSellerName = JsonGetString(JsonObjectGet(jRow, "seller_name"));
    int nStart         = JsonGetInt   (JsonObjectGet(jRow, "start_price"));
    int nBid           = JsonGetInt   (JsonObjectGet(jRow, "current_bid"));
    int nBuyout        = JsonGetInt   (JsonObjectGet(jRow, "buyout_price"));
    string sBidderUuid = JsonGetString(JsonObjectGet(jRow, "bidder_uuid"));
    int nExpiry        = JsonGetInt   (JsonObjectGet(jRow, "expires_at"));
    int bIsMine        = (sSellerUuid == sSelfUuid);

    SetLocalInt(oPC, AUC_LVAR_SEL_ID,     nListingId);
    SetLocalInt(oPC, AUC_LVAR_SEL_NOBIDS, (nBid <= 0 && sBidderUuid == "") ? 1 : 0);
    SetLocalInt(oPC, AUC_LVAR_SEL_MINE,   bIsMine ? 1 : 0);

    string sBidStr;
    if(nBid > 0)
        sBidStr = "Aktualna oferta: " + IntToString(nBid) + " sz. (" + JsonGetString(JsonObjectGet(jRow, "bidder_name")) + ")";
    else
        sBidStr = "Wywoławcza: " + IntToString(nStart) + " sz. — brak ofert";

    string sBuyoutLbl = (nBuyout > 0)
        ? "Kup teraz: " + IntToString(nBuyout) + " sz."
        : "Kup teraz (brak)";

    int bCanBid    = !bIsMine;
    int bCanBuyout = !bIsMine && nBuyout > 0;

    NuiSetBind(oPC, nToken, AUC_DET_ICON,       JsonString(sItemIcon));
    NuiSetBind(oPC, nToken, AUC_DET_NAME,       JsonString(sItemName));
    NuiSetBind(oPC, nToken, AUC_DET_SELLER,     JsonString("Wystawca: " + sSellerName));
    NuiSetBind(oPC, nToken, AUC_DET_BID,        JsonString(sBidStr));
    NuiSetBind(oPC, nToken, AUC_DET_TIME,       JsonString("Wygasa: " + AucFormatTimeLeft(nExpiry)));
    NuiSetBind(oPC, nToken, AUC_DET_BUYOUT_LBL, JsonString(sBuyoutLbl));
    NuiSetBind(oPC, nToken, AUC_DET_BUYOUT_ENA, JsonBool(bCanBuyout));
    NuiSetBind(oPC, nToken, AUC_DET_BID_ENA,    JsonBool(bCanBid));
    NuiSetBind(oPC, nToken, AUC_DET_BID_TXT,    JsonString(""));
}

void FeedMyListings(object oPC, int nToken)
{
    json jListings = AucGetMyListings(GetObjectUUID(oPC));
    int nCount = JsonGetLength(jListings);

    json jNames  = JsonArray();
    json jPrices = JsonArray();
    json jBids   = JsonArray();
    json jTimes  = JsonArray();
    json jEncs   = JsonArray();

    int i;
    for(i = 0; i < nCount; i++)
    {
        json jRow    = JsonArrayGet(jListings, i);
        string sName = JsonGetString(JsonObjectGet(jRow, "item_name"));
        int nStart   = JsonGetInt   (JsonObjectGet(jRow, "start_price"));
        int nBid     = JsonGetInt   (JsonObjectGet(jRow, "current_bid"));
        int nExpiry  = JsonGetInt   (JsonObjectGet(jRow, "expires_at"));

        jNames  = JsonArrayInsert(jNames,  JsonString(sName));
        jPrices = JsonArrayInsert(jPrices, JsonString(AucFormatPrice(nStart)));
        jBids   = JsonArrayInsert(jBids,   JsonString((nBid > 0) ? (IntToString(nBid) + " sz.") : "brak ofert"));
        jTimes  = JsonArrayInsert(jTimes,  JsonString(AucFormatTimeLeft(nExpiry)));
        jEncs   = JsonArrayInsert(jEncs,   JsonBool(FALSE));
    }

    NuiSetBind(oPC, nToken, AUC_LST_NAMES,      jNames);
    NuiSetBind(oPC, nToken, AUC_LST_PRICES,     jPrices);
    NuiSetBind(oPC, nToken, AUC_LST_BIDS,       jBids);
    NuiSetBind(oPC, nToken, AUC_LST_TIMES,      jTimes);
    NuiSetBind(oPC, nToken, AUC_LST_ENC,        jEncs);
    NuiSetBind(oPC, nToken, AUC_LST_COUNT,      JsonInt(nCount));
    NuiSetBind(oPC, nToken, AUC_LST_CANCEL_ENA, JsonBool(FALSE));
    NuiSetBind(oPC, nToken, AUC_LST_CANCEL_LBL, JsonString("Cofnij aukcję"));
    SetLocalInt(oPC, AUC_LVAR_LST_SEL_ID, 0);
}

void FeedMyBids(object oPC, int nToken)
{
    json jBids = AucGetMyBids(GetObjectUUID(oPC));
    int nCount = JsonGetLength(jBids);

    json jNames   = JsonArray();
    json jSellers = JsonArray();
    json jPrices  = JsonArray();
    json jTimes   = JsonArray();
    json jStatuses = JsonArray();
    json jEncs    = JsonArray();

    int i;
    for(i = 0; i < nCount; i++)
    {
        json jRow      = JsonArrayGet(jBids, i);
        string sName   = JsonGetString(JsonObjectGet(jRow, "item_name"));
        string sSeller = JsonGetString(JsonObjectGet(jRow, "seller_name"));
        int nBid       = JsonGetInt   (JsonObjectGet(jRow, "current_bid"));
        int nExpiry    = JsonGetInt   (JsonObjectGet(jRow, "expires_at"));

        jNames    = JsonArrayInsert(jNames,    JsonString(sName));
        jSellers  = JsonArrayInsert(jSellers,  JsonString(sSeller));
        jPrices   = JsonArrayInsert(jPrices,   JsonString(IntToString(nBid) + " sz."));
        jTimes    = JsonArrayInsert(jTimes,    JsonString(AucFormatTimeLeft(nExpiry)));
        jStatuses = JsonArrayInsert(jStatuses, JsonString("Wygrywa"));
        jEncs     = JsonArrayInsert(jEncs,     JsonBool(FALSE));
    }

    NuiSetBind(oPC, nToken, AUC_BID_NAMES,   jNames);
    NuiSetBind(oPC, nToken, AUC_BID_SELLERS, jSellers);
    NuiSetBind(oPC, nToken, AUC_BID_PRICES,  jPrices);
    NuiSetBind(oPC, nToken, AUC_BID_TIMES,   jTimes);
    NuiSetBind(oPC, nToken, AUC_BID_STATUS,  jStatuses);
    NuiSetBind(oPC, nToken, AUC_BID_ENC,     jEncs);
    NuiSetBind(oPC, nToken, AUC_BID_COUNT,   JsonInt(nCount));
}

// ----------------------------------------------------------------
// Compose helpers
// ----------------------------------------------------------------

void AucUpdateDurLabel(object oPC, int nToken)
{
    int nDur = GetLocalInt(oPC, AUC_LVAR_CMP_DUR);
    if(nDur <= 0) nDur = 1;
    string sLabel = "Wybrano: " + IntToString(nDur) + (nDur == 1 ? " dzień" : " dni");
    NuiSetBind(oPC, nToken, AUC_CMP_DUR_LBL, JsonString(sLabel));
}

// ----------------------------------------------------------------
// Outbox delivery — called on player enter
// ----------------------------------------------------------------

void AucDeliverOutbox(object oPC)
{
    AucProcessExpired();

    json jOutbox = AucConsumeOutbox(GetObjectUUID(oPC));
    int nCount = JsonGetLength(jOutbox);
    if(nCount == 0) return;

    int i;
    for(i = 0; i < nCount; i++)
    {
        json jEntry   = JsonArrayGet(jOutbox, i);
        int nGold     = JsonGetInt   (JsonObjectGet(jEntry, "gold"));
        string sItemJ = JsonGetString(JsonObjectGet(jEntry, "item_json"));
        string sMsg   = JsonGetString(JsonObjectGet(jEntry, "message"));

        if(nGold > 0)
            GiveGoldToCreature(oPC, nGold);

        if(sItemJ != "")
        {
            json jItem = JsonParse(sItemJ);
            JsonToObject(jItem, GetLocation(oPC), oPC, TRUE);
        }

        if(sMsg != "")
            SendMessageToPC(oPC, "[Aukcja] " + sMsg);
    }

    if(nCount > 0)
        FloatingTextStringOnCreature("Aukcja: otrzymano " + IntToString(nCount) + " powiadomienie(ń).", oPC, FALSE);
}

// ----------------------------------------------------------------
// Called from sys_on_target.nss — processes item selection for compose
// ----------------------------------------------------------------

void AucOnPlayerTarget(object oPC)
{
    int nToken = NuiFindWindow(oPC, AUC_WINDOW);
    if(nToken == 0) return;

    object oItem = GetTargetingModeSelectedObject();
    if(!GetIsObjectValid(oItem) || GetItemPossessor(oItem) != oPC)
    {
        SendMessageToPC(oPC, "[Aukcja] Możesz wystawić tylko przedmiot ze swojego ekwipunku.");
        return;
    }

    json jSerial = ObjectToJson(oItem, TRUE);
    string sName = GetName(oItem);
    string sIcon = Get2DAString("baseitems", "DefaultIcon", GetBaseItemType(oItem));

    SetLocalString(oPC, AUC_LVAR_CMP_ITEM, JsonDump(jSerial));
    SetLocalString(oPC, AUC_LVAR_CMP_NAME, sName);
    SetLocalString(oPC, AUC_LVAR_CMP_ICON, sIcon);

    DestroyObject(oItem);

    SwapToCompose(oPC, nToken);
}

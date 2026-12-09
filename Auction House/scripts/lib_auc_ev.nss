#include "lib_auc"

// ----------------------------------------------------------------
// Bid placement
// ----------------------------------------------------------------

void AucHandlePlaceBid(object oPC, int nToken)
{
    int nId = GetLocalInt(oPC, AUC_LVAR_SEL_ID);
    if(nId <= 0)
    {
        SendMessageToPC(oPC, "[Aukcja] Nie wybrano licytacji.");
        return;
    }

    json jRow = AucGetListingById(nId);
    if(JsonGetType(jRow) == JSON_TYPE_NULL)
    {
        SendMessageToPC(oPC, "[Aukcja] Licytacja nie istnieje lub już wygasła.");
        FeedBrowseList(oPC, nToken);
        ClearDetailPanel(oPC, nToken);
        return;
    }

    if(JsonGetInt(JsonObjectGet(jRow, "status")) != 0)
    {
        SendMessageToPC(oPC, "[Aukcja] Ta licytacja już się zakończyła.");
        FeedBrowseList(oPC, nToken);
        return;
    }

    string sSelfUuid = GetObjectUUID(oPC);
    if(JsonGetString(JsonObjectGet(jRow, "seller_uuid")) == sSelfUuid)
    {
        SendMessageToPC(oPC, "[Aukcja] Nie możesz licytować własnego przedmiotu.");
        return;
    }

    string sBidStr = JsonGetString(NuiGetBind(oPC, nToken, AUC_DET_BID_TXT));
    int nBidAmount = StringToInt(sBidStr);
    int nCurrent   = JsonGetInt(JsonObjectGet(jRow, "current_bid"));
    int nStart     = JsonGetInt(JsonObjectGet(jRow, "start_price"));
    int nMinBid    = (nCurrent > 0) ? (nCurrent + 1) : nStart;

    if(nBidAmount < nMinBid)
    {
        SendMessageToPC(oPC, "[Aukcja] Minimalna oferta wynosi " + IntToString(nMinBid) + " sz.");
        return;
    }

    if(GetGold(oPC) < nBidAmount)
    {
        SendMessageToPC(oPC, "[Aukcja] Nie masz wystarczająco złota.");
        return;
    }

    // Refund previous bidder
    string sPrevBidder = JsonGetString(JsonObjectGet(jRow, "bidder_uuid"));
    if(sPrevBidder != "" && nCurrent > 0)
    {
        // Check if they're online for immediate refund, otherwise use outbox
        int bRefunded = FALSE;
        object oOther = GetFirstPC();
        while(GetIsObjectValid(oOther))
        {
            if(GetObjectUUID(oOther) == sPrevBidder)
            {
                GiveGoldToCreature(oOther, nCurrent);
                SendMessageToPC(oOther, "[Aukcja] Zostałeś przebity w licytacji o " +
                    JsonGetString(JsonObjectGet(jRow, "item_name")) +
                    ". Zwrócono " + IntToString(nCurrent) + " sz.");
                bRefunded = TRUE;
                break;
            }
            oOther = GetNextPC();
        }
        if(!bRefunded)
        {
            AucAddOutbox(sPrevBidder, nCurrent, "", "",
                "Zostałeś przebity w licytacji o " +
                JsonGetString(JsonObjectGet(jRow, "item_name")) +
                ". Zwrócono " + IntToString(nCurrent) + " sz.");
        }
    }

    // Deduct gold from bidder and record bid
    AssignCommand(oPC, TakeGoldFromCreature(nBidAmount, oPC, TRUE));
    AucUpdateBid(nId, sSelfUuid, GetName(oPC), nBidAmount);

    SendMessageToPC(oPC, "[Aukcja] Oferta złożona: " + IntToString(nBidAmount) + " sz.");
    FeedBrowseList(oPC, nToken);
    FeedDetail(oPC, nToken, nId);
}

// ----------------------------------------------------------------
// Buyout
// ----------------------------------------------------------------

void AucHandleBuyout(object oPC, int nToken)
{
    int nId = GetLocalInt(oPC, AUC_LVAR_SEL_ID);
    if(nId <= 0)
    {
        SendMessageToPC(oPC, "[Aukcja] Nie wybrano licytacji.");
        return;
    }

    json jRow = AucGetListingById(nId);
    if(JsonGetType(jRow) == JSON_TYPE_NULL || JsonGetInt(JsonObjectGet(jRow, "status")) != 0)
    {
        SendMessageToPC(oPC, "[Aukcja] Licytacja nie istnieje lub już wygasła.");
        FeedBrowseList(oPC, nToken);
        return;
    }

    string sSelfUuid = GetObjectUUID(oPC);
    if(JsonGetString(JsonObjectGet(jRow, "seller_uuid")) == sSelfUuid)
    {
        SendMessageToPC(oPC, "[Aukcja] Nie możesz kupić własnego przedmiotu.");
        return;
    }

    int nBuyout = JsonGetInt(JsonObjectGet(jRow, "buyout_price"));
    if(nBuyout <= 0)
    {
        SendMessageToPC(oPC, "[Aukcja] Ten przedmiot nie ma ceny natychmiastowego wykupu.");
        return;
    }

    if(GetGold(oPC) < nBuyout)
    {
        SendMessageToPC(oPC, "[Aukcja] Nie masz wystarczająco złota (" + IntToString(nBuyout) + " sz.).");
        return;
    }

    // Refund any existing bidder
    string sPrevBidder = JsonGetString(JsonObjectGet(jRow, "bidder_uuid"));
    int nCurrent       = JsonGetInt   (JsonObjectGet(jRow, "current_bid"));
    if(sPrevBidder != "" && nCurrent > 0)
    {
        int bRefunded = FALSE;
        object oOther = GetFirstPC();
        while(GetIsObjectValid(oOther))
        {
            if(GetObjectUUID(oOther) == sPrevBidder)
            {
                GiveGoldToCreature(oOther, nCurrent);
                SendMessageToPC(oOther, "[Aukcja] Przedmiot " +
                    JsonGetString(JsonObjectGet(jRow, "item_name")) +
                    " został wykupiony. Zwrócono " + IntToString(nCurrent) + " sz.");
                bRefunded = TRUE;
                break;
            }
            oOther = GetNextPC();
        }
        if(!bRefunded)
        {
            AucAddOutbox(sPrevBidder, nCurrent, "", "",
                "Przedmiot " + JsonGetString(JsonObjectGet(jRow, "item_name")) +
                " został wykupiony przez innego gracza. Zwrócono " + IntToString(nCurrent) + " sz.");
        }
    }

    // Deduct gold, give item, pay seller (minus fee)
    AssignCommand(oPC, TakeGoldFromCreature(nBuyout, oPC, TRUE));

    string sItemJson  = JsonGetString(JsonObjectGet(jRow, "item_json"));
    string sItemName  = JsonGetString(JsonObjectGet(jRow, "item_name"));
    string sSellerUuid = JsonGetString(JsonObjectGet(jRow, "seller_uuid"));
    string sSellerName = JsonGetString(JsonObjectGet(jRow, "seller_name"));

    int nFee        = nBuyout * AUC_FEE_PERCENT / 100;
    int nSellerGets = nBuyout - nFee;

    // Give item to buyer immediately
    json jItem = JsonParse(sItemJson);
    JsonToObject(jItem, GetLocation(oPC), oPC, TRUE);

    // Pay seller (online = immediate, offline = outbox)
    int bPaid = FALSE;
    object oSeller = GetFirstPC();
    while(GetIsObjectValid(oSeller))
    {
        if(GetObjectUUID(oSeller) == sSellerUuid)
        {
            GiveGoldToCreature(oSeller, nSellerGets);
            SendMessageToPC(oSeller, "[Aukcja] Sprzedano: " + sItemName +
                " za " + IntToString(nSellerGets) + " sz. (wykup przez " + GetName(oPC) + ").");
            bPaid = TRUE;
            break;
        }
        oSeller = GetNextPC();
    }
    if(!bPaid)
    {
        AucAddOutbox(sSellerUuid, nSellerGets, "", "",
            "Sprzedano: " + sItemName + " za " + IntToString(nSellerGets) + " sz. (wykup przez " + GetName(oPC) + ").");
    }

    AucSetStatus(nId, 1);

    SendMessageToPC(oPC, "[Aukcja] Zakupiono: " + sItemName + " za " + IntToString(nBuyout) + " sz.");
    FeedBrowseList(oPC, nToken);
    ClearDetailPanel(oPC, nToken);
}

// ----------------------------------------------------------------
// Cancel listing
// ----------------------------------------------------------------

void AucHandleCancelListing(object oPC, int nToken)
{
    int nId = GetLocalInt(oPC, AUC_LVAR_LST_SEL_ID);
    if(nId <= 0)
    {
        SendMessageToPC(oPC, "[Aukcja] Nie wybrano licytacji.");
        return;
    }

    json jRow = AucGetListingById(nId);
    if(JsonGetType(jRow) == JSON_TYPE_NULL)
    {
        SendMessageToPC(oPC, "[Aukcja] Licytacja nie istnieje.");
        FeedMyListings(oPC, nToken);
        return;
    }

    if(JsonGetString(JsonObjectGet(jRow, "seller_uuid")) != GetObjectUUID(oPC))
    {
        SendMessageToPC(oPC, "[Aukcja] To nie twoja licytacja.");
        return;
    }

    int nBid = JsonGetInt(JsonObjectGet(jRow, "current_bid"));
    if(nBid > 0)
    {
        SendMessageToPC(oPC, "[Aukcja] Nie można cofnąć licytacji z aktywną ofertą.");
        return;
    }

    string sItemJson = JsonGetString(JsonObjectGet(jRow, "item_json"));
    string sItemName = JsonGetString(JsonObjectGet(jRow, "item_name"));

    json jItem = JsonParse(sItemJson);
    JsonToObject(jItem, GetLocation(oPC), oPC, TRUE);

    AucSetStatus(nId, 3);

    SendMessageToPC(oPC, "[Aukcja] Cofnięto licytację. Zwrócono: " + sItemName + ".");
    SetLocalInt(oPC, AUC_LVAR_LST_SEL_ID, 0);
    FeedMyListings(oPC, nToken);
}

// ----------------------------------------------------------------
// Confirm listing from compose view
// ----------------------------------------------------------------

void AucHandleConfirmListing(object oPC, int nToken)
{
    string sItemJson = GetLocalString(oPC, AUC_LVAR_CMP_ITEM);
    string sItemName = GetLocalString(oPC, AUC_LVAR_CMP_NAME);
    string sItemIcon = GetLocalString(oPC, AUC_LVAR_CMP_ICON);

    if(sItemJson == "")
    {
        SendMessageToPC(oPC, "[Aukcja] Brak wybranego przedmiotu.");
        return;
    }

    string sStartStr  = JsonGetString(NuiGetBind(oPC, nToken, AUC_CMP_START_TXT));
    string sBuyoutStr = JsonGetString(NuiGetBind(oPC, nToken, AUC_CMP_BUYOUT_TXT));

    int nStart  = StringToInt(sStartStr);
    int nBuyout = StringToInt(sBuyoutStr);

    if(nStart < 1)
    {
        SendMessageToPC(oPC, "[Aukcja] Cena wywoławcza musi wynosić co najmniej 1 sz.");
        return;
    }

    if(nBuyout > 0 && nBuyout <= nStart)
    {
        SendMessageToPC(oPC, "[Aukcja] Cena natychmiastowego wykupu musi być wyższa od ceny wywoławczej.");
        return;
    }

    if(AucGetMyActiveCount(GetObjectUUID(oPC)) >= AUC_MAX_LISTINGS)
    {
        SendMessageToPC(oPC, "[Aukcja] Możesz mieć maksymalnie " + IntToString(AUC_MAX_LISTINGS) + " aktywnych aukcji.");
        return;
    }

    int nDur = GetLocalInt(oPC, AUC_LVAR_CMP_DUR);
    if(nDur <= 0) nDur = 1;

    AucCreateListing(GetObjectUUID(oPC), GetName(oPC),
        sItemJson, sItemName, sItemIcon,
        nStart, nBuyout, nDur);

    // Clear compose state
    DeleteLocalString(oPC, AUC_LVAR_CMP_ITEM);
    DeleteLocalString(oPC, AUC_LVAR_CMP_NAME);
    DeleteLocalString(oPC, AUC_LVAR_CMP_ICON);

    SendMessageToPC(oPC, "[Aukcja] Wystawiono: " + sItemName + " za min. " + IntToString(nStart) + " sz. na " + IntToString(nDur) + (nDur == 1 ? " dzień." : " dni."));
    SwapToBrowse(oPC, nToken);
}

// ----------------------------------------------------------------
// Enter targeting mode to pick item for listing
// ----------------------------------------------------------------

void AucStartItemSelection(object oPC, int nToken)
{
    if(AucGetMyActiveCount(GetObjectUUID(oPC)) >= AUC_MAX_LISTINGS)
    {
        SendMessageToPC(oPC, "[Aukcja] Masz już maksymalną liczbę aktywnych aukcji (" + IntToString(AUC_MAX_LISTINGS) + ").");
        return;
    }

    NuiSetBind(oPC, nToken, AUC_DET_BID_ENA, JsonBool(FALSE));
    EnterTargetingMode(oPC, OBJECT_TYPE_ITEM);
    SendMessageToPC(oPC, "[Aukcja] Kliknij przedmiot w ekwipunku, który chcesz wystawić.");
}

// ----------------------------------------------------------------
// Main NUI event handler
// ----------------------------------------------------------------

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    if(nToken != NuiFindWindow(oPC, AUC_WINDOW)) return;

    // ---- Close ----
    if(sEvent == EVENT_TYPE_CLOSE)
    {
        json jGeom = NuiGetBind(oPC, nToken, AUC_WIN_GEOM);
        if(JsonGetType(jGeom) != JSON_TYPE_NULL)
            SetLocalJson(oPC, "auc_win_geom", jGeom);

        // Return unsent compose item if the window was closed mid-compose
        string sItemJson = GetLocalString(oPC, AUC_LVAR_CMP_ITEM);
        if(sItemJson != "")
        {
            json jItem = JsonParse(sItemJson);
            JsonToObject(jItem, GetLocation(oPC), oPC, TRUE);
            DeleteLocalString(oPC, AUC_LVAR_CMP_ITEM);
            DeleteLocalString(oPC, AUC_LVAR_CMP_NAME);
            DeleteLocalString(oPC, AUC_LVAR_CMP_ICON);
            SendMessageToPC(oPC, "[Aukcja] Wystawianie anulowane. Przedmiot zwrócono do ekwipunku.");
        }
        return;
    }

    // ---- Watch: bid input → enable bid button only if numeric and > 0 ----
    if(sEvent == EVENT_TYPE_WATCH && sElem == AUC_DET_BID_TXT)
    {
        string sVal = JsonGetString(NuiGetBind(oPC, nToken, AUC_DET_BID_TXT));
        int nVal    = StringToInt(sVal);
        int nSelId  = GetLocalInt(oPC, AUC_LVAR_SEL_ID);
        int bCanBid = (nSelId > 0 && nVal > 0 && !GetLocalInt(oPC, AUC_LVAR_SEL_MINE));
        NuiSetBind(oPC, nToken, AUC_DET_BID_ENA, JsonBool(bCanBid));
        return;
    }

    // ---- Watch: compose start price ----
    if(sEvent == EVENT_TYPE_WATCH && sElem == AUC_CMP_START_TXT)
    {
        string sVal = JsonGetString(NuiGetBind(oPC, nToken, AUC_CMP_START_TXT));
        int bOk = (StringToInt(sVal) >= 1);
        NuiSetBind(oPC, nToken, AUC_CMP_LIST_ENA, JsonBool(bOk));
        return;
    }

    if(sEvent == EVENT_TYPE_CLICK)
    {
        // ---- Tab navigation ----
        if(sElem == AUC_BTN_CLOSE)        { NuiDestroy(oPC, nToken); return; }
        if(sElem == AUC_BTN_BROWSE)       { SwapToBrowse(oPC, nToken); return; }
        if(sElem == AUC_BTN_MY_LISTINGS)  { SwapToMyListings(oPC, nToken); return; }
        if(sElem == AUC_BTN_MY_BIDS)      { SwapToMyBids(oPC, nToken); return; }

        // ---- Browse actions ----
        if(sElem == AUC_BTN_LIST_ITEM)    { AucStartItemSelection(oPC, nToken); return; }
        if(sElem == AUC_BTN_PLACE_BID)    { AucHandlePlaceBid(oPC, nToken); return; }
        if(sElem == AUC_BTN_BUYOUT)       { AucHandleBuyout(oPC, nToken); return; }

        // ---- My Listings actions ----
        if(sElem == AUC_BTN_CANCEL_LST)   { AucHandleCancelListing(oPC, nToken); return; }

        // ---- Compose actions ----
        if(sElem == AUC_BTN_CMP_LIST)     { AucHandleConfirmListing(oPC, nToken); return; }
        if(sElem == AUC_BTN_CMP_CANCEL)
        {
            // Return item to PC and go back to browse
            string sItemJson = GetLocalString(oPC, AUC_LVAR_CMP_ITEM);
            if(sItemJson != "")
            {
                json jItem = JsonParse(sItemJson);
                JsonToObject(jItem, GetLocation(oPC), oPC, TRUE);
                DeleteLocalString(oPC, AUC_LVAR_CMP_ITEM);
                DeleteLocalString(oPC, AUC_LVAR_CMP_NAME);
                DeleteLocalString(oPC, AUC_LVAR_CMP_ICON);
                SendMessageToPC(oPC, "[Aukcja] Anulowano. Przedmiot zwrócono do ekwipunku.");
            }
            SwapToBrowse(oPC, nToken);
            return;
        }

        // ---- Duration selection in compose ----
        if(sElem == AUC_BTN_DUR_1) { SetLocalInt(oPC, AUC_LVAR_CMP_DUR, 1); AucUpdateDurLabel(oPC, nToken); return; }
        if(sElem == AUC_BTN_DUR_3) { SetLocalInt(oPC, AUC_LVAR_CMP_DUR, 3); AucUpdateDurLabel(oPC, nToken); return; }
        if(sElem == AUC_BTN_DUR_7) { SetLocalInt(oPC, AUC_LVAR_CMP_DUR, 7); AucUpdateDurLabel(oPC, nToken); return; }
    }

    // ---- List row selection (browse) ----
    if(sEvent == EVENT_TYPE_MOUSEDOWN && sElem == AUC_BTN_BROWSE_ROW)
    {
        json jListings = AucGetListings();
        if(nIdx < 0 || nIdx >= JsonGetLength(jListings)) return;
        json jRow = JsonArrayGet(jListings, nIdx);
        int nId = JsonGetInt(JsonObjectGet(jRow, "id"));

        // Update encouraged state
        int nCount = JsonGetLength(jListings);
        json jEncs = JsonArray();
        int i;
        for(i = 0; i < nCount; i++)
            jEncs = JsonArrayInsert(jEncs, JsonBool(i == nIdx));
        NuiSetBind(oPC, nToken, AUC_BRW_ENC, jEncs);

        FeedDetail(oPC, nToken, nId);
        return;
    }

    // ---- My Listings row selection ----
    if(sEvent == EVENT_TYPE_MOUSEDOWN && sElem == AUC_BTN_LST_ROW)
    {
        json jListings = AucGetMyListings(GetObjectUUID(oPC));
        if(nIdx < 0 || nIdx >= JsonGetLength(jListings)) return;
        json jRow  = JsonArrayGet(jListings, nIdx);
        int nId    = JsonGetInt(JsonObjectGet(jRow, "id"));
        int nBid   = JsonGetInt(JsonObjectGet(jRow, "current_bid"));

        SetLocalInt(oPC, AUC_LVAR_LST_SEL_ID, nId);

        int nCount = JsonGetLength(jListings);
        json jEncs = JsonArray();
        int i;
        for(i = 0; i < nCount; i++)
            jEncs = JsonArrayInsert(jEncs, JsonBool(i == nIdx));
        NuiSetBind(oPC, nToken, AUC_LST_ENC, jEncs);

        // Can only cancel if no bids yet
        NuiSetBind(oPC, nToken, AUC_LST_CANCEL_ENA, JsonBool(nBid == 0));
        NuiSetBind(oPC, nToken, AUC_LST_CANCEL_LBL,
            JsonString(nBid > 0 ? "Cofnij (niemożliwe — jest oferta)" : "Cofnij aukcję"));
        return;
    }
}

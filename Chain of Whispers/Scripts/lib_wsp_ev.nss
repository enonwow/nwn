// ----------------------------------------------------------------
// Chain of Whispers - NUI event handler
// ----------------------------------------------------------------

#include "lib_wsp"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    // ---- Release confirmation popup ----
    if(nToken == NuiFindWindow(oPC, WSP_WIN_RELEASE))
    {
        if(sEvent == EVENT_TYPE_CLICK)
        {
            int nPendingId = GetLocalInt(oPC, "WSP_PENDING_FREE");
            if(sElem == WSP_BTN_FREE_OK && nPendingId > 0)
            {
                NuiDestroy(oPC, nToken);
                WspHandleFree(oPC, nPendingId);
                DeleteLocalInt(oPC, "WSP_PENDING_FREE");
            }
            else if(sElem == WSP_BTN_FREE_NO)
            {
                NuiDestroy(oPC, nToken);
                DeleteLocalInt(oPC, "WSP_PENDING_FREE");
            }
        }
        return;
    }

    if(nToken != NuiFindWindow(oPC, WSP_WINDOW)) return;

    if(sEvent == EVENT_TYPE_CLOSE)
    {
        DeleteLocalInt(oPC, WSP_LVAR_SEL_IDX);
        return;
    }

    if(sEvent == EVENT_TYPE_CLICK)
    {
        if(sElem == WSP_BTN_CLOSE)
        {
            NuiDestroy(oPC, nToken);
            return;
        }

        if(sElem == WSP_BTN_QUERY)
        {
            int nIdx2 = GetLocalInt(oPC, WSP_LVAR_SEL_IDX);
            WspHandleQuery(oPC, nIdx2);
            FeedWspCabinet(oPC, nToken);
            FeedWspDetail(oPC, nToken, nIdx2);
            return;
        }

        if(sElem == WSP_BTN_BIND_ITM)
        {
            int nIdx3 = GetLocalInt(oPC, WSP_LVAR_SEL_IDX);
            WspHandleBind(oPC, nIdx3);
            FeedWspCabinet(oPC, nToken);
            FeedWspDetail(oPC, nToken, nIdx3);
            return;
        }

        if(sElem == WSP_BTN_FREE)
        {
            int nIdx4  = GetLocalInt(oPC, WSP_LVAR_SEL_IDX);
            json jCab  = WspGetCabinet(oPC);
            if(nIdx4 < 0 || nIdx4 >= JsonGetLength(jCab)) return;
            json jRow  = JsonArrayGet(jCab, nIdx4);
            int  nId   = JsonGetInt(JsonObjectGet(jRow, "id"));
            CreateWspReleasePopup(oPC, nId);
            return;
        }
    }

    if(sEvent == EVENT_TYPE_MOUSEDOWN && sElem == WSP_BTN_ROW)
    {
        FeedWspDetail(oPC, nToken, nIdx);
        return;
    }
}

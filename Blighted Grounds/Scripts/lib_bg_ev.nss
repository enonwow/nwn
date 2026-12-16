#include "lib_bg"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    // ---- Ritual window ----
    if(nToken == NuiFindWindow(oPC, BG_WIN_RITUAL))
    {
        if(sEvent == EVENT_TYPE_CLICK && sElem == BG_BTN_RITUAL_STOP)
        {
            string sTag = GetLocalString(oPC, BG_LVAR_RITUAL_TAG);
            BG_EndRitual(oPC, sTag, FALSE);
        }
        // Closing the window without pressing stop also cancels
        if(sEvent == EVENT_TYPE_CLOSE)
        {
            if(GetLocalInt(oPC, BG_LVAR_IN_RITUAL))
            {
                string sTag = GetLocalString(oPC, BG_LVAR_RITUAL_TAG);
                BG_EndRitual(oPC, sTag, FALSE);
            }
        }
        return;
    }

    if(nToken != NuiFindWindow(oPC, BG_WINDOW_ATLAS)) return;

    if(sEvent == EVENT_TYPE_CLOSE)
        return;

    if(sEvent == EVENT_TYPE_CLICK)
    {
        if(sElem == BG_BTN_CLOSE)
        {
            NuiDestroy(oPC, nToken);
            return;
        }

        if(sElem == BG_BTN_PURIFY)
        {
            object oArea   = GetArea(oPC);
            string sCurTag = GetTag(oArea);
            int nCurDes    = BG_GetDesecration(sCurTag);
            if(BG_GetTier(nCurDes) <= 0)
            {
                SendMessageToPC(oPC, "[Spustoszenie] Nie ma czego oczyszczac w tym miejscu.");
                return;
            }
            NuiDestroy(oPC, nToken);
            BG_StartRitual(oPC, sCurTag);
            return;
        }
    }

    if(sEvent == EVENT_TYPE_MOUSEDOWN && sElem == BG_BTN_ROW)
    {
        json jSites = BG_GetAllSites();
        if(nIdx < 0 || nIdx >= JsonGetLength(jSites)) return;

        json jRow   = JsonArrayGet(jSites, nIdx);
        string sTag = JsonGetString(JsonObjectGet(jRow, "tag"));

        // Toggle selection
        string sCur = GetLocalString(oPC, BG_LVAR_SEL_TAG);
        if(sCur == sTag)
            DeleteLocalString(oPC, BG_LVAR_SEL_TAG);
        else
            SetLocalString(oPC, BG_LVAR_SEL_TAG, sTag);

        BG_FeedAtlas(oPC, nToken);
        return;
    }
}

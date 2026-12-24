#include "lib_cut"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();

    if(nToken != NuiFindWindow(oPC, CUT_WINDOW)) return;

    if(sEvent == EVENT_TYPE_CLOSE)
    {
        CutEndSession(oPC);
        DeleteLocalString(oPC, CUT_LVAR_LOG);
        return;
    }

    if(sEvent != EVENT_TYPE_CLICK) return;

    if(sElem == CUT_BTN_CLOSE)
    {
        NuiDestroy(oPC, nToken);
        return;
    }
    else if(sElem == CUT_BTN_PICK)
    {
        CutBeginTargeting(oPC);
        return;
    }
    else if(sElem == CUT_BTN_STRIKE)
    {
        CutStrike(oPC);
        return;
    }
    else if(sElem == CUT_BTN_WALK)
    {
        CutWalkAway(oPC);
        return;
    }
    else if(sElem == CUT_BTN_SELL)
    {
        CutSellLoot(oPC);
    }

    FeedCutWindow(oPC, nToken);
}

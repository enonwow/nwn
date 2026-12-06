// lib_abs_ev.nss — NUI event handler for the Absolution window.

#include "lib_abs"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();

    if(nToken != NuiFindWindow(oPC, ABS_WINDOW)) return;

    if(sEvent == EVENT_TYPE_CLOSE)
    {
        DeleteLocalInt(oPC, ABS_LVAR_PEN_ID);
        return;
    }

    if(sEvent != EVENT_TYPE_CLICK) return;

    if(sElem == ABS_BTN_CLOSE)
    {
        NuiDestroy(oPC, nToken);
        return;
    }

    if(sElem == ABS_BTN_CONFESS)
    {
        AbsStartConfession(oPC);
        AbsFeedMain(oPC, nToken);
        return;
    }

    if(sElem == ABS_BTN_ALMS)
    {
        AbsCompleteAlmsPenance(oPC, nToken);
        return;
    }

    if(sElem == ABS_BTN_SERVICE)
    {
        AbsCompleteServicePenance(oPC, nToken);
        return;
    }
}

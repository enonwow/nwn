// lib_wh_ev.nss — Wild Hunt: NUI event handler
#include "lib_wh"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sWin   = NuiGetWindowId(oPC, nToken);
    string sEvt   = NuiGetEventType();
    string sElem  = NuiGetEventElement();

    if(sWin != WH_WINDOW) return;

    if(sEvt == EVENT_TYPE_CLICK)
    {
        if(sElem == WH_BTN_CLOSE)
        {
            NuiDestroy(oPC, nToken);
            return;
        }
    }

    if(sEvt == EVENT_TYPE_OPEN)
    {
        WHFeedWindow(oPC, nToken);
        return;
    }

    // Reposition geometry is stored automatically via NuiBind.
}

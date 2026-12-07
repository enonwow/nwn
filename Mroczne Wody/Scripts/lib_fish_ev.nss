// lib_fish_ev.nss — NUI event handler for the Mroczne Wody module
#include "lib_fish"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();

    if(NuiFindWindow(oPC, FISH_WINDOW) != nToken) return;

    if(sEvent == EVENT_TYPE_CLOSE)
    {
        // Reset state so stale timers won't fire into a re-opened window
        SetLocalInt(oPC, FISH_LVAR_STATE, FISH_STATE_IDLE);
        SetLocalInt(oPC, FISH_LVAR_TIMER, GetLocalInt(oPC, FISH_LVAR_TIMER) + 1);
        return;
    }

    if(sEvent == EVENT_TYPE_CLICK)
    {
        if(sElem == FISH_BTN_CAST)
        {
            FishDoCast(oPC, nToken);
            return;
        }

        if(sElem == FISH_BTN_STRIKE)
        {
            FishDoStrike(oPC, nToken);
            return;
        }

        if(sElem == FISH_BTN_CLOSE)
        {
            NuiDestroy(oPC, nToken);
            return;
        }
    }
}

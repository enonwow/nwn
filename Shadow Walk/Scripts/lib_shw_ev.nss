// lib_shw_ev.nss — NUI event handler for Shadow Walk

#include "lib_shw"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();

    if (nToken != NuiFindWindow(oPC, SHW_WINDOW)) return;

    if (sEvent == EVENT_TYPE_CLOSE)
    {
        // Clean up targeting mode if window was closed while selecting
        DeleteLocalInt(oPC, SHW_LVAR_TARGETING);
        return;
    }

    if (sEvent == EVENT_TYPE_CLICK)
    {
        if (sElem == SHW_BTN_CLOSE)
        {
            NuiDestroy(oPC, nToken);
            return;
        }

        if (sElem == SHW_BTN_STEP)
        {
            ShwDoStep(oPC);
            return;
        }

        if (sElem == SHW_BTN_CLEANSE)
        {
            ShwDoCleanse(oPC);
            return;
        }
    }

    if (sEvent == EVENT_TYPE_OPEN)
    {
        ShwUpdatePanel(oPC);
        return;
    }
}

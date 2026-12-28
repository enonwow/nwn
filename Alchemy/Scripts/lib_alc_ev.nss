#include "lib_alc"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    if(nToken != NuiFindWindow(oPC, ALC_WINDOW)) return;

    if(sEvent == EVENT_TYPE_CLOSE)
    {
        AlcClearSlots(oPC);
        DeleteLocalString(oPC, ALC_LVAR_LOG);
        return;
    }

    if(sEvent != EVENT_TYPE_CLICK) return;

    if(sElem == ALC_BTN_CLOSE)
    {
        NuiDestroy(oPC, nToken);
    }
    else if(sElem == ALC_BTN_ADD)
    {
        AlcAddIngredient(oPC, nIdx);
    }
    else if(sElem == ALC_BTN_REMOVE)
    {
        AlcRemoveSlot(oPC, nIdx);
    }
    else if(sElem == ALC_BTN_CLEAR)
    {
        AlcClearSlots(oPC);
        AlcRefreshWindow(oPC);
    }
    else if(sElem == ALC_BTN_BREW)
    {
        AlcBrew(oPC);
    }
}

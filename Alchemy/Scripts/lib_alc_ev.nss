#include "lib_alc"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    if(sEvent == EVENT_TYPE_CLICK)
    {
        if(sElem == ALC_BTN_CLOSE)           NuiDestroy(oPC, nToken);
        else if(sElem == ALC_BTN_INV_ROW)    AlcAddToSlot(oPC, nToken, nIdx);
        else if(sElem == ALC_BTN_SLOT_0)     AlcRemoveFromSlot(oPC, nToken, 0);
        else if(sElem == ALC_BTN_SLOT_1)     AlcRemoveFromSlot(oPC, nToken, 1);
        else if(sElem == ALC_BTN_SLOT_2)     AlcRemoveFromSlot(oPC, nToken, 2);
        else if(sElem == ALC_BTN_SLOT_3)     AlcRemoveFromSlot(oPC, nToken, 3);
        else if(sElem == ALC_BTN_CLEAR)      AlcClearSlots(oPC, nToken);
        else if(sElem == ALC_BTN_BREW)       AlcBrew(oPC, nToken);
    }
    else if(sEvent == EVENT_TYPE_WATCH)
    {
        if(sElem == ALC_BIND_HEAT) AlcFeedState(oPC, nToken);
    }
    else if(sEvent == EVENT_TYPE_CLOSE)
    {
        DeleteLocalJson(oPC, ALC_LVAR_SLOTS);
        DeleteLocalJson(oPC, ALC_LVAR_INV_TAGS);
    }
}

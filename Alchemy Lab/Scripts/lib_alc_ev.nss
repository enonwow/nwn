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
        SetLocalInt(oPC, ALC_LVAR_RUN_ID, GetLocalInt(oPC, ALC_LVAR_RUN_ID) + 1);
        DeleteLocalInt(oPC, ALC_LVAR_BREWING);
        DeleteLocalJson(oPC, ALC_LVAR_SLOTS);
        DeleteLocalJson(oPC, ALC_LVAR_INV);
        DeleteLocalJson(oPC, "ALC_RUN");
        return;
    }

    if(sEvent == EVENT_TYPE_CLICK)
    {
        if(sElem == ALC_BTN_BREW)
            AlcStartBrew(oPC, nToken);
        else if(sElem == ALC_BTN_HEAT_UP)
            AlcAdjustHeat(oPC, nToken, ALC_HEAT_STEP);
        else if(sElem == ALC_BTN_HEAT_DOWN)
            AlcAdjustHeat(oPC, nToken, -ALC_HEAT_STEP);
        return;
    }

    if(sEvent == EVENT_TYPE_MOUSEDOWN && !GetLocalInt(oPC, ALC_LVAR_BREWING))
    {
        if(sElem == ALC_BTN_INV_ROW)
            AlcAddSlot(oPC, nToken, nIdx);
        else if(sElem == ALC_BTN_SLOT_ROW)
            AlcRemoveSlot(oPC, nToken, nIdx);
    }
}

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
        DeleteLocalJson(oPC, ALC_LVAR_SLOTS);
        DeleteLocalInt(oPC, ALC_LVAR_PICK);
        DeleteLocalInt(oPC, ALC_LVAR_BOOK_SEL);
        return;
    }

    if(sEvent == EVENT_TYPE_WATCH)
    {
        if(sElem == ALC_BIND_HEAT) AlcFeedHeat(oPC, nToken);
        return;
    }

    if(sEvent == EVENT_TYPE_CLICK)
    {
        if(sElem == ALC_BTN_CLOSE)
        {
            NuiDestroy(oPC, nToken);
            return;
        }
        if(sElem == ALC_BTN_BREW)
        {
            AlcBrew(oPC, nToken);
            return;
        }
        if(sElem == ALC_BTN_CLEAR)
        {
            DeleteLocalJson(oPC, ALC_LVAR_SLOTS);
            AlcSetLog(oPC, nToken, "Zawartosc tygla trafia z powrotem do twojej sakwy.");
            AlcFeedSlots(oPC, nToken);
            return;
        }
        if(GetStringLeft(sElem, GetStringLength(ALC_BTN_SLOT)) == ALC_BTN_SLOT)
        {
            int nSlot = StringToInt(GetStringRight(sElem, GetStringLength(sElem) - GetStringLength(ALC_BTN_SLOT)));
            if(nSlot >= 0 && nSlot < ALC_SLOT_COUNT)
                AlcOnSlotClick(oPC, nToken, nSlot);
            return;
        }
    }

    if(sEvent == EVENT_TYPE_MOUSEDOWN && sElem == ALC_BTN_ROW)
    {
        if(nIdx < 0 || nIdx >= JsonGetLength(AlcGetBook(oPC))) return;
        SetLocalInt(oPC, ALC_LVAR_BOOK_SEL, nIdx + 1);
        AlcFeedBook(oPC, nToken);
    }
}

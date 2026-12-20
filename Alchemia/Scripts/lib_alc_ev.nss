#include "lib_alc"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    if(nToken == NuiFindWindow(oPC, ALC_WINDOW))
    {
        if(sEvent == EVENT_TYPE_CLOSE)
        {
            DeleteLocalJson(oPC, ALC_LVAR_SLOTS);
            DeleteLocalJson(oPC, ALC_LVAR_ROWS);
            DeleteLocalJson(oPC, ALC_LVAR_VIALS);
            int nBook = NuiFindWindow(oPC, ALC_WIN_BOOK);
            if(nBook != 0) NuiDestroy(oPC, nBook);
            return;
        }
        if(sEvent != EVENT_TYPE_CLICK) return;

        if(sElem == ALC_BTN_BOOK)
        {
            CreateAlcBookWindow(oPC);
        }
        else if(sElem == ALC_BTN_BREW)
        {
            AlcBrew(oPC, nToken);
        }
        else if(sElem == ALC_BTN_ADD || sElem == ALC_BTN_STUDY)
        {
            json jRows = GetLocalJson(oPC, ALC_LVAR_ROWS);
            if(nIdx < 0 || nIdx >= JsonGetLength(jRows)) return;
            int nIng = JsonGetInt(JsonArrayGet(jRows, nIdx));
            if(sElem == ALC_BTN_ADD) AlcSlotAdd(oPC, nToken, nIng);
            else AlcStudy(oPC, nToken, nIng);
        }
        else if(sElem == ALC_BTN_DRINK)
        {
            json jVials = GetLocalJson(oPC, ALC_LVAR_VIALS);
            if(nIdx < 0 || nIdx >= JsonGetLength(jVials)) return;
            json jRow = JsonArrayGet(jVials, nIdx);
            AlcDrink(oPC, nToken, JsonGetInt(JsonArrayGet(jRow, 0)), JsonGetInt(JsonArrayGet(jRow, 1)));
        }
        else if(GetStringLeft(sElem, GetStringLength(ALC_BTN_SLOT)) == ALC_BTN_SLOT)
        {
            int nSlot = StringToInt(GetStringRight(sElem, 1));
            if(nSlot >= 0 && nSlot < ALC_SLOTS) AlcSlotClear(oPC, nToken, nSlot);
        }
    }
}

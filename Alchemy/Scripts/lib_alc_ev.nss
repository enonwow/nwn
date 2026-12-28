#include "lib_alc"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    if(nToken != NuiFindWindow(oPC, ALC_WINDOW)) return;

    if(sEvent == EVENT_TYPE_WATCH)
    {
        if(sElem == ALC_BIND_HEAT)
        {
            int nHeat = JsonGetInt(NuiGetBind(oPC, nToken, ALC_BIND_HEAT));
            NuiSetBind(oPC, nToken, ALC_BIND_HEAT_LBL, JsonString(AlcHeatText(nHeat)));
        }
        return;
    }

    if(sEvent != EVENT_TYPE_CLICK) return;

    if(sElem == ALC_BTN_CLOSE)
    {
        NuiDestroy(oPC, nToken);
        return;
    }

    if(sElem == ALC_BTN_ING_ROW)
    {
        AlcPutIngredient(oPC, nIdx);
    }
    else if(GetStringLeft(sElem, GetStringLength(ALC_BTN_SLOT)) == ALC_BTN_SLOT)
    {
        AlcTakeOutSlot(oPC, StringToInt(GetSubString(sElem,
            GetStringLength(ALC_BTN_SLOT), 2)));
    }
    else if(sElem == ALC_BTN_REC_ROW)
    {
        int nHeat = AlcLoadRecipe(oPC, nIdx);
        if(nHeat >= 0) NuiSetBind(oPC, nToken, ALC_BIND_HEAT, JsonInt(nHeat));
    }
    else if(sElem == ALC_BTN_BREW)
    {
        int nHeat = JsonGetInt(NuiGetBind(oPC, nToken, ALC_BIND_HEAT));
        AlcBrew(oPC, nHeat);
    }
    else
    {
        return;
    }

    FeedAlcWindow(oPC, nToken);
}

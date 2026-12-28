#include "lib_alc"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    if(sEvent == EVENT_TYPE_CLOSE)
    {
        DeleteLocalJson(oPC, ALC_LVAR_SLOTS);
        DeleteLocalInt(oPC, ALC_LVAR_TEMP);
        DeleteLocalInt(oPC, ALC_LVAR_SEL);
        DeleteLocalInt(oPC, ALC_LVAR_TARGET);
        DeleteLocalObject(oPC, ALC_LVAR_CAULDRON);
        return;
    }

    if(sEvent == EVENT_TYPE_MOUSEDOWN && sElem == ALC_BTN_ROW)
    {
        if(nIdx < 0 || nIdx >= ALC_RECIPE_COUNT) return;
        SetLocalInt(oPC, ALC_LVAR_SEL, nIdx + 1);
        FeedAlcGrimoire(oPC, nToken);
        FeedAlcDetail(oPC, nToken, nIdx + 1);
        return;
    }

    if(sEvent != EVENT_TYPE_CLICK) return;

    if(GetStringLeft(sElem, GetStringLength(ALC_BTN_SLOT)) == ALC_BTN_SLOT)
    {
        int nSlot = StringToInt(GetStringRight(sElem, GetStringLength(sElem) - GetStringLength(ALC_BTN_SLOT)));
        json jSlots = AlcGetSlots(oPC);
        if(JsonGetString(JsonArrayGet(jSlots, nSlot)) != "")
        {
            SetLocalJson(oPC, ALC_LVAR_SLOTS, JsonArraySet(jSlots, nSlot, JsonString("")));
            FeedAlcWindow(oPC, nToken);
        }
        else
        {
            SetLocalInt(oPC, ALC_LVAR_TARGET, nSlot);
            EnterTargetingMode(oPC, OBJECT_TYPE_ITEM);
            SendMessageToPC(oPC, "Wskaz skladnik w swoim ekwipunku.");
        }
        return;
    }

    if(sElem == ALC_BTN_FEED || sElem == ALC_BTN_DAMP)
    {
        int nTemp = GetLocalInt(oPC, ALC_LVAR_TEMP) + (sElem == ALC_BTN_FEED ? ALC_TEMP_STEP : -ALC_TEMP_STEP);
        nTemp = nTemp < ALC_TEMP_MIN ? ALC_TEMP_MIN : nTemp > ALC_TEMP_MAX ? ALC_TEMP_MAX : nTemp;
        SetLocalInt(oPC, ALC_LVAR_TEMP, nTemp);
        FeedAlcWindow(oPC, nToken);
        return;
    }

    if(sElem == ALC_BTN_EMPTY)
    {
        DeleteLocalJson(oPC, ALC_LVAR_SLOTS);
        FeedAlcWindow(oPC, nToken);
        return;
    }

    if(sElem == ALC_BTN_BREW)
    {
        AlcBrew(oPC);
        FeedAlcWindow(oPC, nToken);
        FeedAlcDetail(oPC, nToken, GetLocalInt(oPC, ALC_LVAR_SEL));
        return;
    }
}

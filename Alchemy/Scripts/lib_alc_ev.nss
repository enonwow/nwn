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
        AlcClearAllSlots(oPC);
        DeleteLocalInt(oPC, ALC_LVAR_SEL_RECIPE);
        return;
    }

    if(sEvent != EVENT_TYPE_CLICK) return;

    if(sElem == ALC_BTN_BREW)
    {
        AlcBrew(oPC, nToken);
        return;
    }

    if(sElem == ALC_BTN_RECIPE)
    {
        json jKnown = AlcGetKnownRecipes(oPC);
        if(nIdx < 0 || nIdx >= JsonGetLength(jKnown)) return;
        SetLocalInt(oPC, ALC_LVAR_SEL_RECIPE, JsonGetInt(JsonObjectGet(JsonArrayGet(jKnown, nIdx), "id")));
        AlcFeedRecipes(oPC, nToken);
        AlcFeedDetail(oPC, nToken);
        return;
    }

    int nSlot;
    for(nSlot = 0; nSlot < ALC_SLOTS; nSlot++)
    {
        string sIdx = IntToString(nSlot);

        if(sElem == ALC_BTN_SLOT + sIdx)
        {
            if(GetIsObjectValid(AlcGetSlot(oPC, nSlot)))
            {
                AlcSetSlot(oPC, nSlot, OBJECT_INVALID);
                AlcFeedAll(oPC, nToken);
                return;
            }
            SetLocalInt(oPC, ALC_LVAR_TARGET_SLOT, nSlot + 1);
            EnterTargetingMode(oPC, OBJECT_TYPE_ITEM);
            AlcLog(oPC, nToken, "Wskaż składnik w plecaku.");
            return;
        }

        if(sElem == ALC_BTN_ANALYZE + sIdx)
        {
            AlcAnalyze(oPC, nToken, nSlot);
            return;
        }
    }

    int nHeat;
    for(nHeat = 1; nHeat <= 3; nHeat++)
    {
        if(sElem == ALC_BTN_HEAT + IntToString(nHeat))
        {
            SetLocalInt(oPC, ALC_LVAR_HEAT, nHeat);
            AlcFeedHeat(oPC, nToken);
            return;
        }
    }
}

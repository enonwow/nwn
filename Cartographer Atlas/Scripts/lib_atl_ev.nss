#include "lib_atl"

void AtlStepArea(object oPC, int nToken, int nDelta)
{
    json jAreas = GetLocalJson(oPC, ATL_LVAR_AREAS);
    string sView = GetLocalString(oPC, ATL_LVAR_VIEW_AREA);
    int nCount = JsonGetLength(jAreas);
    int nIdx = 0;
    int i;
    for(i = 0; i < nCount; i++)
        if(JsonGetString(JsonArrayGet(jAreas, i)) == sView) nIdx = i;

    nIdx += nDelta;
    if(nIdx < 0 || nIdx >= nCount) return;

    SetLocalString(oPC, ATL_LVAR_VIEW_AREA, JsonGetString(JsonArrayGet(jAreas, nIdx)));
    AtlRefresh(oPC, nToken);
}

void AtlStartPin(object oPC, int nToken)
{
    string sNote = JsonGetString(NuiGetBind(oPC, nToken, ATL_BIND_NOTE));
    if(GetStringLength(sNote) > ATL_NOTE_MAX) sNote = GetStringLeft(sNote, ATL_NOTE_MAX);

    SetLocalInt(oPC, ATL_LVAR_PEND_KIND, JsonGetInt(NuiGetBind(oPC, nToken, ATL_BIND_KIND_SEL)));
    SetLocalString(oPC, ATL_LVAR_PEND_NOTE, sNote);
    AtlMsg(oPC, "Wskaz miejsce, ktore pioro ma uwiecznic.");
    AtlBeginTarget(oPC, ATL_MODE_PIN, OBJECT_TYPE_ALL);
}

void AtlDeletePinAt(object oPC, int nToken, int nIdx)
{
    json jPins = GetLocalJson(oPC, ATL_LVAR_PINS);
    if(nIdx < 0 || nIdx >= JsonGetLength(jPins)) return;

    AtlDeletePin(oPC, JsonGetInt(JsonObjectGet(JsonArrayGet(jPins, nIdx), "id")));
    AtlMsg(oPC, "Znak znika pod skrobaniem noza.");
    AtlRefresh(oPC, nToken);
}

void main()
{
    object oPC = NuiGetEventPlayer();
    int nToken = NuiGetEventWindow();
    string sType = NuiGetEventType();
    string sElem = NuiGetEventElement();

    if(sType == "close")
    {
        DeleteLocalString(oPC, ATL_LVAR_VIEW_AREA);
        DeleteLocalJson(oPC, ATL_LVAR_PINS);
        DeleteLocalJson(oPC, ATL_LVAR_AREAS);
        return;
    }

    if(sType != "click") return;

    if(sElem == ATL_BTN_CLOSE)
        NuiDestroy(oPC, nToken);
    else if(sElem == ATL_BTN_PREV)
        AtlStepArea(oPC, nToken, -1);
    else if(sElem == ATL_BTN_NEXT)
        AtlStepArea(oPC, nToken, 1);
    else if(sElem == ATL_BTN_PLACE)
        AtlStartPin(oPC, nToken);
    else if(sElem == ATL_BTN_SHARE)
    {
        AtlMsg(oPC, "Wskaz wedrowca, ktoremu chcesz przerysowac te karte.");
        AtlBeginTarget(oPC, ATL_MODE_SHARE, OBJECT_TYPE_CREATURE);
    }
    else if(sElem == ATL_BTN_VIAL)
    {
        AtlMsg(oPC, "Wskaz flakonik z atramentem.");
        AtlBeginTarget(oPC, ATL_MODE_VIAL, OBJECT_TYPE_ITEM);
    }
    else if(sElem == ATL_BTN_PIN_DEL)
        AtlDeletePinAt(oPC, nToken, NuiGetEventArrayIndex());
}

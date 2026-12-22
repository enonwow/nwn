#include "lib_alc"

void AlcHandleAdd(object oPC, int nToken, int nIdx)
{
    json jPouch = GetLocalJson(oPC, ALC_LVAR_POUCH);
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    if(nIdx < 0 || nIdx >= JsonGetLength(jPouch)) return;

    if(JsonGetLength(jSlots) >= ALC_MAX_SLOTS)
    {
        SendMessageToPC(oPC, "[Alchemia] Kociol jest pelny.");
        return;
    }

    json jR = JsonArrayGet(jPouch, nIdx);
    int nId = JsonGetInt(JsonObjectGet(jR, "id"));
    if(AlcCountInSlots(jSlots, nId) >= JsonGetInt(JsonObjectGet(jR, "qty")))
    {
        SendMessageToPC(oPC, "[Alchemia] Nie masz wiecej tego skladnika.");
        return;
    }

    SetLocalJson(oPC, ALC_LVAR_SLOTS, JsonArrayInsert(jSlots, JsonInt(nId)));
    AlcFeedPouch(oPC, nToken);
    AlcRefreshCauldron(oPC, nToken);
}

void AlcHandleSlot(object oPC, int nToken, int nSlot)
{
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    if(nSlot < 0 || nSlot >= JsonGetLength(jSlots)) return;

    SetLocalJson(oPC, ALC_LVAR_SLOTS, JsonArrayDel(jSlots, nSlot));
    AlcFeedPouch(oPC, nToken);
    AlcRefreshCauldron(oPC, nToken);
}

void AlcHandleDrink(object oPC, int nToken, int nIdx)
{
    json jFlasks = GetLocalJson(oPC, ALC_LVAR_FLASKS);
    if(nIdx < 0 || nIdx >= JsonGetLength(jFlasks)) return;

    json jF = JsonArrayGet(jFlasks, nIdx);
    AlcDrink(oPC, JsonGetInt(JsonObjectGet(jF, "recipe_id")), JsonGetInt(JsonObjectGet(jF, "quality")));
    AlcFeedFlasks(oPC, nToken);
    AlcRefreshCauldron(oPC, nToken);
}

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    if(sEvent == EVENT_TYPE_CLOSE)
    {
        AlcReturnSlots(oPC);
        return;
    }

    if(sEvent != EVENT_TYPE_CLICK) return;

    if(sElem == ALC_BTN_ADD)
        AlcHandleAdd(oPC, nToken, nIdx);
    else if(sElem == ALC_BTN_CLEAR)
    {
        SetLocalJson(oPC, ALC_LVAR_SLOTS, JsonArray());
        AlcFeedPouch(oPC, nToken);
        AlcRefreshCauldron(oPC, nToken);
    }
    else if(sElem == ALC_BTN_BREW)
        AlcStartBrew(oPC, nToken);
    else if(sElem == ALC_BTN_DRINK)
        AlcHandleDrink(oPC, nToken, nIdx);
    else if(GetStringLeft(sElem, GetStringLength(ALC_BTN_SLOT)) == ALC_BTN_SLOT)
        AlcHandleSlot(oPC, nToken, StringToInt(GetStringRight(sElem, 1)));
}

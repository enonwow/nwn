#include "lib_cvn"

void CvnHandleMainClick(object oPC, int nToken, string sElem, int nIdx)
{
    if(sElem == CVN_BTN_ROW)
    {
        json jIds = GetLocalJson(oPC, CVN_LVAR_IDS);
        if(nIdx < 0 || nIdx >= JsonGetLength(jIds)) return;
        SetLocalInt(oPC, CVN_LVAR_SEL, JsonGetInt(JsonArrayGet(jIds, nIdx)));
        CvnFeedMain(oPC, nToken);
    }
    else if(sElem == CVN_BTN_NEW)
    {
        if(CvnCountActive(oPC) >= CvnSlots(oPC)) return;
        CvnShowDispatch(oPC, nToken);
    }
    else if(sElem == CVN_BTN_ACTION)
    {
        int nId = GetLocalInt(oPC, CVN_LVAR_SEL);
        json jC = CvnAdvance(oPC, CvnLoadCaravan(oPC, nId));
        if(JsonGetType(jC) == JSON_TYPE_NULL) return;

        if(CvnJI(jC, "state") == CVN_STATE_ARRIVED)
        {
            CvnClaim(oPC, jC);
            SetLocalInt(oPC, CVN_LVAR_SEL, 0);
            CvnFeedMain(oPC, nToken);
        }
        else if(CvnJI(jC, "event") >= 0)
            CvnShowEvent(oPC, nToken, nId);
        else
            CvnFeedMain(oPC, nToken);
    }
}

void CvnHandleDispatchClick(object oPC, int nToken, string sElem)
{
    if(sElem == CVN_BTN_BACK)
    {
        CvnShowMain(oPC, nToken);
        return;
    }
    if(sElem == CVN_BTN_SEND)
    {
        CvnSend(oPC, nToken);
        return;
    }

    int i;
    for(i = 0; i < CVN_CARGO_TYPES; i++)
        if(sElem == CVN_BTN_CARGO + IntToString(i))
            SetLocalInt(oPC, CVN_LVAR_CARGO, i);
    for(i = 0; i < 3; i++)
        if(sElem == CVN_BTN_ROUTE + IntToString(i))
            SetLocalInt(oPC, CVN_LVAR_ROUTE, i);

    int nUnits  = GetLocalInt(oPC, CVN_LVAR_UNITS);
    int nGuards = GetLocalInt(oPC, CVN_LVAR_GUARDS);
    if(sElem == CVN_BTN_UNITS_DEC) nUnits--;
    else if(sElem == CVN_BTN_UNITS_INC) nUnits++;
    else if(sElem == CVN_BTN_GUARD_DEC) nGuards--;
    else if(sElem == CVN_BTN_GUARD_INC) nGuards++;
    SetLocalInt(oPC, CVN_LVAR_UNITS, CvnClamp(nUnits, 1, CVN_MAX_UNITS));
    SetLocalInt(oPC, CVN_LVAR_GUARDS, CvnClamp(nGuards, 0, CVN_MAX_GUARDS));

    CvnFeedDispatch(oPC, nToken);
}

void CvnHandleEventClick(object oPC, int nToken, string sElem)
{
    if(sElem == CVN_BTN_BACK)
    {
        CvnShowMain(oPC, nToken);
        return;
    }

    int nChoice;
    for(nChoice = 0; nChoice < 3; nChoice++)
        if(sElem == CVN_BTN_OPT + IntToString(nChoice)) break;
    if(nChoice >= 3) return;

    int nId = GetLocalInt(oPC, CVN_LVAR_EVENT_ID);
    json jC = CvnAdvance(oPC, CvnLoadCaravan(oPC, nId));
    if(JsonGetType(jC) == JSON_TYPE_NULL || CvnJI(jC, "event") < 0)
    {
        SendMessageToPC(oPC, "[Karawana] Za późno: karawana rozstrzygnęła sprawę bez ciebie.");
        CvnShowMain(oPC, nToken);
        return;
    }

    jC = CvnApplyChoice(oPC, jC, nChoice, FALSE);
    CvnSaveCaravan(oPC, jC);

    json jLog = JsonObjectGet(jC, "log");
    SendMessageToPC(oPC, "[Karawana] " + JsonGetString(JsonArrayGet(jLog, JsonGetLength(jLog) - 1)));
    CvnShowMain(oPC, nToken);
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
        DeleteLocalInt(oPC, CVN_LVAR_SEL);
        DeleteLocalInt(oPC, CVN_LVAR_EVENT_ID);
        DeleteLocalJson(oPC, CVN_LVAR_IDS);
        return;
    }
    if(sEvent != EVENT_TYPE_CLICK) return;

    if(sElem == CVN_BTN_ROW || sElem == CVN_BTN_NEW || sElem == CVN_BTN_ACTION)
        CvnHandleMainClick(oPC, nToken, sElem, nIdx);
    else if(GetStringLeft(sElem, GetStringLength(CVN_BTN_OPT)) == CVN_BTN_OPT)
        CvnHandleEventClick(oPC, nToken, sElem);
    else
        CvnHandleDispatchClick(oPC, nToken, sElem);
}

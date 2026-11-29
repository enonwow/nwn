#include "lib_wbf"

// ----------------------------------------------------------------
// Main NUI event handler
// ----------------------------------------------------------------

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    if(nToken != NuiFindWindow(oPC, WBF_WINDOW)) return;

    if(sEvent == EVENT_TYPE_CLOSE)
        return;

    if(sEvent != EVENT_TYPE_CLICK) return;

    if(sElem == WBF_BTN_CLOSE)
    {
        NuiDestroy(oPC, nToken);
        return;
    }

    if(sElem == WBF_BTN_BREAK)
    {
        int nFormId = GetLocalInt(oPC, WBF_LVAR_FORM_ID);
        if(nFormId == WBF_FORM_NONE)
        {
            SendMessageToPC(oPC, "[Formacja] Nie ma aktywnej formacji do zerwania.");
            return;
        }
        WbfBreakFormation(oPC, FALSE);
        SendMessageToPC(oPC, "[Formacja] Formacja rozwiazana na rozkaz dowodcy.");
        return;
    }

    // Formation activate button (array index = formation index 0..3 → formId 1..4)
    if(sElem == WBF_BTN_ROW_ACT)
    {
        if(nIdx < 0 || nIdx >= WBF_FORM_COUNT) return;

        int nFormId = nIdx + 1;  // list rows 0..3 map to WBF_FORM_IRON..WBF_FORM_HUNT

        // If already in a formation as a member (not leader), block
        string sLeaderUUID = GetLocalString(oPC, WBF_LVAR_IN_FORMATION);
        if(sLeaderUUID != "" && GetObjectUUID(oPC) != sLeaderUUID)
        {
            SendMessageToPC(oPC, "[Formacja] Jestes juz czlonkiem innej formacji.");
            return;
        }

        json jNearby = WbfScanNearby(oPC);
        int  bOk     = WbfActivate(oPC, nFormId, jNearby);

        // Refresh regardless of success (roster may have changed)
        WbfFeedWindow(oPC, nToken);
        return;
    }
}

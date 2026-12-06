// test_abs.nss — demo OnUsed script for a "Konfesjonat" (Confessor) placeable.
// Place a Placeable in your area, set ResRef "abs_confessor", and attach this
// script to its OnUsed event.
//
// The script works in two modes based on how many times the PC uses it:
//   First use  — inflicts representative sin marks and opens the confessional.
//   Second use — simulates completing service penance (5 kills) so both
//                penance paths can be tested without leaving the area.

#include "lib_abs"

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    string sUuid  = GetObjectUUID(oPC);
    int nTestPhase = GetLocalInt(oPC, "ABS_TEST_PHASE");

    if(nTestPhase == 0)
    {
        // Phase 0 — set up sin marks and open the window.
        AbsSetMarks(sUuid, ABS_SIN_BLOOD,    5);  // Tier 2 — heavy
        AbsSetMarks(sUuid, ABS_SIN_GREED,    3);  // Tier 1 — light
        AbsSetMarks(sUuid, ABS_SIN_DARKNESS, 9);  // Tier 3 — extreme

        AbsRefreshAllEffects(oPC);

        SendMessageToPC(oPC, "[Test Spowiedz] Pieczen krwi pulsuje slabo na twoich dloniach.");
        SendMessageToPC(oPC, "[Test Spowiedz] Chciwosc ciska cien na twoje slowa.");
        SendMessageToPC(oPC, "[Test Spowiedz] Ciemnosc szepcze za twoimi oczami.");
        SendMessageToPC(oPC, "[Test Spowiedz] Kliknij konfesjonat ponownie, aby przyspieszyc pokute sluzby.");

        SetLocalInt(oPC, "ABS_TEST_PHASE", 1);
        AbsCreateWindow(oPC);
        return;
    }

    if(nTestPhase == 1)
    {
        // Phase 1 — simulate 15 kills to fulfil any service penance.
        int nPenId = AbsGetActivePenanceId(sUuid);
        if(nPenId > 0)
        {
            json jPen = AbsGetPenance(nPenId);
            if(JsonGetType(jPen) != JSON_TYPE_NULL &&
               JsonGetInt(JsonObjectGet(jPen, "penance_type")) == ABS_PENANCE_SERVICE)
            {
                int nReq  = JsonGetInt(JsonObjectGet(jPen, "amount_req"));
                int nDone = JsonGetInt(JsonObjectGet(jPen, "amount_done"));
                int nAdd  = nReq - nDone;
                if(nAdd > 0)
                    AbsIncrementPenance(nPenId, nAdd);
                SendMessageToPC(oPC, "[Test Spowiedz] Zasymulowano " + IntToString(nReq) +
                                " zabic wrogow. Powroc do okna Spowiedzi i kliknij 'Zakoncz sluzbe'.");
                int nToken = NuiFindWindow(oPC, ABS_WINDOW);
                if(nToken != 0)
                    AbsFeedMain(oPC, nToken);
                SetLocalInt(oPC, "ABS_TEST_PHASE", 2);
                return;
            }
        }
        SendMessageToPC(oPC, "[Test Spowiedz] Brak aktywnej pokuty sluzby. Wpierw sie wyznaj.");
        return;
    }

    // Phase 2+ — just reopen the window.
    AbsCreateWindow(oPC);
}

// Hook: Module Properties -> Events -> OnClientEnter
#include "lib_cvn"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;

    CvnCreatePlayerTables(oPC);

    int nWaiting = 0;
    json jIds = CvnListCaravanIds(oPC);
    int i;
    for(i = 0; i < JsonGetLength(jIds); i++)
    {
        json jC = CvnAdvance(oPC, CvnLoadCaravan(oPC, JsonGetInt(JsonArrayGet(jIds, i))));
        if(CvnJI(jC, "state") == CVN_STATE_ARRIVED || CvnJI(jC, "event") >= 0)
            nWaiting++;
    }

    if(nWaiting > 0)
        SendMessageToPC(oPC, "[Karawana] W kantorze czeka na ciebie " + IntToString(nWaiting)
            + " karawan: gońcy przynieśli wieści ze szlaku.");
}

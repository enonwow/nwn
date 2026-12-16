#include "lib_bg"

void main()
{
    object oPC = GetExitingObject();
    if(!GetIsPC(oPC)) return;

    BG_StopHeartbeat(oPC);

    // Cancel active ritual if the leader leaves the area
    if(GetLocalInt(oPC, BG_LVAR_IN_RITUAL))
    {
        string sTag = GetLocalString(oPC, BG_LVAR_RITUAL_TAG);
        BG_EndRitual(oPC, sTag, FALSE);
        SendMessageToPC(oPC, "[Spustoszenie] Rytuał przerwany — opuściłeś splamione miejsce.");
    }
}

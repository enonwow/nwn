#include "lib_hunt_def"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;

    // Resume pending harvest state if PC had one when they last logged off
    int nState = GetLocalInt(oPC, HUNT_LVAR_STATE);
    if(nState == HUNT_STATE_HARVESTING)
        SendMessageToPC(oPC, "[Łowy] Masz nieukończone ćwiartowanie. Otwórz dziennik łowów.");
}

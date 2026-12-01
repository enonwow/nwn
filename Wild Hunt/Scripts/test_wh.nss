// test_wh.nss — Wild Hunt: test placeable (OnUsed)
// Place a placeable in the toolset and assign this script to its OnUsed event.
// A DM or PC using it can manually start, advance, or end the Hunt.
#include "lib_wh"

void main()
{
    object oUser = GetLastUsedBy();

    // Only DMs and PCs may interact.
    if(!GetIsPC(oUser) && !GetIsDM(oUser)) return;

    int nPhase = WHGetPhase();

    if(nPhase == WH_PHASE_DORMANT)
    {
        WHBeginHunt();
        SendMessageToPC(oUser, "[Dziki Gon Test] Gon rozpoczęty.");
    }
    else
    {
        // Open the status window for the interacting PC.
        if(GetIsPC(oUser))
            WHOpenWindow(oUser);

        SendMessageToPC(oUser,
            "[Dziki Gon Test] Gon w toku, faza: " + WHPhaseName(nPhase) +
            "  |  Pozostalo: " + WHFormatTicks(WHGetPhaseRemainingTicks()) +
            "  |  Twoj zapach: " + IntToString(WHGetScent(oUser)));

        // DM interaction forces immediate phase advance for quick testing.
        if(GetIsDM(oUser))
        {
            int nNext = nPhase + 1;
            if(nNext > WH_PHASE_WANING)
                WHEndHunt();
            else
                WHSetPhase(nNext);
            SendMessageToAllDMs("[Dziki Gon Test] DM wymusił przejście fazy.");
        }
    }
}

// sys_on_enter.nss — Wild Hunt: module OnClientEnter hook
// Wire this to your module's OnClientEnter event (or call it from your existing hook).
#include "lib_wh"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;

    // Ensure the player has a SQL row (for trophy tracking).
    WHSqlUpdateName(oPC);

    // Reset scent for newly entering player.
    WHSetScent(oPC, 0);
    DeleteLocalInt(oPC, WH_LVAR_MARKED);

    // Warm up the cached trophy count.
    SetLocalInt(oPC, WH_LVAR_TROPHY_C, WHSqlGetTrophies(oPC));

    // If a hunt is already in progress, inform the PC and open the window.
    int nPhase = WHGetPhase();
    if(nPhase != WH_PHASE_DORMANT)
    {
        SendMessageToPC(oPC,
            "[Dziki Gon] UWAGA: Dziki Gon jest w toku! "
            "Schowaj sie w swietym miejscu lub przy biezacej wodzie.");
        WHOpenWindow(oPC);
    }
}

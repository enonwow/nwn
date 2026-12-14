// sys_on_load.nss — Lunar Tides: wired to module OnModuleLoad
// Creates DB tables, initialises cycle row, starts the heartbeat timer.

#include "lib_lun"

void main()
{
    LunCreateTables();

    // Seed the campaign variable so other systems can read without DB hit
    int nDay   = LunGetMoonDay();
    int nPhase = LunDayToPhase(nDay);
    SetCampaignInt("lun", LUN_CVAR_PHASE, nPhase);

    // Run an immediate advancement check in case the server was down for days
    LunAdvanceMoon();

    // Start the recurring heartbeat (60 s poll; actual advance is time-gated)
    DelayCommand(60.0, LunHeartbeat());
}

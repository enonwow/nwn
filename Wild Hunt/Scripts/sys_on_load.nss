// sys_on_load.nss — Wild Hunt: module OnModuleLoad hook
// Wire this to your module's OnModuleLoad event (or call it from your existing hook).
#include "lib_wh_def"
#include "sql_wh"

void main()
{
    WHSqlCreateTables();

    // If the module restarted mid-hunt, force back to dormant to avoid a stuck phase.
    int nPhase = GetCampaignInt(WH_CAMPAIGN, WH_CVAR_PHASE);
    if(nPhase != WH_PHASE_DORMANT)
        SetCampaignInt(WH_CAMPAIGN, WH_CVAR_PHASE, WH_PHASE_DORMANT);

    // Schedule the first auto-trigger if no trigger is set yet.
    int nNextT = GetCampaignInt(WH_CAMPAIGN, WH_CVAR_NEXT_T);
    if(nNextT <= 0)
    {
        int nCurrent = GetCampaignInt(WH_CAMPAIGN, WH_CVAR_TICK);
        SetCampaignInt(WH_CAMPAIGN, WH_CVAR_NEXT_T, nCurrent + WH_AUTO_TICKS);
    }
}

// sys_on_hbeat.nss — module heartbeat for Shadow Walk; wire to OnModuleHeartbeat
// Module heartbeat fires every 6 s; we tick decay/recharge every 10 fires (~60 s).

#include "lib_shw"

const string SHW_HB_COUNTER = "SHW_HB_TICK";

void main()
{
    int nTick = GetLocalInt(GetModule(), SHW_HB_COUNTER) + 1;
    SetLocalInt(GetModule(), SHW_HB_COUNTER, nTick);

    if (nTick < 10) return;
    SetLocalInt(GetModule(), SHW_HB_COUNTER, 0);

    object oPC = GetFirstPC();
    while (GetIsObjectValid(oPC))
    {
        ShwTickDecay(oPC);
        oPC = GetNextPC();
    }
}

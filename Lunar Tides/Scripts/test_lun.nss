// test_lun.nss — Lunar Tides: OnUsed on a placeable ("Obserwatorium Lunarny")
// Opens the lunar almanac for the PC who activates the placeable.
// Also exposes a DM-use shortcut: a DM can click to advance the moon by one day.

#include "lib_lun"

void main()
{
    object oUser = GetLastUsedBy();

    if(GetIsDM(oUser))
    {
        // DM shortcut: manually advance moon by 1 day for testing
        int nDay    = LunGetMoonDay();
        int nNewDay = (nDay % 28) + 1;
        LunSetMoonDay(nNewDay);
        int nPhase  = LunDayToPhase(nNewDay);

        // Reset all PCs so effects refresh
        object oPC = GetFirstPC();
        while(GetIsObjectValid(oPC))
        {
            LunSetPCAppliedPhase(oPC, -1);
            LunApplyEffects(oPC);
            oPC = GetNextPC();
        }

        SendMessageToPC(oUser,
            "[Lunarny TEST] Księżyc przesunięty do dnia " + IntToString(nNewDay)
            + " — " + LunPhaseName(nPhase) + ".");
        return;
    }

    if(!GetIsPC(oUser)) return;
    LunOpenAlmanac(oUser);
}

// Marrow & Fang — test/entry-point script.
//
// Place this as OnUsed on a "Butcher's Table" placeable to open the Workshop,
// OR on a harvestable corpse placeable (set by sys_on_death) to open the Harvest window.
//
// For DM testing without sys_on_death: place a placeable, set MF_RACIAL_TYPE and MF_CR
// local integers on it manually in the toolset, then set this script as its OnUsed.

#include "lib_mf"

void main()
{
    object oUsed = OBJECT_SELF;
    object oPC   = GetLastUsedBy();

    if(!GetIsPC(oPC)) return;

    // Detect whether this is a corpse or a workshop
    int nRacialType = GetLocalInt(oUsed, MF_VAR_RACIAL_TYPE);
    int nCR         = GetLocalInt(oUsed, MF_VAR_CR);

    if(nCR > 0)
    {
        // This is a harvestable corpse
        int nPartsLeft = JsonGetLength(MfGetPartsForRace(nRacialType, nCR)) -
                         JsonGetLength(GetLocalJson(oUsed, MF_VAR_HARVESTED));

        if(nPartsLeft <= 0)
        {
            SendMessageToPC(oPC, "[Szpik i Kieł] Truchło zostało już dokładnie obrane.");
            FloatingTextStringOnCreature("Nic więcej tu nie znajdziesz.", oPC, FALSE);
            return;
        }

        MfOpenHarvestWindow(oPC, oUsed);
    }
    else
    {
        // This is a workshop / Butcher's Table
        MfOpenWorkshopWindow(oPC);
    }
}

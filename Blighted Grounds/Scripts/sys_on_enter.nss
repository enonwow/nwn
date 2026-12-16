#include "lib_bg"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;

    object oArea   = GetArea(oPC);
    string sTag    = GetTag(oArea);
    int nDesolation = BG_GetDesecration(sTag);
    int nTier       = BG_GetTier(nDesolation);

    if(nTier > 0)
    {
        string sWarn = "[Spustoszenie] Wchodzisz na " + BG_TierLabel(nTier) + ": " + GetName(oArea) + ".";
        SendMessageToPC(oPC, sWarn);
        FloatingTextStringOnCreature(BG_GetTierFlavor(nTier), oPC, FALSE);
        BG_StartHeartbeat(oPC);
    }
}

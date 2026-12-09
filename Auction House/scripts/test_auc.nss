#include "lib_auc"

// OnUsed on a placeable "Dom Aukcyjny" — opens the auction house window.
void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC) || GetIsDMPossessed(oPC)) return;

    AucOpenWindow(oPC);
}

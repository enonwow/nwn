#include "lib_ptm"

// Place this script on a placeable's OnUsed event to open the Patron Mark UI.
// Demo: a weathered stone shrine bearing seven worn inscriptions.
void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;
    PtmOpenWindow(oPC);
}

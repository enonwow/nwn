#include "lib_ptm"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC) || GetIsDMPossessed(oPC)) return;

    // Re-apply patron effects lost on server reset.
    // Using DelayCommand avoids conflicts with other on-enter effect grants.
    DelayCommand(2.0, PtmRestoreEffects(oPC));
}

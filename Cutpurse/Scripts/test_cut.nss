#include "lib_cut"

// Guild board: street view, pick a victim and run the three-stage lift.
void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    CreateCutWindow(oPC, FALSE);
}

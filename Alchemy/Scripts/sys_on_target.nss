#include "lib_alc"

void main()
{
    object oPC = GetLastPlayerToSelectTarget();
    if(!GetIsPC(oPC)) return;

    AlcOnPlayerTarget(oPC);
}

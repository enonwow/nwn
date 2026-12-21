#include "lib_atl"

void main()
{
    object oPC = GetLastPlayerToSelectTarget();
    if(!GetIsPC(oPC)) return;

    AtlOnPlayerTarget(oPC);
}

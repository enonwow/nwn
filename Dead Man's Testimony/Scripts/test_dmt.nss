// test_dmt.nss — placeable OnUsed: open the Dead Man's Testimony window

#include "lib_dmt"

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;
    CreateDmtWindow(oPC);
}

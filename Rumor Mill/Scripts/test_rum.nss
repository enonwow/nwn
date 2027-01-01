#include "lib_rum"

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    OpenRumorWindow(oPC);
}

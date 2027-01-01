#include "lib_rum"

void main()
{
    object oPC = GetLastPlayerDied();
    if(!GetIsPC(oPC)) return;

    RumRecordDeath(oPC);
}

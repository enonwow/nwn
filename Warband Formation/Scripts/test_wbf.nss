#include "lib_wbf"

// OnUsed on a Placeable — opens the Warband Formation window for the activating PC.
// Tag the placeable "test_wbf_board" and set OnUsed = "test_wbf".
void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsObjectValid(oPC) || !GetIsPC(oPC)) return;
    WbfOpenWindow(oPC);
}

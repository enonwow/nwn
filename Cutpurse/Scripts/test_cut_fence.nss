#include "lib_cut"

// Fence's counter: same window, fence view.
void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    CreateCutWindow(oPC, TRUE);
}

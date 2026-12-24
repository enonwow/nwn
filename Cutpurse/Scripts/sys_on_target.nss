#include "lib_cut"

void main()
{
    object oPC = GetLastPlayerToSelectTarget();
    if(!GetIsPC(oPC)) return;

    if(NuiFindWindow(oPC, CUT_WINDOW) != 0)
        CutOnPlayerTarget(oPC);
}

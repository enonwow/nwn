#include "lib_alc"

void main()
{
    object oPC = GetLastPlayerToSelectTarget();
    if(!GetIsPC(oPC)) return;

    if(NuiFindWindow(oPC, ALC_WINDOW) != 0)
        AlcOnPlayerTarget(oPC);
}

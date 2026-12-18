// Hook: Module Properties -> Events -> OnClientLeave

#include "lib_ldr"

void main()
{
    object oPC = GetExitingObject();
    if(!GetIsPC(oPC) || GetIsDM(oPC)) return;

    LdrOnLeave(oPC);
}

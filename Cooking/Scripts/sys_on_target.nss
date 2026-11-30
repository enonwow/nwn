#include "lib_cook"

void main()
{
    object oPC = GetLastPlayerToSelectTarget();
    if(!GetIsPC(oPC)) return;

    if(NuiFindWindow(oPC, COOK_WINDOW) == 0) return;
    if(GetLocalInt(oPC, COOK_LVAR_TARGETING) < 0) return;

    CookOnPlayerTarget(oPC);
}

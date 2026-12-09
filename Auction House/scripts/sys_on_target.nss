#include "lib_auc"

void main()
{
    object oPC = GetLastPlayerToSelectTarget();
    if(!GetIsObjectValid(oPC)) return;

    if(NuiFindWindow(oPC, AUC_WINDOW) != 0)
        AucOnPlayerTarget(oPC);
}

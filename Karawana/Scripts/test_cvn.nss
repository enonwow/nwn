// Hook: placeable OnUsed (e.g. a counting-house desk)
#include "lib_cvn"

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    CreateCvnWindow(oPC);
}

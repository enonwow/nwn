#include "lib_alc"

void main()
{
    object oPC   = GetItemActivator();
    object oItem = GetItemActivated();
    if(!GetIsPC(oPC)) return;
    AlcOnPotionActivated(oPC, oItem);
}

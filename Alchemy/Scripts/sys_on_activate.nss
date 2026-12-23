#include "lib_alc"

void main()
{
    object oPC   = GetItemActivator();
    object oItem = GetItemActivated();

    if(!GetIsPC(oPC) || GetIsDM(oPC)) return;
    if(!GetIsObjectValid(oItem))      return;

    AlcDrinkPotion(oPC, oItem);
}

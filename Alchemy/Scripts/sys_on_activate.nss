#include "lib_alc"

void main()
{
    object oPC   = GetItemActivator();
    object oItem = GetItemActivated();
    if(!GetIsPC(oPC)) return;
    if(GetTag(oItem) != "ALC_POTION") return;

    AlcDrinkPotion(oPC, oItem);

    int nStack = GetItemStackSize(oItem);
    if(nStack > 1) SetItemStackSize(oItem, nStack - 1);
    else DestroyObject(oItem);
}

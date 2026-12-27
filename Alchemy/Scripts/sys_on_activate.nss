#include "lib_alc"

void main()
{
    object oPC   = GetItemActivator();
    object oItem = GetItemActivated();

    if(GetTag(oItem) != ALC_FLASK_TAG) return;
    if(GetItemActivatedTarget() != oPC) return;

    AlcDrinkFlask(oPC, oItem);
}

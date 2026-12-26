#include "lib_alc"

void main()
{
    object oPC     = GetItemActivator();
    object oItem   = GetItemActivated();
    if(GetItemActivatedTarget() != oPC) return;

    AlcHandleActivation(oPC, oItem);
}

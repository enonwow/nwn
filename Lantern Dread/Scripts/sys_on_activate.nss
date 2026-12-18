// Hook: Module Properties -> Events -> OnActivateItem
// Items need the "Unique Power: Self Only" property to fire this event.

#include "lib_ldr"

void main()
{
    object oPC = GetItemActivator();
    object oItem = GetItemActivated();
    if(!GetIsPC(oPC)) return;

    LdrOnActivateItem(oPC, oItem);
}

#include "lib_cook"

// OnUsed script for a campfire or cooking-pot placeable.
// Assign this as the OnUsed event handler in the Toolset.
void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    CookCreateWindow(oPC);
}

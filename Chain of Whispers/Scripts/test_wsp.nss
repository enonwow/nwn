// Demo placeable: OnUsed opens the spirit cabinet for the activating PC.
// Place a placeable with tag "TEST_WSP_OPEN" in the test module,
// set OnUsed = test_wsp.
// Also set OnActivateItem = wsp_item_act for the Łańcuch Ducha item.

#include "lib_wsp"

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;
    WspOpenWindow(oPC);
}

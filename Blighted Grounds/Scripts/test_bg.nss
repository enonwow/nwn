// OnUsed placeable script. Demonstrates the Blighted Grounds system.
// Place a placeable with this script in your module for testing.
//
// Left-click (use): open Atlas UI for the PC
// Right-click > Activate: desecrate the current area by 15 (simulates a dark event)
// Right-click > Activate (with Shift held): print current desecration to chat

#include "lib_bg"

void main()
{
    object oPC   = GetLastUsedBy();
    object oArea = GetArea(oPC);

    if(!GetIsPC(oPC)) return;

    string sMode = GetLocalString(OBJECT_SELF, "BG_TEST_MODE");

    if(sMode == "DESECRATE")
    {
        BG_DesecrateSite(oArea, 15,
            "Mroczny placeable aktywowany przez " + GetName(oPC) + ".");
        SendMessageToPC(oPC,
            "[TEST] Skaza obszaru " + GetName(oArea) +
            " wzrosta. Nowy poziom: " + IntToString(BG_GetDesecration(GetTag(oArea))) + "%");
        return;
    }

    if(sMode == "PURIFY")
    {
        string sTag = GetTag(oArea);
        BG_ApplyPurification(sTag, 20);
        SendMessageToPC(oPC,
            "[TEST] Reczne oczyszczenie. Nowy poziom: " +
            IntToString(BG_GetDesecration(sTag)) + "%");
        return;
    }

    // Default: open Atlas
    BG_OpenAtlas(oPC);
}

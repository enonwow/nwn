// test_fish.nss — OnUsed script for a fishing-spot placeable (demo / integration test)
// Place a placeable in the toolset, set its OnUsed event to this script.
// Set the local integer FISH_ZONE_TYPE on the placeable to 1–4:
//   1 = FISH_ZONE_POND   (Spokojny Staw)
//   2 = FISH_ZONE_RIVER  (Nurt Rzeki)
//   3 = FISH_ZONE_CURSED (Przeklęte Jezioro)
//   4 = FISH_ZONE_SHADOW (Mroczna Sadzawka)
// Defaults to 1 if the variable is not set.
#include "lib_fish"

void main()
{
    object oPC   = GetLastUsedBy();
    object oSpot = OBJECT_SELF;

    if(!GetIsPC(oPC)) return;

    int nZone = GetLocalInt(oSpot, FISH_LVAR_ZONE_TYPE);
    if(nZone < 1 || nZone > 4)
        nZone = FISH_ZONE_POND;

    FishOpenWindow(oPC, nZone);
}

// test_grob.nss — OnUsed script for a grave placeable.
//
// Place this script on a placeable's OnUsed event in the toolset.
// Set the following local variables on the placeable:
//
//   GROB_TIER     (int 0–4): grave tier
//     0 = Nędznicki (Pauper)
//     1 = Pospólstwo (Commoner)
//     2 = Wojownik (Warrior)
//     3 = Szlachcic (Noble)
//     4 = Starożytny (Ancient)
//
//   GROB_EPITAPH  (string, optional): custom epitaph text.
//     Leave empty for a procedurally generated epitaph.
//
// The placeable tag is not significant; NWN object UUID is used as the
// unique grave identifier in the database.

#include "lib_grob"

void main()
{
    object oPC    = GetLastUsedBy();
    object oGrave = OBJECT_SELF;

    if(!GetIsObjectValid(oPC) || !GetIsPC(oPC)) return;

    GrobOpenWindow(oPC, oGrave);
}

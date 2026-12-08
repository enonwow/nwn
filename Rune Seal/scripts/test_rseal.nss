// OnUsed script for a "Sealed Chest" or "Rune-sealed Door" placeable.
// Assign this script to the placeable's OnUsed event.
// First use shows the puzzle; subsequent uses by the same PC (or if already solved
// by another PC) unlock the container normally.
#include "lib_rseal"

void main()
{
    object oPC   = GetLastUsedBy();
    object oSeal = OBJECT_SELF;

    if(!GetIsPC(oPC)) return;

    // Check persistent global record
    if(RsealIsSolved(oPC, GetObjectUUID(oSeal)))
    {
        // Seal already broken for this character — just open it
        SetLocked(oSeal, FALSE);
        SendMessageToPC(oPC,
            "[Pieczen] Ta pieczen zostala juz przez ciebie zlezana. Skrzynia jest otwarta.");
        return;
    }

    // Puzzle already solved this session (RSEAL_SOLVED on placeable means anyone solved it)
    if(GetLocalInt(oSeal, "RSEAL_SOLVED"))
    {
        RsealMarkSolved(oPC, GetObjectUUID(oSeal), RsealSelectPuzzle(oSeal));
        SetLocked(oSeal, FALSE);
        GiveXPToCreature(oPC, RSEAL_XP_REWARD / 2);
        SendMessageToPC(oPC,
            "[Pieczen] Pieczen zostala juz zlezana przez kogos innego. Otwierasz skrzynie.");
        return;
    }

    // Show the rune puzzle window
    RsealOpenWindow(oPC, oSeal);
}

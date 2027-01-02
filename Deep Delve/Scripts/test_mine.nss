#include "lib_mine"

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    if(!GetIsObjectValid(GetItemPossessedBy(oPC, MINE_TAG_PICKAXE)) && GetLocalInt(OBJECT_SELF, "MINE_GIVE_PICKAXE"))
        CreateItemOnObject(MINE_TAG_PICKAXE, oPC);

    CreateMineWindow(oPC, OBJECT_SELF);
}

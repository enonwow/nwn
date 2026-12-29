// Demo area OnEnter: rifle and cells of every kind for a player who has none.
#include "lib_tesla"
void main()
{
    object oPC = GetEnteringObject();
    TeslaPose(oPC);
    if (!GetIsPC(oPC) || GetIsObjectValid(GetItemPossessedBy(oPC, TESLA_RES_RIFLE))) return;
    object oRifle = CreateItemOnObject(TESLA_RES_RIFLE, oPC);
    CreateItemOnObject(TESLA_RES_CELL, oPC, TESLA_DEMO_CELLS);
    CreateItemOnObject(TESLA_RES_CELL_FIRE, oPC, TESLA_DEMO_CELLS);
    CreateItemOnObject(TESLA_RES_CELL_COLD, oPC, TESLA_DEMO_CELLS);
    AssignCommand(oPC, ActionEquipItem(oRifle, INVENTORY_SLOT_RIGHTHAND));
    if (!TeslaNwnx("NWNX_Damage")) SendMessageToPCByStrRef(oPC, TESLA_TXT_NWNX);
}

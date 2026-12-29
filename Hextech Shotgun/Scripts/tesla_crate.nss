// Demo crate OnUsed: more cells of every kind.
#include "cfg_tesla"
void main()
{
    object oPC = GetLastUsedBy();
    CreateItemOnObject(TESLA_RES_CELL, oPC, TESLA_DEMO_CELLS);
    CreateItemOnObject(TESLA_RES_CELL_FIRE, oPC, TESLA_DEMO_CELLS);
    CreateItemOnObject(TESLA_RES_CELL_COLD, oPC, TESLA_DEMO_CELLS);
}

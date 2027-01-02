#include "lib_mine"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;

    MineCreatePlayerTables(oPC);
    DeleteLocalJson(oPC, MINE_LVAR_STATE);
}

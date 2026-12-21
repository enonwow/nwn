#include "lib_atl"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;

    AtlCreateTables(oPC);
    DeleteLocalInt(oPC, ATL_LVAR_TICKING);
    DeleteLocalInt(oPC, ATL_LVAR_TIER);
    DeleteLocalString(oPC, ATL_LVAR_LAST_AREA);
    AtlStart(oPC);
}

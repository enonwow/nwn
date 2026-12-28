#include "lib_alc"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;
    AlcCreateObjectTables(oPC);
    DeleteLocalInt(oPC, ALC_LVAR_BREWING);
    DeleteLocalInt(oPC, ALC_LVAR_TOXICITY);
}

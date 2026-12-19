#include "sql_alc"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;

    AlcCreatePcTables(oPC);
}

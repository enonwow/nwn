#include "lib_alc"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC) || GetIsDM(oPC)) return;

    AlcCreateCharTables(oPC);
}

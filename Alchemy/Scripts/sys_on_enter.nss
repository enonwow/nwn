#include "lib_alc"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;

    AlcCreateCharTables(oPC);
}

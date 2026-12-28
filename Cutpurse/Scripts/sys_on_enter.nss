#include "lib_cut"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC) || GetIsDM(oPC)) return;

    CutCreateCharTables(oPC);
}

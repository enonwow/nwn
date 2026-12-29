#include "lib_alc"

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    CreateAlchemyWindow(oPC);
}

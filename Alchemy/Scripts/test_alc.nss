// OnUsed of a placeable cauldron (tag e.g. "alc_cauldron")
#include "lib_alc"

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    CreateAlchemyWindow(oPC);
}

#include "lib_alc"

// Optional placeable local int ALC_HERB_ID = ingredient id + 1 pins the herb; otherwise random.
void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    AlcGatherHerb(oPC, OBJECT_SELF);
}

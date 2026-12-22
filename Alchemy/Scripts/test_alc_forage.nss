// OnUsed of a herb patch / grave / ember pit. Give each placeable a unique tag and
// a local string ALC_SOURCE = herb | grave | ember.
#include "lib_alc"

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    AlcForage(oPC, OBJECT_SELF);
}

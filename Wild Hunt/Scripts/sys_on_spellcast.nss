// sys_on_spellcast.nss — Wild Hunt: module OnSpellCast hook (optional)
// Wire this to your module's OnSpellCastAt or PC's OnSpellCastAt to increase
// scent when a PC casts a spell during an active hunt.
#include "lib_wh"

void main()
{
    object oCaster = OBJECT_SELF;
    if(!GetIsPC(oCaster)) return;

    int nPhase = WHGetPhase();
    if(nPhase == WH_PHASE_DORMANT || nPhase == WH_PHASE_WANING) return;

    WHOnSpellCast(oCaster);
}

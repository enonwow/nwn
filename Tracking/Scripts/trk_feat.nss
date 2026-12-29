// trk_feat.nss - impact script of both feats. A second use of the same feat ends it.
#include "lib_track_ui"
#include "lib_track_task"
void main()
{
    object oPC = OBJECT_SELF;
    int nMode = TrackMode(oPC), nAsked = GetSpellId() == TRACK_SPELL_HUNT ? TRACK_HUNT : TRACK_SENSE;
    TrackOff(oPC, nMode == nAsked ? TXT_OFF : 0);
    if(nMode == nAsked) return;
    if(nAsked == TRACK_HUNT) TrackList(oPC);
    else TrackSense(oPC);
}

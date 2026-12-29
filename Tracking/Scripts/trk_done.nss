// trk_done.nss - a path is ready (see TrackPath); OBJECT_SELF = the player.
#include "lib_track_task"
void main()
{
    object oPC = OBJECT_SELF;
    if(GetLocalString(oPC, "TRK_PATH") == "TRKT_") { if(TrackMode(oPC) == TRACK_SENSE) TrackTaskShow(oPC); return; }
    if(TrackMode(oPC) != TRACK_HUNT) return;
    int n = GetLocalInt(oPC, "TRKH_N");
    if(!n) { TrackOff(oPC, TXT_NO_WAY); return; }
    TrackOld(oPC);
    TrackDraw(oPC, "TRKH_", 1, n, TrackAnimal(GetLocalObject(oPC, "TRK_TARGET")) ? "trk_paw" : "trk_boot");
}

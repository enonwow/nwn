// trk_a.nss - actions of the giver's conversation. Parameter: k = start / reward / reset.
#include "lib_track_task"
void main()
{
    object oPC = GetPCSpeaker();
    string k = GetScriptParam("k");
    if(k == "start") TrackTaskStart(oPC, OBJECT_SELF);
    else if(k == "reward") TrackTaskReward(oPC);
    else TrackTaskReset(oPC);
}

// trk_c.nss - conditions of the giver's conversation. Parameters: k = done / active / offer, q = task.
#include "lib_track_task"
int StartingConditional()
{
    object oPC = GetPCSpeaker();
    string k = GetScriptParam("k");
    int q = StringToInt(GetScriptParam("q")), nTask = TrackTask(oPC);
    if(k == "offer") return nTask < 0 && TrackOffer(oPC) == q;
    return nTask == q && (TrackStep(oPC) == 3) == (k == "done");
}

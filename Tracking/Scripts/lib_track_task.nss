// lib_track_task.nss - tasks whose clues only the Tracker's Sense shows.
// A task needs no map work: it takes a free waypoint TRK_PLACE_n, the path search finds the way from the giver, and three clues are
// put on that way. Only the stretch to the next clue is visible; examining a clue shows the next stretch.

#include "lib_track"

int TrackText(int nTask, int nRow) { return TXT_QUEST + 10 * nTask + nRow; }   // rows: 0 offer, 1 reminder, 2 done, 3..8 name and text of each clue, 9 end
int TrackTask(object oPC) { return GetLocalInt(oPC, "TRK_TASK") - 1; }         // -1 = none
int TrackStep(object oPC) { return GetLocalInt(oPC, "TRK_STEP"); }             // clues examined, 3 = all

// A number 0 .. nCount - 1 whose bit is not set in nMask, -1 = all set.
int TrackRandomFree(int nMask, int nCount)
{
    int i, n = Random(nCount);
    for(i = 0; i < nCount; i++) if(!(nMask & (1 << ((n + i) % nCount)))) return (n + i) % nCount;
    return -1;
}

void TrackGold(object oClue) { SetMaterialShaderUniformVec4(oClue, "trk_line", "trkColor", 1.0, 0.72, 0.18, 1.0); }

int TrackClueAt(object oPC, int nClue) { return GetLocalInt(oPC, "TRKT_N") * (nClue + 1) / 3; }

// Draws the clues found so far, the next one and the stretch that leads to it.
void TrackTaskShow(object oPC)
{
    int nTask = TrackTask(oPC), nStep = TrackStep(oPC), i;
    if(nTask < 0 || !GetLocalInt(oPC, "TRKT_N") || GetLocalObject(oPC, "TRKT_AREA") != GetArea(oPC)) { TrackSay(oPC, TXT_NOTHING); return; }
    TrackOld(oPC);
    for(i = GetLocalInt(oPC, "TRK_N_C"); i <= nStep && i < 3; i++)
    {
        object oClue = CreateObject(OBJECT_TYPE_PLACEABLE, "trk_q" + IntToString(nTask) + IntToString(i), TrackPoint(oPC, "TRKT_", TrackClueAt(oPC, i) - 1));
        SetLocalInt(oClue, "TRK_CLUE", i);
        TrackKeep(oPC, "C", oClue);
        SetObjectUiDiscoveryMask(oClue, OBJECT_UI_DISCOVERY_NONE);   // no name under the mouse or Tab: another player would find the clue he cannot see
        if(i < nStep) DelayCommand(0.1, TrackGold(oClue));
    }
    if(nStep < 3) TrackDraw(oPC, "TRKT_", nStep ? TrackClueAt(oPC, nStep - 1) : 1, TrackClueAt(oPC, nStep) - 1, TRACK_PAW_TASKS & (1 << nTask) ? "trk_paw" : "trk_boot");
}

// The second feat: shows the trail and the clues of the task.
void TrackSense(object oPC)
{
    TrackOn(oPC, TRACK_SENSE);
    TrackTaskShow(oPC);
}

void TrackExamine(object oPC, object oClue)
{
    int nTask = TrackTask(oPC), nClue = GetLocalInt(oClue, "TRK_CLUE");
    if(GetLocalObject(oClue, "TRK_OWNER") != oPC || TrackMode(oPC) != TRACK_SENSE || nTask < 0) return;
    AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0, 1.5));
    TrackSay(oPC, TrackText(nTask, 4 + 2 * nClue));   // not spoken by the clue: others would hear a thing they cannot see
    if(nClue != TrackStep(oPC)) return;   // looked at before
    TrackGold(oClue);
    SetLocalInt(oPC, "TRK_STEP", nClue + 1);
    TrackTaskShow(oPC);
    if(nClue == 2) ExecuteScript(TRACK_END, oPC);
}

// ===== The giver =====
// The task on offer, picked at random among those not done yet; -1 = all done.
int TrackOffer(object oPC)
{
    int n = GetLocalInt(oPC, "TRK_OFFER") - 1;
    if(n < 0)
    {
        n = TrackRandomFree(GetLocalInt(oPC, "TRK_DONE"), TRACK_QUESTS);
        SetLocalInt(oPC, "TRK_OFFER", n + 1);
    }
    return n;
}

void TrackTaskPath(object oPC, location lFrom, location lTo)
{
    if(GetLocalInt(oPC, "TRK_BUSY")) DelayCommand(0.5, TrackTaskPath(oPC, lFrom, lTo));   // the last search has not ended yet
    else TrackPath(oPC, lFrom, lTo, "TRKT_");
}

void TrackTaskStart(object oPC, object oGiver)
{
    int nTask = TrackOffer(oPC), nUsed = GetLocalInt(oPC, "TRK_USED"), nPlace = TrackRandomFree(nUsed, TRACK_PLACES);
    if(nTask < 0 || nPlace < 0) return;
    TrackOff(oPC);
    DeleteLocalInt(oPC, "TRK_OFFER");
    SetLocalInt(oPC, "TRK_USED", nUsed | (1 << nPlace));   // three tasks, three different places
    SetLocalInt(oPC, "TRK_TASK", nTask + 1);
    SetLocalInt(oPC, "TRK_STEP", 0);
    SetLocalInt(oPC, "TRKT_N", 0);
    TrackTaskPath(oPC, GetLocation(oGiver), GetLocation(GetWaypointByTag("TRK_PLACE_" + IntToString(nPlace + 1))));
}

void TrackTaskReward(object oPC)
{
    int nTask = TrackTask(oPC);
    if(nTask < 0 || TrackStep(oPC) < 3) return;
    TrackOff(oPC);
    SetLocalInt(oPC, "TRK_DONE", GetLocalInt(oPC, "TRK_DONE") | (1 << nTask));
    DeleteLocalInt(oPC, "TRK_TASK");
    GiveGoldToCreature(oPC, TRACK_REWARD);
}

void TrackTaskReset(object oPC)
{
    DeleteLocalInt(oPC, "TRK_DONE");
    DeleteLocalInt(oPC, "TRK_USED");
    DeleteLocalInt(oPC, "TRK_OFFER");
}

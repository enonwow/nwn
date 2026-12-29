// trk_end.nss - DEMO ONLY. What waits at the end of each demo task (TRACK_END); OBJECT_SELF = the player, who has just examined the last clue.
#include "lib_track_task"
void main()
{
    object oPC = OBJECT_SELF, oClue = GetLocalObject(oPC, "TRK_C2");
    int nTask = TrackTask(oPC), nEnd = TrackText(nTask, 9);   // texts go out as numbers: each player reads them from his own talk table
    if(nTask == 1) { DelayCommand(3.0, FloatingTextStrRefOnCreature(nEnd, oPC, FALSE)); return; }
    location lNear = Location(GetArea(oClue), GetPosition(oClue) + AngleToVector(GetFacing(oClue) + 90.0) * (nTask == 0 ? 2.0 : 6.0), GetFacing(oPC) + 180.0);
    object oEnd = CreateObject(OBJECT_TYPE_CREATURE, nTask == 0 ? "nw_beggmale" : "nw_wolf", lNear, TRUE);
    if(nTask == 0)
    {
        ChangeToStandardFaction(oEnd, STANDARD_FACTION_COMMONER);
        DelayCommand(3.0, AssignCommand(oEnd, SpeakStringByStrRef(nEnd)));
        DestroyObject(oEnd, 60.0);
        return;
    }
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(GetMaxHitPoints(oEnd) / 2), oEnd);   // the wounded beast
    FloatingTextStrRefOnCreature(nEnd, oPC, FALSE);
    AssignCommand(oEnd, ActionAttack(oPC));
}

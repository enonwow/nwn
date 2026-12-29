// lib_track.nss - the sense itself: the grey screen, the path search and the trail on the ground.
//
// What a tracker sees is drawn by our materials (vs_trk, fs_trk) only while SHADER_UNIFORM_1 of that player is above 0, so
// other players do not see the trail. SHADER_UNIFORM_2 = the range in metres. SHADER_UNIFORM_3 = the number of the player: our
// materials are drawn only when their trkOwner is the same, so two trackers do not see each other's trail.
// A path is asked for with TrackPath and comes back in small pieces of work (trk_path); then trk_done draws it.

#include "cfg_tracking"

int TrackMode(object oPC) { return GetLocalInt(oPC, "TRK_MODE"); }

// The number of a player for the shaders: the end of the object id, small enough for a float.
float TrackNumber(object oPC)
{
    string s = GetStringLowerCase(GetStringRight("000" + ObjectToString(oPC), 4));
    int i, n;
    for(i = 0; i < 4; i++) n = n * 16 + FindSubString("0123456789abcdef", GetSubString(s, i, 1));
    return IntToFloat(n);
}

// ===== Screen =====
void TrackFade(object oPC, int nGen, int nStep)
{
    if(!GetIsObjectValid(oPC) || GetLocalInt(oPC, "TRK_FADE") != nGen) return;
    float f = IntToFloat(TrackMode(oPC) ? nStep : 10 - nStep) / 10.0;
    SetShaderUniformFloat(oPC, SHADER_UNIFORM_1, f);
    if(nStep < 10) DelayCommand(TRACK_FADE / 10.0, TrackFade(oPC, nGen, nStep + 1));
}

void TrackFadeStart(object oPC)
{
    int nGen = GetLocalInt(oPC, "TRK_FADE") + 1;
    SetLocalInt(oPC, "TRK_FADE", nGen);
    SetShaderUniformFloat(oPC, SHADER_UNIFORM_2, TRACK_RANGE);
    SetShaderUniformFloat(oPC, SHADER_UNIFORM_3, TrackNumber(oPC));
    TrackFade(oPC, nGen, 1);
}

// ===== Things made for one tracker: "S" = strides, "C" = clues =====
// Our materials on a model (= the tag of the thing), each followed by a space. tools/build.py checks them against the models.
string TrackMaterials(string sModel)
{
    if(sModel == "trk_boot") return "trk_pboot trk_scent ";
    if(sModel == "trk_paw") return "trk_ppaw trk_scent ";
    if(sModel == "trk_clue0") return "trk_creats trk_rck trk_woodb256 trk_line ";
    if(sModel == "trk_clue1") return "trk_rugdmtlbrk trk_line ";
    if(sModel == "trk_clue2") return "trk_creats trk_woodb256 trk_line ";
    if(sModel == "trk_clue3") return "trk_rck trk_rugdmtlbrk trk_wood256 trk_woodb256 trk_line ";
    if(sModel == "trk_clue4") return "trk_rugdmtlbrk trk_line ";
    if(sModel == "trk_clue5") return "trk_trans trk_line ";
    return "trk_crpsbksrp trk_line ";
}

void TrackKeep(object oPC, string sList, object oThing)
{
    string sLeft = TrackMaterials(GetTag(oThing));
    int nEnd = FindSubString(sLeft, " "), n = GetLocalInt(oPC, "TRK_N_" + sList);
    while(nEnd > 0)
    {
        SetMaterialShaderUniformVec4(oThing, GetStringLeft(sLeft, nEnd), "trkOwner", TrackNumber(oPC), IntToFloat(GetLocalInt(oPC, "TRK_TRAIL")), IntToFloat(n));
        sLeft = GetSubString(sLeft, nEnd + 1, 200);
        nEnd = FindSubString(sLeft, " ");
    }
    SetLocalObject(oPC, "TRK_" + sList + IntToString(n), oThing);
    SetLocalInt(oPC, "TRK_N_" + sList, n + 1);
    SetLocalObject(oThing, "TRK_OWNER", oPC);
}

void TrackClear(object oPC, string sList, float fDelay = 0.0)
{
    int i, n = GetLocalInt(oPC, "TRK_N_" + sList);
    for(i = 0; i < n; i++)
    {
        DestroyObject(GetLocalObject(oPC, "TRK_" + sList + IntToString(i)), fDelay);
        DeleteLocalObject(oPC, "TRK_" + sList + IntToString(i));
    }
    DeleteLocalInt(oPC, "TRK_N_" + sList);
}

// One old stride under the newer trail goes at once, or the prints would stand double.
void TrackUnder(object oOld)
{
    object oNew = GetNearestObjectByTag(GetTag(oOld), oOld);
    if(GetIsObjectValid(oNew) && GetDistanceBetween(oOld, oNew) < 0.8) DestroyObject(oOld);
}

// The paling is done by fs_trk from three values of the player (see there), not stride by stride.
void TrackPale(object oPC, int nTrail, int nStep)
{
    if(!GetIsObjectValid(oPC) || GetLocalInt(oPC, "TRK_TRAIL") != nTrail) return;
    SetShaderUniformFloat(oPC, SHADER_UNIFORM_5, 1.0 - IntToFloat(nStep) / 15.0);
    if(nStep < 15) DelayCommand(TRACK_OLD / 15.0, TrackPale(oPC, nTrail, nStep + 1));
}

// Begins a new trail: the one before it, if any, grows pale and is taken away.
void TrackOld(object oPC)
{
    int i, n = GetLocalInt(oPC, "TRK_N_S"), nPassed = GetLocalInt(oPC, "TRK_PASSED"), nTrail = GetLocalInt(oPC, "TRK_TRAIL") + 1;
    for(i = 0; i < n; i++)
    {
        object oOld = GetLocalObject(oPC, "TRK_S" + IntToString(i));   // read now: a delayed command would read the new trail
        DestroyObject(oOld, i < nPassed ? 0.0 : TRACK_OLD + 0.3);
        if(i >= nPassed) DelayCommand(0.3, TrackUnder(oOld));
    }
    DeleteLocalInt(oPC, "TRK_N_S");
    DeleteLocalInt(oPC, "TRK_PASSED");
    SetLocalInt(oPC, "TRK_TRAIL", nTrail);
    SetShaderUniformFloat(oPC, SHADER_UNIFORM_4, IntToFloat(nTrail));
    SetShaderUniformFloat(oPC, SHADER_UNIFORM_6, 0.0);
    TrackPale(oPC, nTrail, 0);
}

// Moves the beginning of the trail on to a stride, smoothly until the next check.
void TrackGlide(object oPC, int nTrail, float fFrom, float fTo, int nStep)
{
    if(!GetIsObjectValid(oPC) || GetLocalInt(oPC, "TRK_TRAIL") != nTrail) return;
    SetShaderUniformFloat(oPC, SHADER_UNIFORM_6, fFrom + (fTo - fFrom) * IntToFloat(nStep) / 10.0);
    if(nStep < 10) DelayCommand(TRACK_TICK / 11.0, TrackGlide(oPC, nTrail, fFrom, fTo, nStep + 1));
}

// Lets the strides behind the player grow pale, one after another.
void TrackPassed(object oPC)
{
    int i, nFirst = GetLocalInt(oPC, "TRK_PASSED"), n = GetLocalInt(oPC, "TRK_N_S"), nNear = -1;
    float fNear = 4.0;   // farther from the trail than this = strayed from it, nothing is passed
    for(i = nFirst; i < n && i < nFirst + 14; i++)   // 14 strides = more than a run between two checks; not all, the trail may come back here
    {
        float f = GetDistanceBetween(oPC, GetLocalObject(oPC, "TRK_S" + IntToString(i)));
        if(f < fNear) { fNear = f; nNear = i; }
    }
    if(nNear - 1 <= nFirst) return;
    for(i = nFirst; i < nNear - 1; i++) DestroyObject(GetLocalObject(oPC, "TRK_S" + IntToString(i)), TRACK_TICK + 0.5);
    SetLocalInt(oPC, "TRK_PASSED", nNear - 1);
    TrackGlide(oPC, GetLocalInt(oPC, "TRK_TRAIL"), IntToFloat(nFirst), IntToFloat(nNear - 1), 1);
}

location TrackPoint(object oPC, string sPath, int i)
{
    string s = sPath + IntToString(i);
    object oArea = GetLocalObject(oPC, sPath + "AREA");
    vector v = Vector(GetLocalFloat(oPC, s + "X"), GetLocalFloat(oPC, s + "Y"), GetLocalFloat(oPC, s + "Z"));
    return Location(oArea, v, GetLocalFloat(oPC, s + "F"));
}

// Half the turn between stride i and the next one, radians.
float TrackBend(object oPC, string sPath, int i)
{
    float f = GetLocalFloat(oPC, sPath + IntToString(i + 1) + "F") - GetLocalFloat(oPC, sPath + IntToString(i) + "F");
    while(f > 180.0) f -= 360.0;
    while(f < -180.0) f += 360.0;
    return f * PI / 360.0;
}

// Puts strides nFrom .. nTo - 1 of a path on the ground.
void TrackDraw(object oPC, string sPath, int nFrom, int nTo, string sModel)
{
    int i;
    for(i = nFrom; i < nTo; i++)
    {
        object o = CreateObject(OBJECT_TYPE_PLACEABLE, sModel, TrackPoint(oPC, sPath, i));
        SetMaterialShaderUniformVec4(o, "trk_scent", "trkAt", IntToFloat(i - nFrom + 1), IntToFloat(nTo - nFrom),
            i > nFrom ? TrackBend(oPC, sPath, i - 1) : 0.0, i < nTo - 1 ? TrackBend(oPC, sPath, i) : 0.0);   // so the scent runs on from stride to stride
        if(i < nTo - 1)
        {
            location l = TrackPoint(oPC, sPath, i);
            vector v = GetPositionFromLocation(TrackPoint(oPC, sPath, i + 1)) - GetPositionFromLocation(l);
            float f = GetFacingFromLocation(l) - 90.0;   // the models look along +y
            SetMaterialShaderUniformVec4(o, "trk_scent", "trkTo", v.x * cos(f) + v.y * sin(f), v.y * cos(f) - v.x * sin(f), v.z);
        }
        TrackKeep(oPC, "S", o);
    }
}

// Finds the way from lFrom to lTo and leaves it on the player as sPath + number + X / Y / F, sPath + "N" = strides. FALSE = busy.
int TrackPath(object oPC, location lFrom, location lTo, string sPath)
{
    if(GetLocalInt(oPC, "TRK_BUSY") || GetAreaFromLocation(lFrom) != GetAreaFromLocation(lTo)) return FALSE;
    SetLocalInt(oPC, "TRK_BUSY", 1);
    SetLocalInt(oPC, "TRK_GEN", GetLocalInt(oPC, "TRK_GEN") % 60000 + 1);
    SetLocalInt(oPC, "TRK_TAIL", 0);
    SetLocalInt(oPC, "TRK_HEAD", 0);
    SetLocalLocation(oPC, "TRK_FROM", lFrom);
    SetLocalLocation(oPC, "TRK_TO", lTo);
    SetLocalString(oPC, "TRK_PATH", sPath);
    ExecuteScript("trk_path", oPC);
    return TRUE;
}

// ===== On and off =====
void TrackSay(object oPC, int nText) { FloatingTextStrRefOnCreature(nText, oPC, FALSE); }

void TrackOff(object oPC, int nText = 0)
{
    if(!TrackMode(oPC)) return;
    DeleteLocalInt(oPC, "TRK_MODE");
    DeleteLocalObject(oPC, "TRK_TARGET");
    TrackFadeStart(oPC);
    TrackClear(oPC, "S", TRACK_FADE + 0.1);
    TrackClear(oPC, "C", TRACK_FADE + 0.1);
    if(nText) TrackSay(oPC, nText);
}

int TrackAnimal(object oTarget)
{
    int n = GetRacialType(oTarget);
    return n == RACIAL_TYPE_ANIMAL || n == RACIAL_TYPE_BEAST || n == RACIAL_TYPE_MAGICAL_BEAST || n == RACIAL_TYPE_VERMIN || n == RACIAL_TYPE_DRAGON;
}

void TrackHuntPath(object oPC, object oTarget)
{
    if(!TrackPath(oPC, GetLocation(oPC), GetLocation(oTarget), "TRKH_")) return;
    SetLocalLocation(oPC, "TRK_SEEN_AT", GetLocation(oTarget));
    SetLocalLocation(oPC, "TRK_SEEN_ME", GetLocation(oPC));
}

void TrackTick(object oPC, int nGen)
{
    if(!GetIsObjectValid(oPC) || !TrackMode(oPC) || GetLocalInt(oPC, "TRK_RUN") != nGen) return;
    if(GetArea(oPC) != GetLocalObject(oPC, "TRK_AREA") || (TRACK_COMBAT_OFF && GetIsInCombat(oPC))) { TrackOff(oPC, TXT_OFF); return; }
    TrackPassed(oPC);
    if(TrackMode(oPC) == TRACK_HUNT)
    {
        object oTarget = GetLocalObject(oPC, "TRK_TARGET");
        if(!GetIsObjectValid(oTarget) || GetIsDead(oTarget) || GetArea(oTarget) != GetArea(oPC)) { TrackOff(oPC, TXT_LOST); return; }
        if(GetDistanceBetween(oPC, oTarget) < TRACK_REACHED) { TrackOff(oPC, TXT_REACHED); return; }
        if(GetDistanceBetweenLocations(GetLocation(oTarget), GetLocalLocation(oPC, "TRK_SEEN_AT")) > TRACK_REDRAW
            || GetDistanceBetweenLocations(GetLocation(oPC), GetLocalLocation(oPC, "TRK_SEEN_ME")) > TRACK_RANGE / 2.0) TrackHuntPath(oPC, oTarget);
    }
    DelayCommand(TRACK_TICK, TrackTick(oPC, nGen));
}

// nMode: TRACK_HUNT with a creature, or TRACK_SENSE (use TrackSense of lib_track_task.nss, which also shows the clues).
void TrackOn(object oPC, int nMode, object oTarget = OBJECT_INVALID)
{
    TrackClear(oPC, "S");
    TrackClear(oPC, "C");
    SetLocalInt(oPC, "TRK_MODE", nMode);
    SetLocalObject(oPC, "TRK_AREA", GetArea(oPC));
    SetLocalObject(oPC, "TRK_TARGET", oTarget);
    int nGen = GetLocalInt(oPC, "TRK_RUN") + 1;
    SetLocalInt(oPC, "TRK_RUN", nGen);
    TrackFadeStart(oPC);
    if(nMode == TRACK_HUNT) TrackHuntPath(oPC, oTarget);
    DelayCommand(TRACK_TICK, TrackTick(oPC, nGen));
}

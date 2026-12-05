// test_egw.nss — Ego Weapons: OnUsed demonstration placeable
// Place a placeable with this script as OnUsed to test the system.
// First use: opens the EGW window.
// SHIFT-use (via conversation or second click): simulates killing a humanoid.
#include "lib_egw"

void SimulateKill(object oPC)
{
    // Create a temporary dummy creature, let EgwOnPCKill handle it, destroy immediately.
    // For test purposes we call EgwOnPCKill with a placeholder object.
    // In a real module, wire OnCreatureDeath to call EgwOnPCKill(oKiller, OBJECT_SELF).
    json jWeapon = EgwGetBondByPC(GetObjectUUID(oPC));
    if(JsonGetType(jWeapon) == JSON_TYPE_NULL)
    {
        SendMessageToPC(oPC, "[EGW Test] Przebudź ostrze, zanim zaczniesz symulować zabójstwa.");
        return;
    }

    // Fake a humanoid kill: use a dummy OBJECT_SELF substitute.
    // We build a minimal object: use the placeable itself as a stand-in with RACIAL_TYPE_HUMANOID trick.
    // Since EgwOnPCKill checks GetRacialType, we need a real creature object.
    // For the demo, directly call the weapon's kill-tracking internals.
    string sItemUUID    = JsonGetString(JsonObjectGet(jWeapon, "item_uuid"));
    string sPCUUID      = JsonGetString(JsonObjectGet(jWeapon, "pc_uuid"));
    string sWeaponName  = JsonGetString(JsonObjectGet(jWeapon, "weapon_name"));
    int nEgo            = JsonGetInt   (JsonObjectGet(jWeapon, "ego"));
    int nPowerLevel     = JsonGetInt   (JsonObjectGet(jWeapon, "power_level"));
    int nDemandType     = JsonGetInt   (JsonObjectGet(jWeapon, "demand_type"));
    int nDemandTarget   = JsonGetInt   (JsonObjectGet(jWeapon, "demand_target"));
    int nDemandProgress = JsonGetInt   (JsonObjectGet(jWeapon, "demand_progress"));
    int nLastMet        = JsonGetInt   (JsonObjectGet(jWeapon, "last_demand_met"));

    if(nDemandType == EGW_DEMAND_SACRIFICE_BLOOD)
    {
        SendMessageToPC(oPC, "[EGW Test] Żądanie to poświęcenie krwi — użyj przycisku w oknie.");
        return;
    }

    nDemandProgress++;
    int nEgoGain = 2;
    int nNow = GetTimeSecond() + GetTimeMinute() * 60 + GetTimeHour() * 3600;
    int nNewDemandType   = nDemandType;
    int nNewDemandTarget = nDemandTarget;

    if(nDemandProgress >= nDemandTarget)
    {
        nEgoGain        = 5;
        nNewDemandType  = EgwDetermineNewDemandType(nEgo + nEgoGain);
        nNewDemandTarget = EgwDetermineNewDemandTarget(nNewDemandType, nEgo + nEgoGain);
        nDemandProgress  = 0;
        nLastMet         = nNow;
        EgwRemovePenalty(oPC);
        SendMessageToPC(oPC, "[Mroczna Wola] " + sWeaponName + " drży z zadowolenia...");
    }

    EgwUpsertWeapon(sItemUUID, sPCUUID, sWeaponName,
        nEgo, nPowerLevel, nNewDemandType, nNewDemandTarget, nDemandProgress, nLastMet);

    json jUpdated = EgwGetWeapon(sItemUUID);
    if(JsonGetType(jUpdated) != JSON_TYPE_NULL)
        EgwGrantEgoAndCheckLevelUp(oPC, jUpdated, nEgoGain);

    SendMessageToPC(oPC, "[EGW Test] Symulowano zabójstwo humanoida. Postęp: "
        + IntToString(nDemandProgress) + "/" + IntToString(nDemandTarget));

    int nToken = NuiFindWindow(oPC, EGW_WINDOW);
    if(nToken != 0)
    {
        json jFresh = EgwGetBondByPC(GetObjectUUID(oPC));
        if(JsonGetType(jFresh) != JSON_TYPE_NULL) EgwFeedStatus(oPC, nToken);
    }
}

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    int bShift = GetLocalInt(OBJECT_SELF, "EGW_TEST_SIMULATE");
    if(bShift)
    {
        SetLocalInt(OBJECT_SELF, "EGW_TEST_SIMULATE", 0);
        SimulateKill(oPC);
    }
    else
    {
        SetLocalInt(OBJECT_SELF, "EGW_TEST_SIMULATE", 1);
        EgwCreateWindow(oPC);
        SendMessageToPC(oPC, "[EGW Test] Użyj ponownie, by zasymulować zabójstwo humanoida.");
    }
}

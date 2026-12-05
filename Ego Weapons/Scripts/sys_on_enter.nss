// sys_on_enter.nss — Ego Weapons: restore bonuses and check demand on player enter
#include "lib_egw"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;

    json jWeapon = EgwGetBondByPC(GetObjectUUID(oPC));
    if(JsonGetType(jWeapon) == JSON_TYPE_NULL) return;

    string sItemUUID = JsonGetString(JsonObjectGet(jWeapon, "item_uuid"));
    object oItem     = EgwFindBondedItem(oPC, sItemUUID);

    if(!GetIsObjectValid(oItem))
    {
        // Weapon lost — sever bond silently
        EgwDeleteWeapon(sItemUUID);
        SendMessageToPC(oPC, "[Mroczna Wola] Ostrze zniknęło. Pakt wygasł.");
        return;
    }

    int nPowerLevel = JsonGetInt(JsonObjectGet(jWeapon, "power_level"));
    int nEgo        = JsonGetInt(JsonObjectGet(jWeapon, "ego"));
    string sName    = JsonGetString(JsonObjectGet(jWeapon, "weapon_name"));

    // Re-apply bonuses (item properties persist on the item, but regen is PC effect)
    if(nPowerLevel == EGW_POWER_DOMINANT && !GetLocalInt(oPC, "EGW_REGEN_ACTIVE"))
    {
        SetLocalInt(oPC, "EGW_REGEN_ACTIVE", 1);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, EffectRegenerate(1, 6.0), oPC);
    }

    EgwCheckAndApplyPenalty(oPC, jWeapon);

    int nDemandType   = JsonGetInt(JsonObjectGet(jWeapon, "demand_type"));
    int nDemandTarget = JsonGetInt(JsonObjectGet(jWeapon, "demand_target"));
    int nDemandProg   = JsonGetInt(JsonObjectGet(jWeapon, "demand_progress"));

    string sDemand = EgwGetDemandText(nDemandType, nDemandTarget, nDemandProg);
    string sMsg    = "[Mroczna Wola] " + sName + " szepcze: "
        + EgwGetVoice(nPowerLevel, nDemandType) + "  |  " + sDemand;
    DelayCommand(2.0, SendMessageToPC(oPC, sMsg));
}

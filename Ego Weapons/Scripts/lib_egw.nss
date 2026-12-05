// lib_egw.nss — Ego Weapons: core logic and NUI window
#include "lib_egw_def"

// ----------------------------------------------------------------
// Utility helpers
// ----------------------------------------------------------------

string EgwGetPowerName(int nPowerLevel)
{
    switch(nPowerLevel)
    {
        case EGW_POWER_AWAKENED:   return "Przebudzone";
        case EGW_POWER_HUNGRY:     return "Głodne";
        case EGW_POWER_RAVENOUS:   return "Żarłoczne";
        case EGW_POWER_DOMINANT:   return "Władające";
    }
    return "Nieuśpione";
}

json EgwGetPowerColor(int nPowerLevel)
{
    switch(nPowerLevel)
    {
        case EGW_POWER_AWAKENED:  return NuiColor(180, 180, 255);
        case EGW_POWER_HUNGRY:    return NuiColor(220, 150,  60);
        case EGW_POWER_RAVENOUS:  return NuiColor(220,  60,  60);
        case EGW_POWER_DOMINANT:  return NuiColor(140,   0, 220);
    }
    return NuiColor(200, 200, 200);
}

string EgwGetDemandText(int nDemandType, int nDemandTarget, int nDemandProgress)
{
    int nLeft = nDemandTarget - nDemandProgress;
    if(nLeft < 0) nLeft = 0;

    switch(nDemandType)
    {
        case EGW_DEMAND_KILLS_ANY:
            return "Śmierć i krew. Pochłonij jeszcze " + IntToString(nLeft) + " ofiar.";
        case EGW_DEMAND_KILLS_UNDEAD:
            return "Czuję zimną esencję nieumarłych. Pochłonij " + IntToString(nLeft) + " z nich.";
        case EGW_DEMAND_KILLS_HUMANOID:
            return "Humanoidy — najsmaczniejszy pokarm. Jeszcze " + IntToString(nLeft) + ".";
        case EGW_DEMAND_SACRIFICE_BLOOD:
            return "Pragnę twojej krwi. Poświęć mi ją — wybierz [Poświęć Krew].";
        case EGW_DEMAND_KILLS_OUTSIDER:
            return "Byty spoza światów płoną najjaśniej. Jeszcze " + IntToString(nLeft) + " outsiderów.";
    }
    return "...";
}

string EgwGetVoice(int nPowerLevel, int nDemandType)
{
    int nSeed = GetTimeSecond() % 3;
    if(nPowerLevel == EGW_POWER_AWAKENED)
    {
        if(nSeed == 0) return "„Powoli... uczę się twojego zapachu."";
        if(nSeed == 1) return "„Widzę ich przez twoje oczy. Daj mi więcej."";
        return "„Jestem jeszcze słaby. Nakarm mnie."";
    }
    if(nPowerLevel == EGW_POWER_HUNGRY)
    {
        if(nSeed == 0) return "„Głód narasta. Jeszcze... więcej."";
        if(nSeed == 1) return "„Czuję jak słabniesz beze mnie. To błąd."";
        return "„Jestem twoją prawdziwą siłą. Pozwól mi działać."";
    }
    if(nPowerLevel == EGW_POWER_RAVENOUS)
    {
        if(nSeed == 0) return "„Moje pragnienie jest nienasycone. Ale bliskie."";
        if(nSeed == 1) return "„Już prawie panujemy razem. Jedno ostatnie pchnięcie."";
        return "„Czuję jak nasze żądze się mieszają. To chwila prawdy."";
    }
    if(nPowerLevel == EGW_POWER_DOMINANT)
    {
        if(nSeed == 0) return "„My jesteśmy jedno. Granica zanika."";
        if(nSeed == 1) return "„Twoja wola należy teraz do mnie."";
        return "„Już nie czujesz granicy między nami?"";
    }
    return "„Ostrze jest zimne i milczące."";
}

// ----------------------------------------------------------------
// Item manipulation
// ----------------------------------------------------------------

object EgwFindBondedItem(object oPC, string sBondedUUID)
{
    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem))
    {
        if(GetObjectUUID(oItem) == sBondedUUID) return oItem;
        oItem = GetNextItemInInventory(oPC);
    }
    // Check equipped slots (melee weapons)
    oItem = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oPC);
    if(GetIsObjectValid(oItem) && GetObjectUUID(oItem) == sBondedUUID) return oItem;
    oItem = GetItemInSlot(INVENTORY_SLOT_LEFTHAND, oPC);
    if(GetIsObjectValid(oItem) && GetObjectUUID(oItem) == sBondedUUID) return oItem;
    return OBJECT_INVALID;
}

// Applies item properties directly to the weapon to represent its power.
// Stores the applied level on the item so we can diff-remove on update.
void EgwApplyBonuses(object oPC, int nPowerLevel)
{
    json jWeapon = EgwGetBondByPC(GetObjectUUID(oPC));
    if(JsonGetType(jWeapon) == JSON_TYPE_NULL) return;
    string sItemUUID = JsonGetString(JsonObjectGet(jWeapon, "item_uuid"));
    object oItem = EgwFindBondedItem(oPC, sItemUUID);
    if(!GetIsObjectValid(oItem)) return;

    EgwRemoveBonuses(oPC);

    SetLocalInt(oItem, "EGW_APPLIED_LEVEL", nPowerLevel);
    if(nPowerLevel < EGW_POWER_AWAKENED) return;

    int nEnhBonus = (nPowerLevel >= EGW_POWER_RAVENOUS) ? IP_CONST_ENHANCEMENT_BONUS_2
                                                         : IP_CONST_ENHANCEMENT_BONUS_1;
    AddItemProperty(DURATION_TYPE_PERMANENT,
        ItemPropertyEnhancementBonus(nEnhBonus), oItem);

    if(nPowerLevel == EGW_POWER_HUNGRY)
        AddItemProperty(DURATION_TYPE_PERMANENT,
            ItemPropertyDamageBonus(IP_CONST_DAMAGETYPE_NEGATIVE, IP_CONST_DAMAGEBONUS_1d4), oItem);
    else if(nPowerLevel == EGW_POWER_RAVENOUS)
        AddItemProperty(DURATION_TYPE_PERMANENT,
            ItemPropertyDamageBonus(IP_CONST_DAMAGETYPE_NEGATIVE, IP_CONST_DAMAGEBONUS_1d6), oItem);
    else if(nPowerLevel == EGW_POWER_DOMINANT)
    {
        AddItemProperty(DURATION_TYPE_PERMANENT,
            ItemPropertyDamageBonus(IP_CONST_DAMAGETYPE_NEGATIVE, IP_CONST_DAMAGEBONUS_2d6), oItem);
        // Regeneration on dominant: apply as PC effect, tagged via local var
        SetLocalInt(oPC, "EGW_REGEN_ACTIVE", 1);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, EffectRegenerate(1, 6.0), oPC);
    }
}

// Removes EGW-applied item properties from the bonded weapon.
void EgwRemoveBonuses(object oPC)
{
    json jWeapon = EgwGetBondByPC(GetObjectUUID(oPC));
    if(JsonGetType(jWeapon) == JSON_TYPE_NULL) return;
    string sItemUUID = JsonGetString(JsonObjectGet(jWeapon, "item_uuid"));
    object oItem = EgwFindBondedItem(oPC, sItemUUID);

    if(GetIsObjectValid(oItem))
    {
        int nApplied = GetLocalInt(oItem, "EGW_APPLIED_LEVEL");
        if(nApplied >= EGW_POWER_AWAKENED)
        {
            int nEnhTarget = (nApplied >= EGW_POWER_RAVENOUS)
                ? IP_CONST_ENHANCEMENT_BONUS_2 : IP_CONST_ENHANCEMENT_BONUS_1;
            itemproperty ip = GetFirstItemProperty(oItem);
            while(GetIsItemPropertyValid(ip))
            {
                int nType = GetItemPropertyType(ip);
                if(nType == ITEM_PROPERTY_ENHANCEMENT_BONUS &&
                   GetItemPropertyCostTableValue(ip) == nEnhTarget)
                {
                    RemoveItemProperty(oItem, ip);
                    break;
                }
                ip = GetNextItemProperty(oItem);
            }
            if(nApplied >= EGW_POWER_HUNGRY)
            {
                ip = GetFirstItemProperty(oItem);
                while(GetIsItemPropertyValid(ip))
                {
                    if(GetItemPropertyType(ip) == ITEM_PROPERTY_DAMAGE_BONUS &&
                       GetItemPropertyParam1Value(ip) == IP_CONST_DAMAGETYPE_NEGATIVE)
                    {
                        RemoveItemProperty(oItem, ip);
                        break;
                    }
                    ip = GetNextItemProperty(oItem);
                }
            }
        }
        SetLocalInt(oItem, "EGW_APPLIED_LEVEL", 0);
    }

    // Remove regeneration effect if dominant was active
    if(GetLocalInt(oPC, "EGW_REGEN_ACTIVE"))
    {
        effect e = GetFirstEffect(oPC);
        while(GetIsEffectValid(e))
        {
            effect eNext = GetNextEffect(oPC);
            if(GetEffectType(e) == EFFECT_TYPE_REGENERATE) RemoveEffect(oPC, e);
            e = eNext;
        }
        SetLocalInt(oPC, "EGW_REGEN_ACTIVE", 0);
    }
}

void EgwCheckAndApplyPenalty(object oPC, json jWeapon)
{
    int nDemandType     = JsonGetInt(JsonObjectGet(jWeapon, "demand_type"));
    int nDemandTarget   = JsonGetInt(JsonObjectGet(jWeapon, "demand_target"));
    int nDemandProgress = JsonGetInt(JsonObjectGet(jWeapon, "demand_progress"));
    int nLastMet        = JsonGetInt(JsonObjectGet(jWeapon, "last_demand_met"));
    int nPowerLevel     = JsonGetInt(JsonObjectGet(jWeapon, "power_level"));

    // Blood sacrifice is handled via UI; no auto-penalty for it
    if(nDemandType == EGW_DEMAND_SACRIFICE_BLOOD) return;

    int nNow = GetTimeSecond() + GetTimeMinute() * 60 + GetTimeHour() * 3600;
    int nElapsed = nNow - nLastMet;

    // Penalty kicks in after 2 in-game hours (7200 s) with unsatisfied demand
    int bOverdue = (nLastMet > 0 && nElapsed > 7200 && nDemandProgress < nDemandTarget);
    if(!bOverdue) { EgwRemovePenalty(oPC); return; }

    // Don't stack: only apply if penalty isn't already present
    effect e = GetFirstEffect(oPC);
    while(GetIsEffectValid(e))
    {
        if(GetEffectType(e) == EFFECT_TYPE_SAVING_THROW_DECREASE &&
           GetEffectCreator(e) == GetModule())
        {
            GetNextEffect(oPC);
            return; // already applied
        }
        e = GetNextEffect(oPC);
    }

    effect ePenalty = EffectSavingThrowDecrease(SAVING_THROW_ALL, 2);
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, ePenalty, oPC);
    SendMessageToPC(oPC, "[Mroczna Wola] Ostrze jest niezadowolone. Czujesz drżenie w dłoni... (-2 do rzutów obronnych)");
}

void EgwRemovePenalty(object oPC)
{
    effect e = GetFirstEffect(oPC);
    while(GetIsEffectValid(e))
    {
        effect eNext = GetNextEffect(oPC);
        if(GetEffectType(e) == EFFECT_TYPE_SAVING_THROW_DECREASE &&
           GetEffectCreator(e) == GetModule())
            RemoveEffect(oPC, e);
        e = eNext;
    }
}

// ----------------------------------------------------------------
// Demand / progression logic
// ----------------------------------------------------------------

int EgwDetermineNewDemandType(int nEgo)
{
    // Rotate demand types as ego grows; blood sacrifice only at high ego
    int nRoll = d4(1);
    if(nEgo >= 50 && nRoll == 4) return EGW_DEMAND_SACRIFICE_BLOOD;
    if(nEgo >= 70 && nRoll == 3) return EGW_DEMAND_KILLS_OUTSIDER;
    if(nRoll == 1) return EGW_DEMAND_KILLS_ANY;
    if(nRoll == 2) return EGW_DEMAND_KILLS_UNDEAD;
    return EGW_DEMAND_KILLS_HUMANOID;
}

int EgwDetermineNewDemandTarget(int nDemandType, int nEgo)
{
    if(nDemandType == EGW_DEMAND_SACRIFICE_BLOOD) return 1;
    if(nDemandType == EGW_DEMAND_KILLS_OUTSIDER)  return 2 + nEgo / 25;
    if(nDemandType == EGW_DEMAND_KILLS_UNDEAD)    return 3 + nEgo / 20;
    if(nDemandType == EGW_DEMAND_KILLS_HUMANOID)  return 3 + nEgo / 15;
    return 5 + nEgo / 10;
}

void EgwGrantEgoAndCheckLevelUp(object oPC, json jWeapon, int nEgoGain)
{
    string sItemUUID    = JsonGetString(JsonObjectGet(jWeapon, "item_uuid"));
    string sPCUUID      = JsonGetString(JsonObjectGet(jWeapon, "pc_uuid"));
    string sWeaponName  = JsonGetString(JsonObjectGet(jWeapon, "weapon_name"));
    int nEgo            = JsonGetInt   (JsonObjectGet(jWeapon, "ego"))            + nEgoGain;
    int nPowerLevel     = JsonGetInt   (JsonObjectGet(jWeapon, "power_level"));
    int nDemandType     = JsonGetInt   (JsonObjectGet(jWeapon, "demand_type"));
    int nDemandTarget   = JsonGetInt   (JsonObjectGet(jWeapon, "demand_target"));
    int nDemandProgress = JsonGetInt   (JsonObjectGet(jWeapon, "demand_progress"));
    int nLastMet        = JsonGetInt   (JsonObjectGet(jWeapon, "last_demand_met"));

    if(nEgo > EGW_EGO_MAX) nEgo = EGW_EGO_MAX;

    int nNewPowerLevel = nPowerLevel;
    if(nEgo >= EGW_EGO_THRESHOLD_4 && nPowerLevel < EGW_POWER_DOMINANT)   nNewPowerLevel = EGW_POWER_DOMINANT;
    else if(nEgo >= EGW_EGO_THRESHOLD_3 && nPowerLevel < EGW_POWER_RAVENOUS) nNewPowerLevel = EGW_POWER_RAVENOUS;
    else if(nEgo >= EGW_EGO_THRESHOLD_2 && nPowerLevel < EGW_POWER_HUNGRY)   nNewPowerLevel = EGW_POWER_HUNGRY;

    if(nNewPowerLevel > nPowerLevel)
    {
        SendMessageToPC(oPC, "[Mroczna Wola] " + sWeaponName + " tętni silniej. "
            + EgwGetPowerName(nNewPowerLevel) + "...");
        FloatingTextStringOnCreature("Ostrze awansowało: " + EgwGetPowerName(nNewPowerLevel) + "!", oPC, FALSE);
        EgwApplyBonuses(oPC, nNewPowerLevel);
    }

    // Domination attempt at max ego
    if(nEgo >= EGW_EGO_MAX && nNewPowerLevel == EGW_POWER_DOMINANT)
    {
        SendMessageToPC(oPC, "[Mroczna Wola] " + sWeaponName
            + " zaciska się wokół twojej woli. Czujesz, jak twój umysł... kruszy się.");
        effect eStun = EffectDazed();
        eStun = EffectLinkEffects(eStun, EffectVisualEffect(VFX_COM_BLOOD_SPARK_MEDIUM));
        ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eStun, oPC, 6.0);
        nEgo = 60; // reset ego after domination
    }

    EgwUpsertWeapon(sItemUUID, sPCUUID, sWeaponName,
        nEgo, nNewPowerLevel, nDemandType, nDemandTarget, nDemandProgress, nLastMet);
}

// ----------------------------------------------------------------
// Core actions
// ----------------------------------------------------------------

void EgwAwaken(object oPC, object oWeapon)
{
    string sItemUUID = GetObjectUUID(oWeapon);
    if(EgwIsAwakened(sItemUUID))
    {
        SendMessageToPC(oPC, "[Mroczna Wola] To ostrze jest już przebudzone.");
        return;
    }

    // Check existing bond
    json jExisting = EgwGetBondByPC(GetObjectUUID(oPC));
    if(JsonGetType(jExisting) != JSON_TYPE_NULL)
    {
        SendMessageToPC(oPC, "[Mroczna Wola] Masz już pakt z innym ostrzem. Musisz go najpierw zerwać.");
        return;
    }

    int nMaxHP = GetMaxHitPoints(oPC);
    int nCost  = nMaxHP * EGW_AWAKEN_HP_PCT / 100;
    if(nCost < 1) nCost = 1;
    if(GetCurrentHitPoints(oPC) - nCost <= 0)
    {
        SendMessageToPC(oPC, "[Mroczna Wola] Zbyt słaby, by oddać krew. Rytuał wymaga więcej życia.");
        return;
    }

    ApplyEffectToObject(DURATION_TYPE_INSTANT,
        EffectDamage(nCost, DAMAGE_TYPE_MAGICAL, DAMAGE_POWER_NORMAL), oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT,
        EffectVisualEffect(VFX_COM_BLOOD_CRT_RED), oPC);

    string sName = GetName(oWeapon);
    int nDemandType   = EGW_DEMAND_KILLS_ANY;
    int nDemandTarget = 5;
    int nNow = GetTimeSecond() + GetTimeMinute() * 60 + GetTimeHour() * 3600;

    EgwUpsertWeapon(sItemUUID, GetObjectUUID(oPC), sName,
        1, EGW_POWER_AWAKENED, nDemandType, nDemandTarget, 0, nNow);

    EgwApplyBonuses(oPC, EGW_POWER_AWAKENED);

    SendMessageToPC(oPC, "[Mroczna Wola] Pieczęć krwi pulsuje słabo... "
        + sName + " zadrżało. Pakt zawarty.");
    FloatingTextStringOnCreature("Ostrze przebudzone!", oPC, FALSE);

    int nToken = NuiFindWindow(oPC, EGW_WINDOW);
    if(nToken != 0) EgwFeedStatus(oPC, nToken);
}

void EgwSeverBond(object oPC)
{
    json jWeapon = EgwGetBondByPC(GetObjectUUID(oPC));
    if(JsonGetType(jWeapon) == JSON_TYPE_NULL)
    {
        SendMessageToPC(oPC, "[Mroczna Wola] Nie masz aktywnego paktu.");
        return;
    }

    int nMaxHP = GetMaxHitPoints(oPC);
    int nCost  = nMaxHP * EGW_SEVER_HP_PCT / 100;
    if(nCost < 1) nCost = 1;
    int nHP = GetCurrentHitPoints(oPC);
    if(nHP - nCost <= 0) nCost = nHP - 1;

    ApplyEffectToObject(DURATION_TYPE_INSTANT,
        EffectDamage(nCost, DAMAGE_TYPE_MAGICAL, DAMAGE_POWER_NORMAL), oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT,
        EffectVisualEffect(VFX_COM_BLOOD_CRT_RED), oPC);

    string sName = JsonGetString(JsonObjectGet(jWeapon, "weapon_name"));
    // Remove bonuses before deleting the DB record (EgwRemoveBonuses queries the DB)
    EgwRemoveBonuses(oPC);
    EgwRemovePenalty(oPC);
    EgwDeleteWeapon(JsonGetString(JsonObjectGet(jWeapon, "item_uuid")));

    SendMessageToPC(oPC, "[Mroczna Wola] " + sName
        + " wydało przeraźliwy, niesłyszalny krzyk. Pakt zerwany — lecz blizna pozostanie.");

    int nToken = NuiFindWindow(oPC, EGW_WINDOW);
    if(nToken != 0) EgwFeedIdle(oPC, nToken);
}

void EgwSacrificeBood(object oPC)
{
    json jWeapon = EgwGetBondByPC(GetObjectUUID(oPC));
    if(JsonGetType(jWeapon) == JSON_TYPE_NULL) return;

    int nDemandType = JsonGetInt(JsonObjectGet(jWeapon, "demand_type"));
    if(nDemandType != EGW_DEMAND_SACRIFICE_BLOOD)
    {
        SendMessageToPC(oPC, "[Mroczna Wola] Ostrze nie żąda teraz twojej krwi.");
        return;
    }

    int nMaxHP = GetMaxHitPoints(oPC);
    int nCost  = nMaxHP / 10;
    if(nCost < 1) nCost = 1;
    if(GetCurrentHitPoints(oPC) - nCost <= 0)
    {
        SendMessageToPC(oPC, "[Mroczna Wola] Zbyt mało życia, by przeżyć ofiarę.");
        return;
    }

    ApplyEffectToObject(DURATION_TYPE_INSTANT,
        EffectDamage(nCost, DAMAGE_TYPE_MAGICAL, DAMAGE_POWER_NORMAL), oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT,
        EffectVisualEffect(VFX_COM_BLOOD_CRT_RED), oPC);

    string sItemUUID   = JsonGetString(JsonObjectGet(jWeapon, "item_uuid"));
    string sPCUUID     = JsonGetString(JsonObjectGet(jWeapon, "pc_uuid"));
    string sWeaponName = JsonGetString(JsonObjectGet(jWeapon, "weapon_name"));
    int nNow = GetTimeSecond() + GetTimeMinute() * 60 + GetTimeHour() * 3600;

    int nNewDemandType   = EgwDetermineNewDemandType(JsonGetInt(JsonObjectGet(jWeapon, "ego")) + 5);
    int nNewDemandTarget = EgwDetermineNewDemandTarget(nNewDemandType, JsonGetInt(JsonObjectGet(jWeapon, "ego")) + 5);

    EgwUpsertWeapon(sItemUUID, sPCUUID, sWeaponName,
        JsonGetInt(JsonObjectGet(jWeapon, "ego")), JsonGetInt(JsonObjectGet(jWeapon, "power_level")),
        nNewDemandType, nNewDemandTarget, 0, nNow);

    EgwRemovePenalty(oPC);

    // Ego gain for blood sacrifice
    json jUpdated = EgwGetWeapon(sItemUUID);
    if(JsonGetType(jUpdated) != JSON_TYPE_NULL)
        EgwGrantEgoAndCheckLevelUp(oPC, jUpdated, 5);

    SendMessageToPC(oPC, "[Mroczna Wola] " + sWeaponName
        + " wchłania twoją krew z wdzięcznością. Czujesz jej ciepło w głowicy.");

    int nToken = NuiFindWindow(oPC, EGW_WINDOW);
    if(nToken != 0)
    {
        json jFresh = EgwGetBondByPC(GetObjectUUID(oPC));
        if(JsonGetType(jFresh) != JSON_TYPE_NULL) EgwFeedStatus(oPC, nToken);
    }
}

// Called from module OnCreatureDeath handler.
void EgwOnPCKill(object oPC, object oKilled)
{
    if(!GetIsPC(oPC)) return;
    json jWeapon = EgwGetBondByPC(GetObjectUUID(oPC));
    if(JsonGetType(jWeapon) == JSON_TYPE_NULL) return;

    // Weapon must be equipped in a melee hand
    string sItemUUID = JsonGetString(JsonObjectGet(jWeapon, "item_uuid"));
    object oRight = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oPC);
    object oLeft  = GetItemInSlot(INVENTORY_SLOT_LEFTHAND,  oPC);
    int bEquipped = (GetIsObjectValid(oRight) && GetObjectUUID(oRight) == sItemUUID)
                 || (GetIsObjectValid(oLeft)  && GetObjectUUID(oLeft)  == sItemUUID);
    if(!bEquipped) return;

    int nDemandType     = JsonGetInt(JsonObjectGet(jWeapon, "demand_type"));
    int nDemandTarget   = JsonGetInt(JsonObjectGet(jWeapon, "demand_target"));
    int nDemandProgress = JsonGetInt(JsonObjectGet(jWeapon, "demand_progress"));

    // Blood sacrifice demand doesn't count kills
    if(nDemandType == EGW_DEMAND_SACRIFICE_BLOOD) return;

    int nRacialType = GetRacialType(oKilled);
    int bCounts = FALSE;

    switch(nDemandType)
    {
        case EGW_DEMAND_KILLS_ANY:      bCounts = TRUE; break;
        case EGW_DEMAND_KILLS_UNDEAD:   bCounts = (nRacialType == RACIAL_TYPE_UNDEAD);    break;
        case EGW_DEMAND_KILLS_HUMANOID: bCounts = (nRacialType == RACIAL_TYPE_HUMANOID);  break;
        case EGW_DEMAND_KILLS_OUTSIDER: bCounts = (nRacialType == RACIAL_TYPE_OUTSIDER);  break;
    }

    if(!bCounts) return;

    nDemandProgress++;
    int nEgoGain = 2;
    int nNow = GetTimeSecond() + GetTimeMinute() * 60 + GetTimeHour() * 3600;

    int nNewDemandType   = nDemandType;
    int nNewDemandTarget = nDemandTarget;
    int nLastMet         = JsonGetInt(JsonObjectGet(jWeapon, "last_demand_met"));

    string sWeaponName = JsonGetString(JsonObjectGet(jWeapon, "weapon_name"));
    string sPCUUID     = JsonGetString(JsonObjectGet(jWeapon, "pc_uuid"));
    int nEgo           = JsonGetInt   (JsonObjectGet(jWeapon, "ego"));
    int nPowerLevel    = JsonGetInt   (JsonObjectGet(jWeapon, "power_level"));

    if(nDemandProgress >= nDemandTarget)
    {
        nEgoGain = 5; // bonus for completing demand
        nNewDemandType   = EgwDetermineNewDemandType(nEgo + nEgoGain);
        nNewDemandTarget = EgwDetermineNewDemandTarget(nNewDemandType, nEgo + nEgoGain);
        nDemandProgress  = 0;
        nLastMet         = nNow;
        EgwRemovePenalty(oPC);
        SendMessageToPC(oPC, "[Mroczna Wola] " + sWeaponName + " drży z zadowolenia...");
    }

    EgwUpsertWeapon(sItemUUID, sPCUUID, sWeaponName,
        nEgo, nPowerLevel, nNewDemandType, nNewDemandTarget, nDemandProgress, lastMet);

    // Ego gain + possible level up
    json jUpdated = EgwGetWeapon(sItemUUID);
    if(JsonGetType(jUpdated) != JSON_TYPE_NULL)
        EgwGrantEgoAndCheckLevelUp(oPC, jUpdated, nEgoGain);

    // Refresh window if open
    int nToken = NuiFindWindow(oPC, EGW_WINDOW);
    if(nToken != 0)
    {
        json jFresh = EgwGetBondByPC(GetObjectUUID(oPC));
        if(JsonGetType(jFresh) != JSON_TYPE_NULL) EgwFeedStatus(oPC, nToken);
    }
}

// ----------------------------------------------------------------
// NUI window layout
// ----------------------------------------------------------------

json EgwBuildStatusView(object oPC)
{
    float fBtnH   = GetNuiScaleDimension(oPC, 32.0);
    float fLblH   = GetNuiScaleDimension(oPC, 26.0);
    float fProgH  = GetNuiScaleDimension(oPC, 22.0);
    float fVoiceH = GetNuiScaleDimension(oPC, 70.0);

    // Title: weapon name + power
    json jTitle = NuiLabel(NuiBind(EGW_BIND_TITLE),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiHeight(jTitle, fLblH);

    json jPowerLbl = NuiLabel(NuiBind(EGW_BIND_POWER_LBL),
        JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jPowerLbl = NuiStyleForegroundColor(jPowerLbl, NuiBind(EGW_BIND_POWER_COL));
    jPowerLbl = NuiWidth(jPowerLbl, GetNuiScaleDimension(oPC, 130.0));
    jPowerLbl = NuiHeight(jPowerLbl, fLblH);

    json jTitleRow = JsonArray();
    jTitleRow = JsonArrayInsert(jTitleRow, jTitle);
    jTitleRow = JsonArrayInsert(jTitleRow, jPowerLbl);

    // Ego progress bar
    json jEgoLblLeft = NuiLabel(JsonString("Ego:"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jEgoLblLeft = NuiWidth(jEgoLblLeft, GetNuiScaleDimension(oPC, 36.0));
    jEgoLblLeft = NuiHeight(jEgoLblLeft, fProgH);

    json jEgoBar = NuiProgress(NuiBind(EGW_BIND_EGO_PROGRESS));
    jEgoBar = NuiHeight(jEgoBar, fProgH);

    json jEgoNumLbl = NuiLabel(NuiBind(EGW_BIND_EGO_LBL),
        JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jEgoNumLbl = NuiWidth(jEgoNumLbl, GetNuiScaleDimension(oPC, 55.0));
    jEgoNumLbl = NuiHeight(jEgoNumLbl, fProgH);

    json jEgoRow = JsonArray();
    jEgoRow = JsonArrayInsert(jEgoRow, jEgoLblLeft);
    jEgoRow = JsonArrayInsert(jEgoRow, jEgoBar);
    jEgoRow = JsonArrayInsert(jEgoRow, jEgoNumLbl);

    // Demand description
    json jDemandHdr = NuiLabel(JsonString("Żądanie:"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jDemandHdr = NuiHeight(jDemandHdr, GetNuiScaleDimension(oPC, 20.0));

    json jDemandLbl = NuiLabel(NuiBind(EGW_BIND_DEMAND_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_TOP));
    jDemandLbl = NuiHeight(jDemandLbl, GetNuiScaleDimension(oPC, 50.0));

    // Penalty row (hidden unless overdue)
    json jPenaltyLbl = NuiLabel(NuiBind(EGW_BIND_PENALTY_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jPenaltyLbl = NuiStyleForegroundColor(jPenaltyLbl, NuiColor(220, 60, 60));
    jPenaltyLbl = NuiVisible(jPenaltyLbl, NuiBind(EGW_BIND_PENALTY_VIS));
    jPenaltyLbl = NuiHeight(jPenaltyLbl, fLblH);

    // Voice text
    json jVoiceLbl = NuiText(NuiBind(EGW_BIND_VOICE_LBL), FALSE);
    jVoiceLbl = NuiHeight(jVoiceLbl, fVoiceH);

    // Sacrifice blood button (visible only when demand = blood)
    json jSacrificeBtn = NuiButton(JsonString("Poświęć Krew"));
    jSacrificeBtn = NuiId(jSacrificeBtn, EGW_BTN_SACRIFICE);
    jSacrificeBtn = NuiEnabled(jSacrificeBtn, NuiBind(EGW_BIND_SACRIFICE_ENA));
    jSacrificeBtn = NuiVisible(jSacrificeBtn, NuiBind(EGW_BIND_SACRIFICE_VIS));
    jSacrificeBtn = NuiHeight(jSacrificeBtn, fBtnH);

    // Sever bond button
    json jSeverBtn = NuiButton(JsonString("Zerwij Pakt"));
    jSeverBtn = NuiId(jSeverBtn, EGW_BTN_SEVER);
    jSeverBtn = NuiEnabled(jSeverBtn, NuiBind(EGW_BIND_SEVER_ENA));
    jSeverBtn = NuiHeight(jSeverBtn, fBtnH);
    jSeverBtn = NuiWidth(jSeverBtn, GetNuiScaleDimension(oPC, 120.0));
    jSeverBtn = NuiTooltip(jSeverBtn, JsonString("Zerwanie paktu kosztuje 25% HP i usuwa wszystkie bonusy."));

    json jBotRow = JsonArray();
    jBotRow = JsonArrayInsert(jBotRow, NuiSpacer());
    jBotRow = JsonArrayInsert(jBotRow, jSacrificeBtn);
    jBotRow = JsonArrayInsert(jBotRow, jSeverBtn);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiRow(jTitleRow));
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 6.0));
    jCol = JsonArrayInsert(jCol, NuiRow(jEgoRow));
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 4.0));
    jCol = JsonArrayInsert(jCol, jDemandHdr);
    jCol = JsonArrayInsert(jCol, jDemandLbl);
    jCol = JsonArrayInsert(jCol, jPenaltyLbl);
    jCol = JsonArrayInsert(jCol, jVoiceLbl);
    jCol = JsonArrayInsert(jCol, NuiRow(jBotRow));

    float fContentW = GetNuiScaleDimension(oPC, 420.0);
    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    json jMainRow = JsonArray();
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    jMainRow = JsonArrayInsert(jMainRow, NuiWidth(NuiCol(jCol), fContentW));
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    return NuiRow(jMainRow);
}

json EgwBuildIdleView(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, 36.0);
    float fLblH = GetNuiScaleDimension(oPC, 26.0);

    json jInfoLbl = NuiLabel(
        JsonString("Nie posiadasz przebudzonego ostrza.\n"
                   "Wyposaż się w jednoręczną broń białą\n"
                   "i kliknij Przebudź, by zawrzeć pakt."),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jInfoLbl = NuiHeight(jInfoLbl, GetNuiScaleDimension(oPC, 100.0));

    json jAwakenBtn = NuiButton(JsonString("Przebudź Ostrze"));
    jAwakenBtn = NuiId(jAwakenBtn, EGW_BTN_AWAKEN);
    jAwakenBtn = NuiEnabled(jAwakenBtn, NuiBind(EGW_BIND_AWAKEN_ENA));
    jAwakenBtn = NuiHeight(jAwakenBtn, fBtnH);
    jAwakenBtn = NuiTooltip(jAwakenBtn, JsonString("Rytuał przebudzenia kosztuje 25% punktów życia."));

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());
    jBtnRow = JsonArrayInsert(jBtnRow, jAwakenBtn);
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jInfoLbl);
    jCol = JsonArrayInsert(jCol, NuiRow(jBtnRow));

    float fContentW = GetNuiScaleDimension(oPC, 420.0);
    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    json jMainRow = JsonArray();
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    jMainRow = JsonArrayInsert(jMainRow, NuiWidth(NuiCol(jCol), fContentW));
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    return NuiRow(jMainRow);
}

void EgwCreateWindow(object oPC)
{
    if(NuiFindWindow(oPC, EGW_WINDOW) != 0)
    {
        int nToken = NuiFindWindow(oPC, EGW_WINDOW);
        json jWeapon = EgwGetBondByPC(GetObjectUUID(oPC));
        if(JsonGetType(jWeapon) != JSON_TYPE_NULL)
            EgwFeedStatus(oPC, nToken);
        else
            EgwFeedIdle(oPC, nToken);
        return;
    }

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))
               - GetNuiScaleDimension(oPC, EGW_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT))
               - GetNuiScaleDimension(oPC, EGW_H)) / 2.0;
    json jGeom = NuiRect(fCX, fCY, GetNuiScaleDimension(oPC, EGW_W), GetNuiScaleDimension(oPC, EGW_H));

    float fBtnH = GetNuiScaleDimension(oPC, 28.0);
    json jCloseBtn = NuiButton(JsonString("X"));
    jCloseBtn = NuiId(jCloseBtn, EGW_BTN_CLOSE);
    jCloseBtn = NuiWidth(jCloseBtn, GetNuiScaleDimension(oPC, 28.0));
    jCloseBtn = NuiHeight(jCloseBtn, fBtnH);

    json jTopRow = JsonArray();
    jTopRow = JsonArrayInsert(jTopRow, NuiSpacer());
    jTopRow = JsonArrayInsert(jTopRow, jCloseBtn);

    json jWeapon = EgwGetBondByPC(GetObjectUUID(oPC));
    json jContent = (JsonGetType(jWeapon) != JSON_TYPE_NULL)
        ? EgwBuildStatusView(oPC)
        : EgwBuildIdleView(oPC);

    json jSwapGrp = NuiGroup(jContent, FALSE, NUI_SCROLLBARS_NONE);
    jSwapGrp = NuiId(jSwapGrp, EGW_GRP_SWAP);

    json jRootChildren = JsonArray();
    jRootChildren = JsonArrayInsert(jRootChildren, NuiRow(jTopRow));
    jRootChildren = JsonArrayInsert(jRootChildren, jSwapGrp);
    json jRoot = NuiCol(jRootChildren);

    json jWin = NuiWindow(jRoot,
        JsonString("Mroczna Wola"),
        NuiBind(EGW_BIND_WIN_GEOM),
        JsonBool(FALSE), JsonBool(FALSE),
        JsonBool(FALSE), JsonBool(TRUE),
        JsonBool(FALSE));

    int nToken = NuiCreate(oPC, jWin, EGW_WINDOW, EGW_EV_SCRIPT);
    NuiSetBind(oPC, nToken, EGW_BIND_WIN_GEOM, jGeom);

    if(JsonGetType(jWeapon) != JSON_TYPE_NULL)
        EgwFeedStatus(oPC, nToken);
    else
        EgwFeedIdle(oPC, nToken);
}

// ----------------------------------------------------------------
// Feed functions
// ----------------------------------------------------------------

void EgwFeedStatus(object oPC, int nToken)
{
    json jWeapon = EgwGetBondByPC(GetObjectUUID(oPC));
    if(JsonGetType(jWeapon) == JSON_TYPE_NULL) { EgwFeedIdle(oPC, nToken); return; }

    string sName    = JsonGetString(JsonObjectGet(jWeapon, "weapon_name"));
    int nEgo        = JsonGetInt   (JsonObjectGet(jWeapon, "ego"));
    int nPowerLevel = JsonGetInt   (JsonObjectGet(jWeapon, "power_level"));
    int nDemandType = JsonGetInt   (JsonObjectGet(jWeapon, "demand_type"));
    int nDemandTgt  = JsonGetInt   (JsonObjectGet(jWeapon, "demand_target"));
    int nDemandProg = JsonGetInt   (JsonObjectGet(jWeapon, "demand_progress"));
    int nLastMet    = JsonGetInt   (JsonObjectGet(jWeapon, "last_demand_met"));

    NuiSetGroupLayout(oPC, nToken, EGW_GRP_SWAP, EgwBuildStatusView(oPC));

    NuiSetBind(oPC, nToken, EGW_BIND_TITLE,     JsonString(sName));
    NuiSetBind(oPC, nToken, EGW_BIND_POWER_LBL, JsonString("[" + EgwGetPowerName(nPowerLevel) + "]"));
    NuiSetBind(oPC, nToken, EGW_BIND_POWER_COL, EgwGetPowerColor(nPowerLevel));
    NuiSetBind(oPC, nToken, EGW_BIND_EGO_PROGRESS, JsonFloat(IntToFloat(nEgo) / 100.0));
    NuiSetBind(oPC, nToken, EGW_BIND_EGO_LBL,   JsonString(IntToString(nEgo) + " / 100"));
    NuiSetBind(oPC, nToken, EGW_BIND_DEMAND_LBL, JsonString(EgwGetDemandText(nDemandType, nDemandTgt, nDemandProg)));
    NuiSetBind(oPC, nToken, EGW_BIND_VOICE_LBL,  JsonString(EgwGetVoice(nPowerLevel, nDemandType)));

    int bBlood  = (nDemandType == EGW_DEMAND_SACRIFICE_BLOOD);
    NuiSetBind(oPC, nToken, EGW_BIND_SACRIFICE_VIS, JsonBool(bBlood));
    NuiSetBind(oPC, nToken, EGW_BIND_SACRIFICE_ENA, JsonBool(bBlood));
    NuiSetBind(oPC, nToken, EGW_BIND_SEVER_VIS,     JsonBool(TRUE));
    NuiSetBind(oPC, nToken, EGW_BIND_SEVER_ENA,     JsonBool(TRUE));

    // Check penalty status
    int nNow     = GetTimeSecond() + GetTimeMinute() * 60 + GetTimeHour() * 3600;
    int bOverdue = (nLastMet > 0 && (nNow - nLastMet) > 7200 && nDemandProg < nDemandTgt
                   && nDemandType != EGW_DEMAND_SACRIFICE_BLOOD);
    NuiSetBind(oPC, nToken, EGW_BIND_PENALTY_VIS, JsonBool(bOverdue));
    NuiSetBind(oPC, nToken, EGW_BIND_PENALTY_LBL, JsonString("Ostrze jest niezadowolone! (-2 do rzutów obronnych)"));
}

void EgwFeedIdle(object oPC, int nToken)
{
    NuiSetGroupLayout(oPC, nToken, EGW_GRP_SWAP, EgwBuildIdleView(oPC));

    object oRight = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oPC);
    int bHasMelee = GetIsObjectValid(oRight)
                 && GetWeaponRanged(oRight) == FALSE
                 && GetItemBaseType(oRight) != BASE_ITEM_INVALID;

    NuiSetBind(oPC, nToken, EGW_BIND_AWAKEN_ENA, JsonBool(bHasMelee));
    NuiSetBind(oPC, nToken, EGW_BIND_AWAKEN_VIS, JsonBool(TRUE));
}

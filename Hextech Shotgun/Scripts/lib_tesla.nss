// Hextech shotgun (rifle and cells in the code): a new ranged base item with its own ammunition (needs NWNX Events and Damage).
// The engine knows ammunition only for its own weapon rows. A new row may shoot when it has the Unlimited Ammunition
// property, and then the engine takes one from the stack of the weapon itself. We block that and take a cell instead.
#include "cfg_tesla"
#include "nwnx_events"
#include "nwnx_damage"

const string TESLA_SHOTS = "TESLA_SHOTS";   // attacks already rolled, not yet fired, two characters each: H hit, M miss, D no cell, then the kind of cell

// NWNX_PluginExists of nwnx.nss uses the old calling convention and always answers 0 on 8193.37.
int TeslaNwnx(string sPlugin) { NWNXPushString(sPlugin); NWNXCall("NWNX_Core", "PluginExists"); return NWNXPopInt(); }

int TeslaIsRifle(object oItem) { return GetBaseItemType(oItem) == TESLA_BASE_RIFLE; }

// Cells in the ammunition slot (the one of bolts); OBJECT_INVALID when it is empty or holds something else.
object TeslaLoadedCells(object oOwner)
{
    object oItem = GetItemInSlot(INVENTORY_SLOT_BOLTS, oOwner);
    return GetBaseItemType(oItem) == TESLA_BASE_CELL ? oItem : OBJECT_INVALID;
}

// Cells of oOwner: loaded and carried, also inside bags.
int TeslaCells(object oOwner)
{
    object oLoaded = TeslaLoadedCells(oOwner);
    int n = GetIsObjectValid(oLoaded) ? GetItemStackSize(oLoaded) : 0;
    object oItem = GetFirstItemInInventory(oOwner);
    while (GetIsObjectValid(oItem))
    {
        if (GetBaseItemType(oItem) == TESLA_BASE_CELL) n += GetItemStackSize(oItem);
        oItem = GetNextItemInInventory(oOwner);
    }
    return n;
}

// Cells leave the ammunition slot together with the rifle: the engine would fire them from a crossbow.
void TeslaUnload(object oOwner)
{
    object oItem = TeslaLoadedCells(oOwner);
    if (GetIsObjectValid(oItem) && !TeslaIsRifle(GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oOwner))) AssignCommand(oOwner, ActionUnequipItem(oItem));
}

int TeslaKind(object oCell)
{
    string sTag = GetTag(oCell);
    return sTag == TESLA_RES_CELL_FIRE ? 1 : sTag == TESLA_RES_CELL_COLD ? 2 : 0;
}

// The kind the rifle is set to, from the damage bonus that chooses the flying shell; -1 when it has none.
int TeslaRifleKind(object oRifle)
{
    itemproperty ip = GetFirstItemProperty(oRifle);
    while (GetIsItemPropertyValid(ip))
    {
        if (GetItemPropertyType(ip) == ITEM_PROPERTY_DAMAGE_BONUS && GetItemPropertyCostTableValue(ip) == TESLA_SHELL_COST) return GetItemPropertySubType(ip) - TESLA_SHELL_SUBTYPE;
        ip = GetNextItemProperty(oRifle);
    }
    return -1;
}

// The stack from which the shot after nSkip others takes its cell: the ammunition slot, then carried cells of the same kind, then any other. OBJECT_INVALID when there are fewer cells.
object TeslaNextCell(object oOwner, int nSkip = 0)
{
    object oItem = TeslaLoadedCells(oOwner);
    int nKind = GetIsObjectValid(oItem) ? TeslaKind(oItem) : TeslaRifleKind(GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oOwner));
    if (GetIsObjectValid(oItem))
    {
        nSkip -= GetItemStackSize(oItem);
        if (nSkip < 0) return oItem;
    }
    int bSame;
    for (bSame = TRUE; bSame >= FALSE; bSame--)
    {
        oItem = GetFirstItemInInventory(oOwner);
        while (GetIsObjectValid(oItem))
        {
            if (GetBaseItemType(oItem) == TESLA_BASE_CELL && (TeslaKind(oItem) == nKind) == bSame)
            {
                nSkip -= GetItemStackSize(oItem);
                if (nSkip < 0) return oItem;
            }
            oItem = GetNextItemInInventory(oOwner);
        }
    }
    return OBJECT_INVALID;
}

// Puts carried cells into the empty ammunition slot of an owner with the rifle. In a fight the engine does it after the attack; until then the shots take carried cells.
void TeslaLoad(object oOwner)
{
    if (!TeslaIsRifle(GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oOwner)) || GetIsObjectValid(GetItemInSlot(INVENTORY_SLOT_BOLTS, oOwner))) return;
    object oItem = TeslaNextCell(oOwner);
    if (GetIsObjectValid(oItem)) AssignCommand(oOwner, ActionEquipItem(oItem, INVENTORY_SLOT_BOLTS));
}

// Lets the equipped rifle shoot only while there are cells (and NWNX, without it the engine would use up the rifle), and sets it to the kind of the cell after nSkip others.
// shortcut: the shell follows the cell loaded when the round is rolled; if a stack ends inside a round, the last shots of that round still fly in the old colour. Flash, hit and damage are always right.
void TeslaRefresh(object oOwner, int nSkip = 0)
{
    object oRifle = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oOwner);
    if (!TeslaIsRifle(oRifle)) return;
    object oCell = TeslaNextCell(oOwner, nSkip);
    int bLoaded = GetIsObjectValid(oCell) && TeslaNwnx("NWNX_Events") && TeslaNwnx("NWNX_Damage");
    int bHas;
    itemproperty ip = GetFirstItemProperty(oRifle);
    while (GetIsItemPropertyValid(ip))
    {
        if (GetItemPropertyType(ip) == ITEM_PROPERTY_UNLIMITED_AMMUNITION)
        {
            if (bLoaded) bHas = TRUE; else RemoveItemProperty(oRifle, ip);
        }
        ip = GetNextItemProperty(oRifle);
    }
    if (bLoaded && !bHas)
        AddItemProperty(DURATION_TYPE_PERMANENT, ItemPropertyCustom(ITEM_PROPERTY_UNLIMITED_AMMUNITION, TESLA_AMMO_SUBTYPE, IP_CONST_UNLIMITEDAMMO_BASIC), oRifle);
    int nKind = TeslaKind(oCell);
    if (!GetIsObjectValid(oCell) || TeslaRifleKind(oRifle) == nKind) return;
    ip = GetFirstItemProperty(oRifle);
    while (GetIsItemPropertyValid(ip))
    {
        if (GetItemPropertyType(ip) == ITEM_PROPERTY_DAMAGE_BONUS && GetItemPropertyCostTableValue(ip) == TESLA_SHELL_COST) RemoveItemProperty(oRifle, ip);
        ip = GetNextItemProperty(oRifle);
    }
    AddItemProperty(DURATION_TYPE_PERMANENT, ItemPropertyCustom(ITEM_PROPERTY_DAMAGE_BONUS, TESLA_SHELL_SUBTYPE + nKind, TESLA_SHELL_COST), oRifle);
}

// Firearm hold and shot instead of the crossbow ones while the rifle is in hand. The clips are in a_ba_custom.mdl.
void TeslaPose(object oOwner)
{
    int bRifle = TeslaIsRifle(GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oOwner));
    ReplaceObjectAnimation(oOwner, "xbowrdy", bRifle ? "hx_ready" : "");
    ReplaceObjectAnimation(oOwner, "xbowshot", bRifle ? "hx_shot" : "");
    ReplaceObjectAnimation(oOwner, "xbowr", bRifle ? "hx_carry" : "");
    ReplaceObjectAnimation(oOwner, "pause1", !bRifle ? "" : GetGender(oOwner) == GENDER_FEMALE ? "hx_idlef" : "hx_idle");
}

void TeslaTakeCell(object oOwner)
{
    object oItem = TeslaNextCell(oOwner);
    if (!GetIsObjectValid(oItem)) return;
    TeslaRefresh(oOwner, 1);
    int nStack = GetItemStackSize(oItem);
    if (nStack > 1) SetItemStackSize(oItem, nStack - 1); else { DestroyObject(oItem); DelayCommand(0.1, TeslaLoad(oOwner)); }
}

int TeslaMax0(int n) { return n > 0 ? n : 0; }

// NWNX attack event, once per attack, before the shot leaves: weapon damage becomes that of the cell, an attack without a cell fails.
void TeslaOnAttack(object oShooter)
{
    object oWeapon = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oShooter);
    int bRifle = TeslaIsRifle(oWeapon);
    int nWeapon = GetBaseItemType(oWeapon);
    if (!bRifle && ((nWeapon != BASE_ITEM_LIGHTCROSSBOW && nWeapon != BASE_ITEM_HEAVYCROSSBOW) || !GetIsObjectValid(TeslaLoadedCells(oShooter)))) return;
    struct NWNX_Damage_AttackEventData d = NWNX_Damage_GetAttackEventData();
    if (!d.bRangedAttack) return;
    if (!bRifle)   // cells still lie in the slot of bolts: the crossbow misses, TeslaOnDecrement keeps the cell
    {
        d.iAttackResult = 4;
        NWNX_Damage_SetAttackEventData(d);
        return;
    }
    string sShots = d.iAttackNumber == 1 ? "" : GetLocalString(oShooter, TESLA_SHOTS);   // a new round drops shots that were interrupted
    int bHit = d.iAttackResult == 1 || d.iAttackResult == 3 || d.iAttackResult == 7 || d.iAttackResult == 10;
    string sShot = bHit ? "H" : "M";
    object oCell = TeslaNextCell(oShooter, GetStringLength(sShots) / 2);
    int nKind = TeslaKind(oCell);
    if (!GetIsObjectValid(oCell))   // more attacks in this round than cells
    {
        sShot = "D";
        d.iAttackResult = 4;
    }
    int nDamage = TeslaMax0(d.iBase) + TeslaMax0(d.iPierce) + TeslaMax0(d.iBludgeoning) + TeslaMax0(d.iSlash);
    d.iBase = -1; d.iPierce = -1; d.iBludgeoning = -1; d.iSlash = -1; d.iCustom1 = -1; d.iCustom2 = -1; d.iCustom3 = -1;   // custom 1-3: the zero bonus that chooses the projectile
    if (sShot == "H")
    {
        if (nKind == 1) d.iFire = TeslaMax0(d.iFire) + nDamage;
        else if (nKind == 2) d.iCold = TeslaMax0(d.iCold) + nDamage;
        else d.iElectrical = TeslaMax0(d.iElectrical) + nDamage;
    }
    NWNX_Damage_SetAttackEventData(d);
    SetLocalObject(oShooter, "TESLA_TARGET", d.oTarget);
    SetLocalString(oShooter, TESLA_SHOTS, sShots + sShot + IntToString(nKind));
}

// The flash stands at the muzzle of a human. Other bodies hold the gun lower or higher (legs and shoulders of their skeletons), WEAPONSCALE resizes the gun.
// The race, not the appearance row: NPC dwarves have rows of their own.
effect TeslaMuzzle(object oShooter, int nKind)
{
    float fUp;
    switch (GetRacialType(oShooter))
    {
        case RACIAL_TYPE_DWARF: fUp = -0.35; break;
        case RACIAL_TYPE_ELF: fUp = -0.13; break;
        case RACIAL_TYPE_GNOME: fUp = -0.45; break;
        case RACIAL_TYPE_HALFLING: fUp = -0.46; break;
        case RACIAL_TYPE_HALFORC: fUp = 0.11; break;
    }
    float fGun = StringToFloat(Get2DAString("appearance", "WEAPONSCALE", GetAppearanceType(oShooter)));
    if (fGun <= 0.0) fGun = 1.0;
    fGun -= 1.0;
    return EffectVisualEffect(TESLA_VFX_MUZZLE + 2 * nKind, FALSE, 1.0, Vector(0.0, 0.77 * fGun, fUp + 0.067 * fGun));
}

int TeslaDie(int nSides) { return nSides > 0 ? Random(nSides) + 1 : 0; }

void TeslaBurn(object oTarget)
{
    int n = TeslaDie(TESLA_BURN_DIE);
    if (n > 0 && GetIsObjectValid(oTarget)) ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(n, DAMAGE_TYPE_FIRE), oTarget);
}

// What a hit leaves on the target. Run by the shooter, so the damage and the slowing are theirs.
void TeslaAfterHit(object oTarget, int nKind)
{
    if (nKind == 1) DelayCommand(1.0, TeslaBurn(oTarget));
    if (nKind != 2 || TESLA_CHILL_PERCENT <= 0 || GetObjectType(oTarget) != OBJECT_TYPE_CREATURE) return;
    effect e = GetFirstEffect(oTarget);
    while (GetIsEffectValid(e))
    {
        if (GetEffectTag(e) == "TESLA_CHILL") RemoveEffect(oTarget, e);
        e = GetNextEffect(oTarget);
    }
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, TagEffect(EffectMovementSpeedDecrease(TESLA_CHILL_PERCENT), "TESLA_CHILL"), oTarget, TESLA_CHILL_SECONDS);
}

// The burst stands in front of the target, on the side of the shooter; inside the body it could not be seen.
void TeslaHit(object oShooter, object oTarget, int nKind)
{
    if (!GetIsObjectValid(oTarget)) return;
    AssignCommand(oShooter, TeslaAfterHit(oTarget, nKind));
    vector vTo = GetPosition(oTarget);
    vector vBack = VectorNormalize(GetPosition(oShooter) - vTo);
    float fSize = 1.0;
    switch (GetCreatureSize(oTarget))
    {
        case CREATURE_SIZE_TINY: fSize = 0.4; break;
        case CREATURE_SIZE_SMALL: fSize = 0.6; break;
        case CREATURE_SIZE_LARGE: fSize = 1.6; break;
        case CREATURE_SIZE_HUGE: fSize = 2.5; break;
    }
    vTo += Vector(vBack.x * 0.5 * fSize, vBack.y * 0.5 * fSize, 1.2 * fSize);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(TESLA_VFX_HIT + 2 * nKind), Location(GetArea(oTarget), vTo, VectorToAngle(vBack)));
}

// NWNX_ON_ITEM_DECREMENT_STACKSIZE_BEFORE, the moment the shot leaves. TRUE when oItem was the rifle.
int TeslaOnDecrement(object oItem)
{
    int bRifle = TeslaIsRifle(oItem);
    if (!bRifle && GetBaseItemType(oItem) != TESLA_BASE_CELL) return FALSE;
    NWNX_Events_SkipEvent();   // never use up the rifle, nor cells shot from a crossbow
    if (!bRifle) return TRUE;
    object oShooter = GetItemPossessor(oItem);
    string sShots = GetLocalString(oShooter, TESLA_SHOTS);
    string sShot = GetStringLeft(sShots, 1);
    int nKind = StringToInt(GetSubString(sShots, 1, 1));
    SetLocalString(oShooter, TESLA_SHOTS, GetSubString(sShots, 2, GetStringLength(sShots)));
    if (sShot == "D") return TRUE;
    TeslaTakeCell(oShooter);
    object oTarget = GetLocalObject(oShooter, "TESLA_TARGET");
    ApplyEffectToObject(DURATION_TYPE_INSTANT, TeslaMuzzle(oShooter, nKind), oShooter);
    if (sShot == "H") DelayCommand(GetDistanceBetween(oShooter, oTarget) / TESLA_SHELL_SPEED, TeslaHit(oShooter, oTarget, nKind));
    return TRUE;
}

void TeslaInit()
{
    NWNX_Events_SubscribeEvent("NWNX_ON_ITEM_DECREMENT_STACKSIZE_BEFORE", "tesla_dec");
    NWNX_Damage_SetAttackEventScript("tesla_atk");
}

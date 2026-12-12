// ================================================================
// sys_on_kill.nss  —  Psychometria: imprint zabójstwa na broni
// ================================================================
// Podpięcie: OnCreatureDeath — OBJECT_SELF to ofiara, GetLastKiller() to zabójca.
// Możesz też podpiąć do globalnego OnCreatureDeath w module.

#include "lib_psych_def"

void main()
{
    object oVictim = OBJECT_SELF;
    object oKiller = GetLastKiller();
    if(!GetIsObjectValid(oKiller)) return;

    // Interesuje nas tylko broń trzymana w prawej ręce zabójcy
    object oWeapon = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oKiller);
    if(!GetIsObjectValid(oWeapon))
        oWeapon = GetItemInSlot(INVENTORY_SLOT_CWEAPON_R, oKiller);
    if(!GetIsObjectValid(oWeapon)) return;

    string sUuid   = GetObjectUUID(oWeapon);
    if(sUuid == "") return;

    string sKiller = GetName(oKiller);
    string sVictim = GetName(oVictim);
    string sArea   = GetName(GetArea(oVictim));

    PsychAddKillImprint(sUuid, sKiller, sVictim, sArea);
}

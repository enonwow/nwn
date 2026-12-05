// lib_egw_ev.nss — Ego Weapons: NUI event handler (runs as EGW_EV_SCRIPT)
#include "lib_egw"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();

    if(nToken != NuiFindWindow(oPC, EGW_WINDOW)) return;

    if(sEvent == EVENT_TYPE_CLOSE)
    {
        DeleteLocalInt(oPC, EGW_LVAR_PENDING_SEVER);
        return;
    }

    if(sEvent != EVENT_TYPE_CLICK) return;

    if(sElem == EGW_BTN_CLOSE)
    {
        NuiDestroy(oPC, nToken);
        return;
    }

    if(sElem == EGW_BTN_AWAKEN)
    {
        // Check existing bond first
        json jExisting = EgwGetBondByPC(GetObjectUUID(oPC));
        if(JsonGetType(jExisting) != JSON_TYPE_NULL)
        {
            SendMessageToPC(oPC, "[Mroczna Wola] Masz już pakt. Zerwij go najpierw.");
            return;
        }
        // Weapon must be in right hand
        object oWeapon = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oPC);
        if(!GetIsObjectValid(oWeapon) || GetWeaponRanged(oWeapon))
        {
            oWeapon = GetItemInSlot(INVENTORY_SLOT_LEFTHAND, oPC);
            if(!GetIsObjectValid(oWeapon) || GetWeaponRanged(oWeapon))
            {
                SendMessageToPC(oPC, "[Mroczna Wola] Wyposaż się w broń białą (jednoręczną lub dwuręczną).");
                return;
            }
        }
        EgwAwaken(oPC, oWeapon);
        return;
    }

    if(sElem == EGW_BTN_SACRIFICE)
    {
        EgwSacrificeBood(oPC);
        return;
    }

    if(sElem == EGW_BTN_SEVER)
    {
        int bPending = GetLocalInt(oPC, EGW_LVAR_PENDING_SEVER);
        if(!bPending)
        {
            // First click: warn
            SetLocalInt(oPC, EGW_LVAR_PENDING_SEVER, 1);
            SendMessageToPC(oPC, "[Mroczna Wola] Zerwanie paktu kosztuje 25% HP i usuwa wszystkie bonusy. "
                "Kliknij ponownie, by potwierdzić.");
            return;
        }
        // Second click: confirm
        DeleteLocalInt(oPC, EGW_LVAR_PENDING_SEVER);
        EgwSeverBond(oPC);
        return;
    }
}

// lib_grob_ev.nss — NUI event handler for the Grave Robber system.

#include "lib_grob"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();

    if(nToken != NuiFindWindow(oPC, GROB_WINDOW)) return;

    if(sEvent == EVENT_TYPE_CLOSE)
    {
        // Drop pending loot if window is closed before claiming.
        int nLeftover = GetLocalInt(oPC, GROB_LVAR_LOOT_GOLD);
        if(nLeftover > 0)
        {
            GiveGoldToCreature(oPC, nLeftover);
            SendMessageToPC(oPC, "[Grób] Łup wypadł ze skrzyni — zebrałeś " + IntToString(nLeftover) + " szt. złota.");
        }
        DeleteLocalString(oPC, GROB_LVAR_GRAVE_UUID);
        DeleteLocalInt(oPC,    GROB_LVAR_GRAVE_TIER);
        DeleteLocalString(oPC, GROB_LVAR_EPITAPH);
        DeleteLocalString(oPC, GROB_LVAR_LOOT_DESC);
        DeleteLocalInt(oPC,    GROB_LVAR_LOOT_GOLD);
        return;
    }

    if(sEvent == EVENT_TYPE_CLICK)
    {
        if(sElem == GROB_BTN_CLOSE)
        {
            NuiDestroy(oPC, nToken);
            return;
        }

        if(sElem == GROB_BTN_ROB)
        {
            GrobDoRob(oPC, nToken);
            return;
        }

        if(sElem == GROB_BTN_RESPECT)
        {
            GrobDoRespect(oPC, nToken);
            return;
        }

        if(sElem == GROB_BTN_TAKE)
        {
            GrobDoTakeLoot(oPC, nToken);
            return;
        }

        if(sElem == GROB_BTN_RESEAL)
        {
            GrobDoReseal(oPC, nToken);
            return;
        }

        if(sElem == GROB_BTN_BACK)
        {
            NuiDestroy(oPC, nToken);
            return;
        }
    }
}

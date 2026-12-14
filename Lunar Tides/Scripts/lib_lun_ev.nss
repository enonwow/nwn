// lib_lun_ev.nss — Lunar Tides: NUI event handler (set as event script on LUN_WINDOW)

#include "lib_lun"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    if(nToken != NuiFindWindow(oPC, LUN_WINDOW)) return;

    if(sEvent == EVENT_TYPE_CLOSE)
    {
        DeleteLocalInt(oPC, LUN_LVAR_VIEW);
        return;
    }

    if(sEvent == EVENT_TYPE_CLICK)
    {
        if(sElem == LUN_BTN_CLOSE)
        {
            NuiDestroy(oPC, nToken);
            return;
        }

        if(sElem == LUN_BTN_TAB_NOW)
        {
            NuiSetGroupLayout(oPC, nToken, LUN_GRP_CONTENT, LunBuildCurrentPhaseView(oPC));
            LunFeedCurrentPhase(oPC, nToken);
            SetLocalInt(oPC, LUN_LVAR_VIEW, 0);
            return;
        }

        if(sElem == LUN_BTN_TAB_CAL)
        {
            NuiSetGroupLayout(oPC, nToken, LUN_GRP_CONTENT, LunBuildCalendarView(oPC));
            LunFeedCalendar(oPC, nToken);
            SetLocalInt(oPC, LUN_LVAR_VIEW, 1);
            return;
        }
    }

    // Calendar cell click — show phase description for the clicked day
    if(sEvent == EVENT_TYPE_MOUSEDOWN && sElem == "lun_cal_cell")
    {
        if(nIdx < 0 || nIdx >= 28) return;
        int nClickedDay   = nIdx + 1;
        int nClickedPhase = LunDayToPhase(nClickedDay);
        string sMsg = "Dzień " + IntToString(nClickedDay)
                    + " — " + LunPhaseName(nClickedPhase)
                    + ": " + LunPhaseDesc(nClickedPhase);
        // Show as a floating text — brief non-modal info
        FloatingTextStringOnCreature(
            LunPhaseName(nClickedPhase) + " (dzień " + IntToString(nClickedDay) + ")",
            oPC, FALSE);
        SendMessageToPC(oPC, "[Almanach] " + sMsg);
        return;
    }
}

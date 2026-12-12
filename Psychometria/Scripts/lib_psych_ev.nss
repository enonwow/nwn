// ================================================================
// lib_psych_ev.nss  —  Psychometria: handler zdarzeń NUI
// ================================================================

#include "lib_psych"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    if(nToken != NuiFindWindow(oPC, PSYCH_WIN_MAIN)) return;

    if(sEvent == EVENT_TYPE_CLOSE)
    {
        DeleteLocalJson(oPC, PSYCH_LVAR_VIS_PHASES);
        DeleteLocalInt(oPC,  PSYCH_LVAR_VIS_IDX);
        DeleteLocalInt(oPC,  PSYCH_LVAR_VIS_ROLL);
        DeleteLocalString(oPC, PSYCH_LVAR_VIS_TITLE);
        DeleteLocalInt(oPC,  PSYCH_LVAR_READ_TYPE);
        DeleteLocalInt(oPC,  PSYCH_LVAR_JRN_IDX);
        return;
    }

    if(sEvent == EVENT_TYPE_CLICK)
    {
        // --- Zakładki ---
        if(sElem == PSYCH_BTN_TAB_VISION)
        {
            PsychSetTab(oPC, nToken, PSYCH_TAB_VISION);
            return;
        }
        if(sElem == PSYCH_BTN_TAB_JOURNAL)
        {
            PsychSetTab(oPC, nToken, PSYCH_TAB_JOURNAL);
            return;
        }
        if(sElem == PSYCH_BTN_TAB_INSIGHT)
        {
            PsychSetTab(oPC, nToken, PSYCH_TAB_INSIGHT);
            return;
        }

        // --- Zamknij ---
        if(sElem == PSYCH_BTN_CLOSE)
        {
            NuiDestroy(oPC, nToken);
            return;
        }

        // --- Następna faza wizji ---
        if(sElem == PSYCH_BTN_NEXT_PHASE)
        {
            json jPhases = GetLocalJson(oPC, PSYCH_LVAR_VIS_PHASES);
            int nIdx2    = GetLocalInt(oPC, PSYCH_LVAR_VIS_IDX);
            int nTotal   = JsonGetLength(jPhases);
            if(nIdx2 < nTotal - 1)
            {
                SetLocalInt(oPC, PSYCH_LVAR_VIS_IDX, nIdx2 + 1);
                FeedVisionPanel(oPC, nToken);
            }
            return;
        }

        // --- Odczytaj przedmiot (inicjuje targeting) ---
        if(sElem == PSYCH_BTN_READ_ITEM)
        {
            NuiDestroy(oPC, nToken);
            PsychStartRead(oPC, PSYCH_READ_ITEM);
            return;
        }

        // --- Odczytaj istotę ---
        if(sElem == PSYCH_BTN_READ_CREATURE)
        {
            NuiDestroy(oPC, nToken);
            PsychStartRead(oPC, PSYCH_READ_CREATURE);
            return;
        }

        // --- Odczytaj miejsce ---
        if(sElem == PSYCH_BTN_READ_AREA)
        {
            PsychDoReadArea(oPC);
            return;
        }

        // --- Medytacja ---
        if(sElem == PSYCH_BTN_MEDITATE)
        {
            int nCharges = PsychGetCharges(oPC);
            if(nCharges >= PSYCH_CHARGE_MAX)
            {
                SendMessageToPC(oPC, "[Psychometria] Wgląd jest już pełny.");
                return;
            }

            int nHP = GetCurrentHitPoints(oPC);
            if(nHP <= PSYCH_MED_COST_HP + 5)
            {
                SendMessageToPC(oPC, "[Psychometria] Zbyt słaby, by się skupić. Leczenie jest ważniejsze.");
                return;
            }

            int nNow     = GetTimeSecond() + GetTimeMinute()*60 + GetTimeHour()*3600;
            int nLastMed = GetLocalInt(oPC, PSYCH_LVAR_MED_TIMER);
            if((nNow - nLastMed) < PSYCH_MED_COOLDOWN)
            {
                SendMessageToPC(oPC, "[Psychometria] Umysł nie jest jeszcze gotowy. Poczekaj chwilę.");
                return;
            }

            ApplyEffectToObject(DURATION_TYPE_INSTANT,
                EffectDamage(PSYCH_MED_COST_HP, DAMAGE_TYPE_MAGICAL), oPC);
            PsychRestoreChargesOnRest(oPC, 1);
            SetLocalInt(oPC, PSYCH_LVAR_MED_TIMER, nNow);

            SendMessageToPC(oPC, "[Psychometria] Skupiasz umysł w bólu. Wgląd powraca.");
            FloatingTextStringOnCreature("Wgląd +1", oPC, FALSE);
            FeedInsightPanel(oPC, nToken);
            return;
        }
    }

    // --- Kliknięcie wiersza dziennika ---
    if(sEvent == EVENT_TYPE_MOUSEDOWN && sElem == PSYCH_BTN_JRN_ROW)
    {
        json jLog   = PsychGetVisionLog(oPC);
        int nCount  = JsonGetLength(jLog);
        if(nIdx < 0 || nIdx >= nCount) return;

        SetLocalInt(oPC, PSYCH_LVAR_JRN_IDX, nIdx);
        FeedJournalPanel(oPC, nToken);
        return;
    }
}

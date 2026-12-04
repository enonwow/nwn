// lib_dmt_ev.nss — NUI event handler

#include "lib_dmt"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    // ---- Seek popup ----
    if(nToken == NuiFindWindow(oPC, DMT_WIN_SEEK))
    {
        if(sEvent == EVENT_TYPE_CLICK && sElem == DMT_BTN_SEARCH_GO)
        {
            string sQuery = JsonGetString(NuiGetBind(oPC, nToken, DMT_BIND_SEEK_TXT));
            if(sQuery == "")
            {
                SendMessageToPC(oPC, "[Kronika] Podaj imie do wyszukania.");
                return;
            }
            json jRes = DmtSearchByName(sQuery);
            if(JsonGetLength(jRes) == 0)
            {
                SendMessageToPC(oPC, "[Kronika] Brak wynikow dla: " + sQuery);
                return;
            }
            DmtFeedSeekResults(oPC, nToken, jRes);
            return;
        }

        if(sEvent == EVENT_TYPE_MOUSEDOWN && sElem == DMT_BTN_SEEK_ROW)
        {
            json jRes = GetLocalJson(oPC, DMT_LVAR_SEEK_RES);
            if(nIdx < 0 || nIdx >= JsonGetLength(jRes)) return;
            json jRow = JsonArrayGet(jRes, nIdx);
            int  nId  = JsonGetInt(JsonObjectGet(jRow, "id"));

            NuiDestroy(oPC, nToken);

            int nMainToken = NuiFindWindow(oPC, DMT_WINDOW);
            if(nMainToken)
                DmtSwapToDetailView(oPC, nMainToken, nId);
        }
        return;
    }

    if(nToken != NuiFindWindow(oPC, DMT_WINDOW)) return;

    // ---- Main window close ----
    if(sEvent == EVENT_TYPE_CLOSE)
    {
        DeleteLocalInt (oPC, DMT_LVAR_SEL_ID);
        DeleteLocalInt (oPC, DMT_LVAR_PAGE);
        DeleteLocalJson(oPC, DMT_LVAR_SEEK_RES);
        if(NuiFindWindow(oPC, DMT_WIN_SEEK) != 0)
            NuiDestroy(oPC, NuiFindWindow(oPC, DMT_WIN_SEEK));
        return;
    }

    // ---- Click events ----
    if(sEvent == EVENT_TYPE_CLICK)
    {
        if(sElem == DMT_BTN_CLOSE)
        {
            NuiDestroy(oPC, nToken);
            return;
        }

        if(sElem == DMT_BTN_SEEK)
        {
            DmtCreateSeekPopup(oPC);
            return;
        }

        if(sElem == DMT_BTN_BACK)
        {
            DmtSwapToListView(oPC, nToken);
            return;
        }

        if(sElem == DMT_BTN_PREV)
        {
            int nPage = GetLocalInt(oPC, DMT_LVAR_PAGE);
            if(nPage > 0)
            {
                SetLocalInt(oPC, DMT_LVAR_PAGE, nPage - 1);
                DmtFeedList(oPC, nToken);
            }
            return;
        }

        if(sElem == DMT_BTN_NEXT)
        {
            int nPage   = GetLocalInt(oPC, DMT_LVAR_PAGE);
            int nTotal  = DmtGetTotalCount();
            int nOffset = (nPage + 1) * DMT_PAGE_SIZE;
            if(nOffset < nTotal)
            {
                SetLocalInt(oPC, DMT_LVAR_PAGE, nPage + 1);
                DmtFeedList(oPC, nToken);
            }
            return;
        }

        if(sElem == DMT_BTN_TRANSCRIBE)
        {
            int nId = GetLocalInt(oPC, DMT_LVAR_SEL_ID);
            if(nId <= 0) return;

            json jRec = DmtGetDeathById(nId);
            if(JsonGetType(jRec) == JSON_TYPE_NULL) return;

            string sName   = JsonGetString(JsonObjectGet(jRec, "victim_name"));
            string sKiller = JsonGetString(JsonObjectGet(jRec, "killer_name"));
            string sArea   = JsonGetString(JsonObjectGet(jRec, "area_name"));
            float  fCR     = JsonGetFloat (JsonObjectGet(jRec, "victim_cr"));
            string sWeapon = JsonGetString(JsonObjectGet(jRec, "weapon_name"));
            int    nType   = JsonGetInt   (JsonObjectGet(jRec, "death_type"));
            int    nDay    = JsonGetInt   (JsonObjectGet(jRec, "game_day"));
            int    nMonth  = JsonGetInt   (JsonObjectGet(jRec, "game_month"));
            int    nYear   = JsonGetInt   (JsonObjectGet(jRec, "game_year"));
            int    nHour   = JsonGetInt   (JsonObjectGet(jRec, "game_hour"));

            string sDate   = DmtFormatDate(nDay, nMonth, nYear, nHour);
            string sFlavor = DmtGenerateFlavor(nType, sName, sKiller, fCR, sWeapon);

            string sTranscript =
                "=== ZEZNANIE NR " + IntToString(nId) + " ===\n"
                + "Ofiara:  " + sName + "\n"
                + "Sprawca: " + (sKiller != "" ? sKiller : "Nieznany") + "\n"
                + "Miejsce: " + sArea + "\n"
                + "Czas:    " + sDate + "\n\n"
                + sFlavor + "\n"
                + "=== KONIEC ZEZNANIA ===";

            SendMessageToPC(oPC, sTranscript);
            SendMessageToPC(oPC, "[Kronika] Pieczen krwi pulsuje slabo... zeznanie przepisane.");
            return;
        }
    }

    // ---- Row click (list view) ----
    if(sEvent == EVENT_TYPE_MOUSEDOWN && sElem == DMT_BTN_ROW)
    {
        int  nPage   = GetLocalInt(oPC, DMT_LVAR_PAGE);
        int  nOffset = nPage * DMT_PAGE_SIZE;
        json jRows   = DmtGetRecentDeaths(DMT_PAGE_SIZE, nOffset);
        if(nIdx < 0 || nIdx >= JsonGetLength(jRows)) return;

        json jRow = JsonArrayGet(jRows, nIdx);
        int  nId  = JsonGetInt(JsonObjectGet(jRow, "id"));

        // Highlight selected row before swap so it's visible on return
        SetLocalInt(oPC, DMT_LVAR_SEL_ID, nId);

        DmtSwapToDetailView(oPC, nToken, nId);
    }
}

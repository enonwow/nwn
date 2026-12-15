// lib_crd_ev.nss — Zakrwawione Karty / Demon Cards — NUI event handler

#include "lib_crd"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();
    string sWinId = NuiGetWindowId(oPC, nToken);

    // ----------------------------------------------------------------
    // Main game window
    // ----------------------------------------------------------------

    if(sWinId == CRD_WINDOW)
    {
        if(sEvent == EVENT_TYPE_CLOSE)
        {
            DeleteLocalJson(oPC, CRD_LVAR_STATE);
            return;
        }

        if(sEvent == EVENT_TYPE_MOUSEDOWN)
        {
            // Hand card clicked
            if(GetStringLeft(sElem, GetStringLength(CRD_BTN_PH_PFX)) == CRD_BTN_PH_PFX)
            {
                int nHandIdx = StringToInt(GetStringRight(sElem, GetStringLength(sElem) - GetStringLength(CRD_BTN_PH_PFX)));
                CrdHandClick(oPC, nHandIdx);
                return;
            }

            // Player field slot clicked (play card)
            if(GetStringLeft(sElem, GetStringLength(CRD_BTN_PF_PFX)) == CRD_BTN_PF_PFX)
            {
                int nFieldIdx = StringToInt(GetStringRight(sElem, GetStringLength(sElem) - GetStringLength(CRD_BTN_PF_PFX)));
                CrdFieldClick(oPC, nFieldIdx);
                return;
            }
        }

        if(sEvent == EVENT_TYPE_CLICK)
        {
            if(sElem == CRD_BTN_ENDTURN)
            {
                json jState = GetLocalJson(oPC, CRD_LVAR_STATE);
                if(JsonGetString(JsonObjectGet(jState, "phase")) != "play") return;

                jState = CrdAfterPlayerTurn(oPC, jState);
                SetLocalJson(oPC, CRD_LVAR_STATE, jState);

                string sPhase = JsonGetString(JsonObjectGet(jState, "phase"));
                if(sPhase == "over_win" || sPhase == "over_loss")
                {
                    // Show result in log then let CrdEndGame clean up
                    CrdFeedGameBoard(oPC, nToken, jState);
                    CrdEndGame(oPC, sPhase == "over_win" ? 1 : -1);
                }
                else
                {
                    CrdFeedGameBoard(oPC, nToken, jState);
                }
                return;
            }

            if(sElem == CRD_BTN_CONCEDE)
            {
                json jState = GetLocalJson(oPC, CRD_LVAR_STATE);
                string sPhase = JsonGetString(JsonObjectGet(jState, "phase"));
                if(sPhase == "over_win")
                    CrdEndGame(oPC, 1);
                else if(sPhase == "over_loss")
                    CrdEndGame(oPC, -1);
                else
                    CrdEndGame(oPC, 0);
                return;
            }

            if(sElem == CRD_BTN_COLL)
            {
                CrdOpenCollection(oPC);
                return;
            }

            if(sElem == CRD_BTN_DECK)
            {
                CrdOpenDeckBuilder(oPC);
                return;
            }

            if(sElem == CRD_BTN_CLOSE)
            {
                NuiDestroy(oPC, nToken);
                return;
            }
        }
        return;
    }

    // ----------------------------------------------------------------
    // Collection window
    // ----------------------------------------------------------------

    if(sWinId == CRD_WIN_COLL)
    {
        if(sEvent == EVENT_TYPE_CLOSE)
        {
            DeleteLocalInt(oPC, CRD_LVAR_COLL_SEL);
            return;
        }

        if(sEvent == EVENT_TYPE_MOUSEDOWN && sElem == CRD_BTN_COLL_ROW)
        {
            SetLocalInt(oPC, CRD_LVAR_COLL_SEL, nIdx);
            CrdFeedCollection(oPC, nToken);
            return;
        }

        if(sEvent == EVENT_TYPE_CLICK && sElem == CRD_BTN_COLL_CLOSE)
        {
            NuiDestroy(oPC, nToken);
            return;
        }
        return;
    }

    // ----------------------------------------------------------------
    // Deck builder window
    // ----------------------------------------------------------------

    if(sWinId == CRD_WIN_DECK)
    {
        if(sEvent == EVENT_TYPE_CLOSE)
        {
            DeleteLocalJson(oPC, CRD_LVAR_DECK_DRAFT);
            return;
        }

        if(sEvent == EVENT_TYPE_CLICK)
        {
            // Add button: fills the first empty slot with the card selected in the collection
            if(GetStringLeft(sElem, GetStringLength(CRD_BTN_DS_ADD_PFX)) == CRD_BTN_DS_ADD_PFX)
            {
                int nSlot = StringToInt(GetStringRight(sElem, GetStringLength(sElem) - GetStringLength(CRD_BTN_DS_ADD_PFX)));
                int nSelRow = GetLocalInt(oPC, CRD_LVAR_COLL_SEL);
                json jColl = CrdGetCollection(oPC);
                if(nSelRow < 0 || nSelRow >= JsonGetLength(jColl)) return;
                int nCardId = JsonGetInt(JsonObjectGet(JsonArrayGet(jColl, nSelRow), "card_id"));

                json jDraft = GetLocalJson(oPC, CRD_LVAR_DECK_DRAFT);
                jDraft = JsonArraySet(jDraft, nSlot, JsonInt(nCardId));
                SetLocalJson(oPC, CRD_LVAR_DECK_DRAFT, jDraft);
                CrdFeedDeckBuilder(oPC, nToken);
                return;
            }

            // Remove button: clears slot
            if(GetStringLeft(sElem, GetStringLength(CRD_BTN_DS_REM_PFX)) == CRD_BTN_DS_REM_PFX)
            {
                int nSlot = StringToInt(GetStringRight(sElem, GetStringLength(sElem) - GetStringLength(CRD_BTN_DS_REM_PFX)));
                json jDraft = GetLocalJson(oPC, CRD_LVAR_DECK_DRAFT);
                jDraft = JsonArraySet(jDraft, nSlot, JsonInt(0));
                // Compact: shift all zeros to the end
                json jCompact = JsonArray();
                int i;
                for(i = 0; i < CRD_DECK_SIZE; i++)
                {
                    int nId = JsonGetInt(JsonArrayGet(jDraft, i));
                    if(nId > 0) jCompact = JsonArrayInsert(jCompact, JsonInt(nId));
                }
                while(JsonGetLength(jCompact) < CRD_DECK_SIZE)
                    jCompact = JsonArrayInsert(jCompact, JsonInt(0));
                SetLocalJson(oPC, CRD_LVAR_DECK_DRAFT, jCompact);
                CrdFeedDeckBuilder(oPC, nToken);
                return;
            }

            if(sElem == CRD_BTN_DECK_SAVE)
            {
                json jDraft = GetLocalJson(oPC, CRD_LVAR_DECK_DRAFT);
                // Strip trailing zeros before saving
                json jSave = JsonArray();
                int i;
                for(i = 0; i < CRD_DECK_SIZE; i++)
                {
                    int nId = JsonGetInt(JsonArrayGet(jDraft, i));
                    if(nId > 0) jSave = JsonArrayInsert(jSave, JsonInt(nId));
                }
                CrdSaveDeck(oPC, jSave);
                SendMessageToPC(oPC, "[Zakrwawione Karty] Talia zapisana (" + IntToString(JsonGetLength(jSave)) + " kart).");
                NuiDestroy(oPC, nToken);
                DeleteLocalJson(oPC, CRD_LVAR_DECK_DRAFT);
                return;
            }

            if(sElem == CRD_BTN_DECK_CLOSE)
            {
                NuiDestroy(oPC, nToken);
                DeleteLocalJson(oPC, CRD_LVAR_DECK_DRAFT);
                return;
            }
        }
        return;
    }
}

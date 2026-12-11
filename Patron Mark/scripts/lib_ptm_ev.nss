#include "lib_ptm"

// ----------------------------------------------------------------
// Confirm popup handler
// ----------------------------------------------------------------

void PtmHandleConfirm(object oPC, int nToken, string sElem)
{
    if(sElem != PTM_BTN_CONF_YES && sElem != PTM_BTN_CONF_NO) return;

    int nType = GetLocalInt(oPC, PTM_LVAR_CONFIRM);
    NuiDestroy(oPC, nToken);
    DeleteLocalInt(oPC, PTM_LVAR_CONFIRM);

    if(sElem == PTM_BTN_CONF_NO) return;

    int nMainToken = NuiFindWindow(oPC, PTM_WINDOW);
    if(nMainToken == 0) return;

    if(nType == 1)
    {
        // Advance tier
        json jPledge = PtmGetPledge(oPC);
        if(JsonGetType(jPledge) == JSON_TYPE_NULL) return;
        int nPatron  = JsonGetInt(JsonObjectGet(jPledge, "patron_id"));
        int nTier    = JsonGetInt(JsonObjectGet(jPledge, "tier"));
        PtmPerformRitual(oPC, nPatron, nTier + 1);
    }
    else if(nType == 2)
    {
        // Forsake
        PtmForsake(oPC);
        PtmSwapToGallery(oPC, nMainToken);
    }
}

// ----------------------------------------------------------------
// Gallery: patron row click
// ----------------------------------------------------------------

void PtmHandleGalleryClick(object oPC, int nToken, int nIdx)
{
    int nPatronId = nIdx + 1;
    if(nPatronId < 1 || nPatronId > PTM_PATRON_COUNT) return;

    int nPrev = GetLocalInt(oPC, PTM_LVAR_SEL_PATRON);
    if(nPrev == nPatronId)
    {
        // Second click on the same patron = commit + confirm popup
        string sMsg = "Związać się z " + PtmGetPatronName(nPatronId) +
                      "?\n\nTa decyzja jest nieodwracalna bez wyrzeczenia i kary.";
        SetLocalInt(oPC, PTM_LVAR_SEL_PATRON, nPatronId);
        // Temporarily upsert at tier 0 so we know who was selected for the ritual
        // The actual upsert to tier 1 happens inside PtmPerformRitual.
        // Store selected patron for confirm handler.
        SetLocalInt(oPC, "PTM_CONFIRM_PATRON", nPatronId);
        PtmOpenConfirm(oPC, 1, sMsg);
        return;
    }

    // First click: highlight and show lore in a floating text
    SetLocalInt(oPC, PTM_LVAR_SEL_PATRON, nPatronId);
    PtmFeedGallery(oPC, nToken);
    SendMessageToPC(oPC, "[Piętno] " + PtmGetPatronName(nPatronId) + " — " +
                   PtmGetPatronFlavor(nPatronId));
    SendMessageToPC(oPC, "[Piętno] " + PtmGetPatronProhibition(nPatronId));
    SendMessageToPC(oPC, "[Piętno] Kliknij ponownie, aby przystąpić do rytuału zaprzysiężenia.");
}

// ----------------------------------------------------------------
// Confirm after gallery selection resolves to PtmPerformRitual
// We override the confirm handler slightly for the gallery case.
// ----------------------------------------------------------------

void PtmHandleConfirmGallery(object oPC)
{
    int nPatronId = GetLocalInt(oPC, "PTM_CONFIRM_PATRON");
    DeleteLocalInt(oPC, "PTM_CONFIRM_PATRON");
    DeleteLocalInt(oPC, PTM_LVAR_SEL_PATRON);

    if(nPatronId < 1 || nPatronId > PTM_PATRON_COUNT) return;

    // Check ritual requirements before inserting row
    int nMaxHp  = GetMaxHitPoints(oPC);
    int nCurHp  = GetCurrentHitPoints(oPC);
    float fHpPct = IntToFloat(nCurHp) / IntToFloat(nMaxHp);

    if(GetGold(oPC) < PTM_RITUAL_T1_GOLD)
    {
        SendMessageToPC(oPC, "[Piętno] Wymagane: " + IntToString(PTM_RITUAL_T1_GOLD) + " sz.");
        return;
    }
    if(PtmCountPotions(oPC) < PTM_RITUAL_T1_POTIONS)
    {
        SendMessageToPC(oPC, "[Piętno] Wymagane: " + IntToString(PTM_RITUAL_T1_POTIONS) +
                             " mikstury leczące.");
        return;
    }
    if(fHpPct > PTM_RITUAL_T1_HP_PCT)
    {
        SendMessageToPC(oPC, "[Piętno] Musisz mieć mniej niż 50% HP.");
        return;
    }

    // Upsert at tier 1 (insert sets ritual_time = now for future advancement checks)
    AssignCommand(oPC, TakeGoldFromCreature(PTM_RITUAL_T1_GOLD, oPC, TRUE));
    PtmDestroyPotions(oPC, PTM_RITUAL_T1_POTIONS);
    PtmUpsertPledge(oPC, nPatronId, PTM_TIER_INITIATE);

    PtmStripEffects(oPC);
    PtmApplyTierEffects(oPC, nPatronId, PTM_TIER_INITIATE);

    string sMsg = "Pieczęć " + PtmGetPatronName(nPatronId) +
                  " wypalona w krwi. Jesteś teraz Zaprzysiężony/a.";
    FloatingTextStringOnCreature(sMsg, oPC, FALSE);
    SendMessageToPC(oPC, "[Piętno] " + sMsg);

    int nMainToken = NuiFindWindow(oPC, PTM_WINDOW);
    if(nMainToken != 0)
        PtmSwapToDetail(oPC, nMainToken);
}

// ----------------------------------------------------------------
// Main NUI event handler
// ----------------------------------------------------------------

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    // ---- Confirm popup ----
    if(nToken == NuiFindWindow(oPC, PTM_WIN_CONFIRM))
    {
        if(sEvent != EVENT_TYPE_CLICK) return;

        int nType = GetLocalInt(oPC, PTM_LVAR_CONFIRM);
        NuiDestroy(oPC, nToken);
        DeleteLocalInt(oPC, PTM_LVAR_CONFIRM);

        if(sElem != PTM_BTN_CONF_YES) return;

        int nMainToken = NuiFindWindow(oPC, PTM_WINDOW);

        if(nType == 1)
        {
            // Check if this was a gallery-initiated pledge (PTM_CONFIRM_PATRON set)
            int nGalleryPatron = GetLocalInt(oPC, "PTM_CONFIRM_PATRON");
            if(nGalleryPatron > 0)
            {
                PtmHandleConfirmGallery(oPC);
                return;
            }
            // Otherwise advance tier
            json jPledge = PtmGetPledge(oPC);
            if(JsonGetType(jPledge) == JSON_TYPE_NULL) return;
            int nPatron = JsonGetInt(JsonObjectGet(jPledge, "patron_id"));
            int nTier   = JsonGetInt(JsonObjectGet(jPledge, "tier"));
            PtmPerformRitual(oPC, nPatron, nTier + 1);
        }
        else if(nType == 2)
        {
            PtmForsake(oPC);
            if(nMainToken != 0)
                PtmSwapToGallery(oPC, nMainToken);
        }
        return;
    }

    if(nToken != NuiFindWindow(oPC, PTM_WINDOW)) return;

    // ---- Main window close ----
    if(sEvent == EVENT_TYPE_CLOSE)
    {
        DeleteLocalInt(oPC, PTM_LVAR_SEL_PATRON);
        return;
    }

    if(sEvent != EVENT_TYPE_CLICK && sEvent != EVENT_TYPE_MOUSEDOWN) return;

    // ---- Close button ----
    if(sElem == PTM_BTN_CLOSE)
    {
        NuiDestroy(oPC, nToken);
        return;
    }

    // ---- Gallery: patron row click ----
    if(sEvent == EVENT_TYPE_MOUSEDOWN && sElem == PTM_BTN_ROW)
    {
        // Only visible when no pledge exists
        if(JsonGetType(PtmGetPledge(oPC)) != JSON_TYPE_NULL) return;
        PtmHandleGalleryClick(oPC, nToken, nIdx);
        return;
    }

    // ---- Detail: advance tier ----
    if(sEvent == EVENT_TYPE_CLICK && sElem == PTM_BTN_ADVANCE)
    {
        json jPledge = PtmGetPledge(oPC);
        if(JsonGetType(jPledge) == JSON_TYPE_NULL) return;

        int nPatron = JsonGetInt(JsonObjectGet(jPledge, "patron_id"));
        int nTier   = JsonGetInt(JsonObjectGet(jPledge, "tier"));
        int nNext   = nTier + 1;

        if(nNext > PTM_TIER_DEVOTED)
        {
            SendMessageToPC(oPC, "[Piętno] Osiągnąłeś/aś najwyższy stopień.");
            return;
        }

        string sReady = PtmRitualReadyMsg(oPC, nNext);
        if(sReady != "")
        {
            SendMessageToPC(oPC, "[Piętno] " + sReady);
            return;
        }

        string sCost;
        if(nNext == PTM_TIER_MARKED)
            sCost = IntToString(PTM_RITUAL_T2_GOLD) + " sz oraz " +
                    IntToString(PTM_RITUAL_T2_XP_DRAIN) + " PD";
        else
            sCost = IntToString(PTM_RITUAL_T3_GOLD) + " sz oraz " +
                    IntToString(PTM_RITUAL_T3_XP_DRAIN) + " PD";

        string sMsg = "Zapłacić " + sCost + " i przejść rytuał → " +
                      PtmGetTierName(nNext) + "?";
        PtmOpenConfirm(oPC, 1, sMsg);
        return;
    }

    // ---- Detail: forsake patron ----
    if(sEvent == EVENT_TYPE_CLICK && sElem == PTM_BTN_FORSAKE)
    {
        json jPledge = PtmGetPledge(oPC);
        if(JsonGetType(jPledge) == JSON_TYPE_NULL) return;

        int nPatron = JsonGetInt(JsonObjectGet(jPledge, "patron_id"));
        int nTier   = JsonGetInt(JsonObjectGet(jPledge, "tier"));
        string sPenalty = "";
        if(nTier >= PTM_TIER_MARKED)
        {
            int nDrain = (nTier == PTM_TIER_DEVOTED) ? 3000 : 1000;
            sPenalty = "\n\nKARA: utrata " + IntToString(nDrain) + " PD.";
        }
        string sMsg = "Wyrzec się " + PtmGetPatronName(nPatron) +
                      " i utracić wszystkie efekty?" + sPenalty;
        PtmOpenConfirm(oPC, 2, sMsg);
        return;
    }
}

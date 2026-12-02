// Marrow & Fang — NUI event handler

#include "lib_mf"

void MfHandleHarvestClick(object oPC, int nToken, int nIdx)
{
    object oCorpse = GetLocalObject(oPC, MF_LVAR_CORPSE_OBJ);
    if(!GetIsObjectValid(oCorpse))
    {
        SendMessageToPC(oPC, "[Szpik i Kieł] Truchło zniknęło.");
        NuiDestroy(oPC, nToken);
        return;
    }

    int nRacialType = GetLocalInt(oCorpse, MF_VAR_RACIAL_TYPE);
    int nCR         = GetLocalInt(oCorpse, MF_VAR_CR);
    json jParts     = MfGetPartsForRace(nRacialType, nCR);

    if(nIdx < 0 || nIdx >= JsonGetLength(jParts)) return;

    SetLocalInt(oPC, MF_LVAR_SEL_PART_IDX, nIdx);
    MfFeedHarvestParts(oPC, nToken, oCorpse);
    NuiSetBind(oPC, nToken, MF_BIND_HARV_BTN_ENA, JsonBool(TRUE));
}

void MfHandleHarvestAction(object oPC, int nToken)
{
    object oCorpse = GetLocalObject(oPC, MF_LVAR_CORPSE_OBJ);
    if(!GetIsObjectValid(oCorpse))
    {
        SendMessageToPC(oPC, "[Szpik i Kieł] Truchło zniknęło.");
        NuiDestroy(oPC, nToken);
        return;
    }

    int nIdx        = GetLocalInt(oPC, MF_LVAR_SEL_PART_IDX);
    int nRacialType = GetLocalInt(oCorpse, MF_VAR_RACIAL_TYPE);
    int nCR         = GetLocalInt(oCorpse, MF_VAR_CR);
    json jParts     = MfGetPartsForRace(nRacialType, nCR);

    if(nIdx < 0 || nIdx >= JsonGetLength(jParts))
    {
        NuiSetBind(oPC, nToken, MF_BIND_HARV_RESULT, JsonString("Zaznacz część, by zebrać."));
        return;
    }

    int nPartType = JsonGetInt(JsonArrayGet(jParts, nIdx));

    // Check if already harvested
    json jHarvested = GetLocalJson(oCorpse, MF_VAR_HARVESTED);
    if(JsonGetType(jHarvested) != JSON_TYPE_ARRAY) jHarvested = JsonArray();
    int j;
    for(j = 0; j < JsonGetLength(jHarvested); j++)
    {
        if(JsonGetInt(JsonArrayGet(jHarvested, j)) == nPartType)
        {
            NuiSetBind(oPC, nToken, MF_BIND_HARV_RESULT, JsonString("Ta część już została zebrana."));
            return;
        }
    }

    int nQuality = MfAttemptHarvest(oPC, nPartType, nCR);
    string sResult;

    if(nQuality == 0)
    {
        int nDC   = MfGetHarvestDC(nPartType, nCR);
        int nSkill = GetSkillRank(SKILL_SURVIVAL, oPC, FALSE);
        sResult = "Niepowodzenie! (Przeżycie " + IntToString(nSkill) + " vs DC " + IntToString(nDC) + ")";
        FloatingTextStringOnCreature("Zbieranie nie powiodło się!", oPC, FALSE);
    }
    else
    {
        string sQualName = (nQuality == 3 ? "wyborne" : (nQuality == 1 ? "marnej jakości" : "normalne"));
        sResult = "Zebrano: " + MfPartName(nPartType) + " [" + sQualName + "]!";
        MfAddPart(oPC, nPartType, nQuality, 1);
        FloatingTextStringOnCreature("Zebrano " + MfPartName(nPartType) + ".", oPC, FALSE);

        // Mark as harvested on corpse
        jHarvested = JsonArrayInsert(jHarvested, JsonInt(nPartType));
        SetLocalJson(oCorpse, MF_VAR_HARVESTED, jHarvested);
    }

    NuiSetBind(oPC, nToken, MF_BIND_HARV_RESULT, JsonString(sResult));
    SetLocalInt(oPC, MF_LVAR_SEL_PART_IDX, -1);
    MfFeedHarvestParts(oPC, nToken, oCorpse);
    NuiSetBind(oPC, nToken, MF_BIND_HARV_BTN_ENA, JsonBool(FALSE));
}

void MfHandleRecipeClick(object oPC, int nToken, int nIdx)
{
    // Recipe index is 0-based, recipe ID is 1-based
    int nRecipeId = nIdx + 1;
    if(nRecipeId < 1 || nRecipeId > MF_RECIPE_MAX) return;

    SetLocalInt(oPC, MF_LVAR_SEL_RCP_ID, nRecipeId);
    MfFeedRecipeDetail(oPC, nToken, nRecipeId);
    MfFeedWorkshopRecipes(oPC, nToken);
}

void MfHandleCraft(object oPC, int nToken)
{
    int nRecipeId = GetLocalInt(oPC, MF_LVAR_SEL_RCP_ID);
    if(nRecipeId < 1 || nRecipeId > MF_RECIPE_MAX)
    {
        NuiSetBind(oPC, nToken, MF_BIND_WS_MSG, JsonString("Wybierz najpierw recepturę."));
        return;
    }
    MfExecuteCraft(oPC, nToken, nRecipeId);
}

// ----------------------------------------------------------------
// Main NUI event dispatcher
// ----------------------------------------------------------------

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();
    string sWinId = NuiGetWindowId(oPC, nToken);

    if(sEvent == NUI_EVENT_CLOSE)
    {
        if(sWinId == MF_WIN_HARVEST)
        {
            SetLocalInt(oPC, MF_LVAR_SEL_PART_IDX, -1);
        }
        return;
    }

    if(sEvent != NUI_EVENT_CLICK) return;

    // -- Harvest window events --
    if(sWinId == MF_WIN_HARVEST)
    {
        if(sElem == MF_BTN_CLOSE)
        {
            NuiDestroy(oPC, nToken);
        }
        else if(sElem == MF_BTN_HARVEST_ROW)
        {
            MfHandleHarvestClick(oPC, nToken, nIdx);
        }
        else if(sElem == MF_BTN_HARVEST)
        {
            MfHandleHarvestAction(oPC, nToken);
        }
        return;
    }

    // -- Workshop window events --
    if(sWinId == MF_WIN_WORKSHOP)
    {
        if(sElem == MF_BTN_CLOSE)
        {
            NuiDestroy(oPC, nToken);
        }
        else if(sElem == MF_BTN_WS_RCP_ROW)
        {
            MfHandleRecipeClick(oPC, nToken, nIdx);
        }
        else if(sElem == MF_BTN_CRAFT)
        {
            MfHandleCraft(oPC, nToken);
        }
    }
}

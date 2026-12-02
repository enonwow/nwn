// Marrow & Fang — core logic, NUI builder (harvest window + workshop window)

#include "sql_mf"

void MfOpenHarvestWindow(object oPC, object oCorpse);
void MfOpenWorkshopWindow(object oPC);
void MfFeedHarvestParts(object oPC, int nToken, object oCorpse);
void MfFeedWorkshopParts(object oPC, int nToken);
void MfFeedWorkshopRecipes(object oPC, int nToken);
void MfFeedRecipeDetail(object oPC, int nToken, int nRecipeId);
int  MfGetHarvestDC(int nPartType, int nCR);
int  MfAttemptHarvest(object oPC, int nPartType, int nCR);
int  MfCanCraftRecipe(object oPC, int nRecipeId);
void MfExecuteCraft(object oPC, int nToken, int nRecipeId);

// ----------------------------------------------------------------
// Part set for racial type — returns JsonArray of part IDs
// ----------------------------------------------------------------

json MfGetPartsForRace(int nRacialType, int nCR)
{
    json jParts = JsonArray();
    switch(nRacialType)
    {
        case RACIAL_TYPE_BEAST:
        case RACIAL_TYPE_ANIMAL:
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_PELT));
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_TEETH));
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_MARROW));
            break;
        case RACIAL_TYPE_UNDEAD:
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_GRAVE_DUST));
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_CURSED_BONE));
            if(nCR >= 6)
                jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_SOUL_SHARD));
            break;
        case RACIAL_TYPE_MAGICAL_BEAST:
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_MANA_GLAND));
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_EXOTIC_SCALE));
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_MYSTICAL_EYE));
            break;
        case RACIAL_TYPE_DRAGON:
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_DRAGON_SCALE));
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_DRAGON_CLAW));
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_DRAGON_BLOOD));
            break;
        case RACIAL_TYPE_ELEMENTAL:
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_ELEMENTAL_CORE));
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_ELEM_ESSENCE));
            break;
        case RACIAL_TYPE_OUTSIDER:
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_INFERNAL_ICHOR));
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_DEMON_HUSK));
            break;
        case RACIAL_TYPE_ABERRATION:
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_ABERRANT_TISSUE));
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_WRITHING_TENDRIL));
            break;
        case RACIAL_TYPE_FEY:
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_FEY_DUST));
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_GOSSAMER_WING));
            break;
        default:
            // Humanoids and constructs yield scraps
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_TEETH));
            jParts = JsonArrayInsert(jParts, JsonInt(MF_PART_MARROW));
            break;
    }
    return jParts;
}

// ----------------------------------------------------------------
// DC to harvest a part, based on its rarity and CR
// ----------------------------------------------------------------

int MfGetHarvestDC(int nPartType, int nCR)
{
    int nBase;
    switch(nPartType)
    {
        case MF_PART_PELT:
        case MF_PART_TEETH:
        case MF_PART_GRAVE_DUST:
        case MF_PART_ELEM_ESSENCE:
            nBase = 10; break;
        case MF_PART_MARROW:
        case MF_PART_CURSED_BONE:
        case MF_PART_EXOTIC_SCALE:
        case MF_PART_ELEMENTAL_CORE:
        case MF_PART_DEMON_HUSK:
            nBase = 14; break;
        case MF_PART_SOUL_SHARD:
        case MF_PART_MANA_GLAND:
        case MF_PART_MYSTICAL_EYE:
        case MF_PART_DRAGON_SCALE:
        case MF_PART_DRAGON_CLAW:
        case MF_PART_INFERNAL_ICHOR:
        case MF_PART_ABERRANT_TISSUE:
        case MF_PART_WRITHING_TENDRIL:
        case MF_PART_FEY_DUST:
        case MF_PART_GOSSAMER_WING:
            nBase = 18; break;
        case MF_PART_DRAGON_BLOOD:
            nBase = 22; break;
        default:
            nBase = 12; break;
    }
    return nBase + (nCR / 4);
}

string MfDifficultyLabel(int nDC)
{
    if(nDC <= 12) return "Łatwe";
    if(nDC <= 16) return "Średnie";
    if(nDC <= 20) return "Trudne";
    return "Niezwykle trudne";
}

// ----------------------------------------------------------------
// Skill check: Survival + d20 vs DC; returns quality 0=fail 1-3=success
// ----------------------------------------------------------------

int MfAttemptHarvest(object oPC, int nPartType, int nCR)
{
    int nDC       = MfGetHarvestDC(nPartType, nCR);
    int nSkill    = GetSkillRank(SKILL_SURVIVAL, oPC, FALSE);
    int nRoll     = d20();
    int nTotal    = nRoll + nSkill;

    if(nTotal < nDC)       return 0;  // failure
    if(nTotal >= nDC + 10) return 3;  // fine quality
    if(nTotal >= nDC + 4)  return 2;  // normal quality
    return 1;                          // poor quality
}

// ----------------------------------------------------------------
// Harvest NUI
// ----------------------------------------------------------------

json MfBuildHarvestView(object oPC, object oCorpse)
{
    float fBtnH = GetNuiScaleDimension(oPC, 30.0);
    float fRowH = GetNuiScaleDimension(oPC, 32.0);

    json jTitle = NuiLabel(NuiBind(MF_BIND_HARV_TITLE),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiHeight(jTitle, GetNuiScaleDimension(oPC, 26.0));

    // Part list row template
    json jPartName = NuiLabel(NuiBind(MF_BIND_HARV_PART_NAME),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jPartName = NuiStyleForegroundColor(jPartName, NuiBind(MF_BIND_HARV_PART_COL));

    json jPartDiff = NuiLabel(NuiBind(MF_BIND_HARV_PART_DIFF),
        JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jPartDiff = NuiWidth(jPartDiff, GetNuiScaleDimension(oPC, 130.0));
    jPartDiff = NuiStyleForegroundColor(jPartDiff, NuiBind(MF_BIND_HARV_PART_COL));

    json jRowInner = JsonArray();
    jRowInner = JsonArrayInsert(jRowInner, jPartName);
    jRowInner = JsonArrayInsert(jRowInner, jPartDiff);

    json jCell = NuiGroup(NuiRow(jRowInner), TRUE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, MF_BTN_HARVEST_ROW);
    jCell = NuiEncouraged(jCell, NuiBind(MF_BIND_HARV_PART_ENC));

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    float fListH = GetNuiScaleDimension(oPC, 240.0);
    json jList = NuiList(jTmpl, NuiBind(MF_BIND_HARV_ROWCOUNT), fRowH);
    jList = NuiHeight(jList, fListH);

    // Result message
    json jResult = NuiLabel(NuiBind(MF_BIND_HARV_RESULT),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jResult = NuiHeight(jResult, GetNuiScaleDimension(oPC, 30.0));

    // Harvest + Close buttons
    json jHarvestBtn = NuiButton(JsonString("Przetwórz"));
    jHarvestBtn = NuiId(jHarvestBtn, MF_BTN_HARVEST);
    jHarvestBtn = NuiEnabled(jHarvestBtn, NuiBind(MF_BIND_HARV_BTN_ENA));
    jHarvestBtn = NuiWidth(jHarvestBtn, GetNuiScaleDimension(oPC, 120.0));
    jHarvestBtn = NuiHeight(jHarvestBtn, fBtnH);

    json jCloseBtn = NuiButton(JsonString("Zamknij"));
    jCloseBtn = NuiId(jCloseBtn, MF_BTN_CLOSE);
    jCloseBtn = NuiWidth(jCloseBtn, GetNuiScaleDimension(oPC, 80.0));
    jCloseBtn = NuiHeight(jCloseBtn, fBtnH);

    json jBotRow = JsonArray();
    jBotRow = JsonArrayInsert(jBotRow, jHarvestBtn);
    jBotRow = JsonArrayInsert(jBotRow, NuiSpacer());
    jBotRow = JsonArrayInsert(jBotRow, jCloseBtn);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jTitle);
    jCol = JsonArrayInsert(jCol, jList);
    jCol = JsonArrayInsert(jCol, jResult);
    jCol = JsonArrayInsert(jCol, NuiRow(jBotRow));

    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    float fContentW = GetNuiScaleDimension(oPC, 700.0);
    json jMainRow = JsonArray();
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    jMainRow = JsonArrayInsert(jMainRow, NuiWidth(NuiCol(jCol), fContentW));
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    return NuiRow(jMainRow);
}

void MfOpenHarvestWindow(object oPC, object oCorpse)
{
    if(NuiFindWindow(oPC, MF_WIN_HARVEST) != 0)
    {
        NuiDestroy(oPC, NuiFindWindow(oPC, MF_WIN_HARVEST));
    }

    SetLocalObject(oPC, MF_LVAR_CORPSE_OBJ, oCorpse);
    SetLocalInt(oPC, MF_LVAR_SEL_PART_IDX, -1);

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH)) -
                  GetNuiScaleDimension(oPC, MF_WIN_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) -
                  GetNuiScaleDimension(oPC, MF_WIN_H)) / 2.0;
    json jGeom = NuiRect(fCX, fCY, GetNuiScaleDimension(oPC, MF_WIN_W), GetNuiScaleDimension(oPC, MF_WIN_H));

    json jWin = NuiWindow(
        MfBuildHarvestView(oPC, oCorpse),
        JsonString("Szpik i Kieł — Zbieranie"),
        NuiBind("mf_harv_geom"),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(TRUE),
        JsonBool(TRUE),  JsonBool(FALSE));

    int nToken = NuiCreate(oPC, jWin, MF_WIN_HARVEST, MF_EV_SCRIPT);
    NuiSetBind(oPC, nToken, "mf_harv_geom", jGeom);

    MfFeedHarvestParts(oPC, nToken, oCorpse);
}

void MfFeedHarvestParts(object oPC, int nToken, object oCorpse)
{
    int nRacialType = GetLocalInt(oCorpse, MF_VAR_RACIAL_TYPE);
    int nCR         = GetLocalInt(oCorpse, MF_VAR_CR);
    string sName    = GetName(oCorpse);

    json jParts    = MfGetPartsForRace(nRacialType, nCR);
    json jHarvested= GetLocalJson(oCorpse, MF_VAR_HARVESTED);
    if(JsonGetType(jHarvested) != JSON_TYPE_ARRAY) jHarvested = JsonArray();

    int nCount     = JsonGetLength(jParts);
    json jNames    = JsonArray();
    json jDiffs    = JsonArray();
    json jEncs     = JsonArray();
    json jCols     = JsonArray();
    json jGreen    = NuiColor(100, 220, 100);
    json jGray     = NuiColor(130, 130, 130);
    json jWhite    = NuiColor(255, 255, 255);

    int i;
    for(i = 0; i < nCount; i++)
    {
        int nPartType = JsonGetInt(JsonArrayGet(jParts, i));
        int nDC       = MfGetHarvestDC(nPartType, nCR);
        int bDone     = FALSE;
        int j;
        for(j = 0; j < JsonGetLength(jHarvested); j++)
        {
            if(JsonGetInt(JsonArrayGet(jHarvested, j)) == nPartType) { bDone = TRUE; break; }
        }

        jNames = JsonArrayInsert(jNames, JsonString(MfPartName(nPartType)));
        jDiffs = JsonArrayInsert(jDiffs, JsonString(bDone ? "Zebrano" : MfDifficultyLabel(nDC)));
        jEncs  = JsonArrayInsert(jEncs,  JsonBool(GetLocalInt(oPC, MF_LVAR_SEL_PART_IDX) == i));
        jCols  = JsonArrayInsert(jCols,  bDone ? jGray : jWhite);
    }

    string sTitle = "Truchło: " + sName;
    NuiSetBind(oPC, nToken, MF_BIND_HARV_TITLE,     JsonString(sTitle));
    NuiSetBind(oPC, nToken, MF_BIND_HARV_PART_NAME, jNames);
    NuiSetBind(oPC, nToken, MF_BIND_HARV_PART_DIFF, jDiffs);
    NuiSetBind(oPC, nToken, MF_BIND_HARV_PART_ENC,  jEncs);
    NuiSetBind(oPC, nToken, MF_BIND_HARV_PART_COL,  jCols);
    NuiSetBind(oPC, nToken, MF_BIND_HARV_ROWCOUNT,  JsonInt(nCount));
    NuiSetBind(oPC, nToken, MF_BIND_HARV_RESULT,    JsonString("Zaznacz część, by zebrać."));
    NuiSetBind(oPC, nToken, MF_BIND_HARV_BTN_ENA,   JsonBool(GetLocalInt(oPC, MF_LVAR_SEL_PART_IDX) >= 0));
}

// ----------------------------------------------------------------
// Workshop NUI
// ----------------------------------------------------------------

json MfBuildWorkshopView(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, 30.0);
    float fRowH  = GetNuiScaleDimension(oPC, 28.0);
    float fListH = GetNuiScaleDimension(oPC, 200.0);
    float fHalfW = GetNuiScaleDimension(oPC, 320.0);

    // -- Parts panel (left) --
    json jPartNameLbl = NuiLabel(NuiBind(MF_BIND_WS_PARTS_NAME),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    json jPartQtyLbl = NuiLabel(NuiBind(MF_BIND_WS_PARTS_QTY),
        JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jPartQtyLbl = NuiWidth(jPartQtyLbl, GetNuiScaleDimension(oPC, 50.0));
    jPartNameLbl = NuiStyleForegroundColor(jPartNameLbl, NuiBind(MF_BIND_WS_PARTS_COL));

    json jPartCell = NuiGroup(NuiRow(JsonArray()), TRUE, NUI_SCROLLBARS_NONE);
    {
        json jInner = JsonArray();
        jInner = JsonArrayInsert(jInner, jPartNameLbl);
        jInner = JsonArrayInsert(jInner, jPartQtyLbl);
        jPartCell = NuiGroup(NuiRow(jInner), TRUE, NUI_SCROLLBARS_NONE);
    }
    jPartCell = NuiId(jPartCell, MF_BTN_WS_PART_ROW);
    jPartCell = NuiEncouraged(jPartCell, NuiBind(MF_BIND_WS_PARTS_ENC));

    json jPartTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jPartCell, 0.0, TRUE));
    json jPartList = NuiList(jPartTmpl, NuiBind(MF_BIND_WS_PARTS_CNT), fRowH);
    jPartList = NuiHeight(jPartList, fListH);

    json jPartHeader = NuiLabel(JsonString("Twoje składniki"),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jPartHeader = NuiHeight(jPartHeader, GetNuiScaleDimension(oPC, 24.0));

    json jLeftCol = JsonArray();
    jLeftCol = JsonArrayInsert(jLeftCol, jPartHeader);
    jLeftCol = JsonArrayInsert(jLeftCol, jPartList);

    // -- Recipe panel (right) --
    json jRcpNameLbl = NuiLabel(NuiBind(MF_BIND_WS_RCP_NAME),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jRcpNameLbl = NuiStyleForegroundColor(jRcpNameLbl, NuiBind(MF_BIND_WS_RCP_COL));

    json jRcpCell = NuiGroup(NuiRow(JsonArrayInsert(JsonArray(), jRcpNameLbl)), TRUE, NUI_SCROLLBARS_NONE);
    jRcpCell = NuiId(jRcpCell, MF_BTN_WS_RCP_ROW);
    jRcpCell = NuiEncouraged(jRcpCell, NuiBind(MF_BIND_WS_RCP_ENC));

    json jRcpTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jRcpCell, 0.0, TRUE));
    json jRcpList = NuiList(jRcpTmpl, NuiBind(MF_BIND_WS_RCP_CNT), fRowH);
    jRcpList = NuiHeight(jRcpList, fListH);

    json jRcpHeader = NuiLabel(JsonString("Receptury"),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jRcpHeader = NuiHeight(jRcpHeader, GetNuiScaleDimension(oPC, 24.0));

    json jRightCol = JsonArray();
    jRightCol = JsonArrayInsert(jRightCol, jRcpHeader);
    jRightCol = JsonArrayInsert(jRightCol, jRcpList);

    // -- Detail + craft row (bottom) --
    json jDetailLbl = NuiText(NuiBind(MF_BIND_WS_DETAIL), FALSE);
    jDetailLbl = NuiHeight(jDetailLbl, GetNuiScaleDimension(oPC, 100.0));

    json jMsgLbl = NuiLabel(NuiBind(MF_BIND_WS_MSG),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jMsgLbl = NuiHeight(jMsgLbl, GetNuiScaleDimension(oPC, 24.0));

    json jCraftBtn = NuiButton(JsonString("Wytworz"));
    jCraftBtn = NuiId(jCraftBtn, MF_BTN_CRAFT);
    jCraftBtn = NuiEnabled(jCraftBtn, NuiBind(MF_BIND_WS_CRAFT_ENA));
    jCraftBtn = NuiWidth(jCraftBtn, GetNuiScaleDimension(oPC, 100.0));
    jCraftBtn = NuiHeight(jCraftBtn, fBtnH);

    json jCloseBtn = NuiButton(JsonString("Zamknij"));
    jCloseBtn = NuiId(jCloseBtn, MF_BTN_CLOSE);
    jCloseBtn = NuiWidth(jCloseBtn, GetNuiScaleDimension(oPC, 80.0));
    jCloseBtn = NuiHeight(jCloseBtn, fBtnH);

    json jBotBtnRow = JsonArray();
    jBotBtnRow = JsonArrayInsert(jBotBtnRow, jCraftBtn);
    jBotBtnRow = JsonArrayInsert(jBotBtnRow, NuiSpacer());
    jBotBtnRow = JsonArrayInsert(jBotBtnRow, jCloseBtn);

    // -- Two-column top row --
    json jTopRow = JsonArray();
    jTopRow = JsonArrayInsert(jTopRow, NuiWidth(NuiCol(jLeftCol),  fHalfW));
    jTopRow = JsonArrayInsert(jTopRow, NuiWidth(NuiCol(jRightCol), fHalfW));

    json jRoot = JsonArray();
    jRoot = JsonArrayInsert(jRoot, NuiRow(jTopRow));
    jRoot = JsonArrayInsert(jRoot, jDetailLbl);
    jRoot = JsonArrayInsert(jRoot, jMsgLbl);
    jRoot = JsonArrayInsert(jRoot, NuiRow(jBotBtnRow));

    return NuiCol(jRoot);
}

void MfOpenWorkshopWindow(object oPC)
{
    if(NuiFindWindow(oPC, MF_WIN_WORKSHOP) != 0)
    {
        MfFeedWorkshopParts(oPC, NuiFindWindow(oPC, MF_WIN_WORKSHOP));
        MfFeedWorkshopRecipes(oPC, NuiFindWindow(oPC, MF_WIN_WORKSHOP));
        return;
    }

    SetLocalInt(oPC, MF_LVAR_SEL_RCP_ID, 0);

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH)) -
                  GetNuiScaleDimension(oPC, MF_WIN_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) -
                  GetNuiScaleDimension(oPC, MF_WIN_H)) / 2.0;
    json jGeom = NuiRect(fCX, fCY, GetNuiScaleDimension(oPC, MF_WIN_W), GetNuiScaleDimension(oPC, MF_WIN_H));

    json jWin = NuiWindow(
        MfBuildWorkshopView(oPC),
        JsonString("Szpik i Kieł — Stół Rzeźnika"),
        NuiBind("mf_ws_geom"),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(TRUE),
        JsonBool(TRUE),  JsonBool(FALSE));

    int nToken = NuiCreate(oPC, jWin, MF_WIN_WORKSHOP, MF_EV_SCRIPT);
    NuiSetBind(oPC, nToken, "mf_ws_geom", jGeom);

    MfFeedWorkshopParts(oPC, nToken);
    MfFeedWorkshopRecipes(oPC, nToken);
    NuiSetBind(oPC, nToken, MF_BIND_WS_DETAIL,    JsonString("Zaznacz recepturę, by zobaczyć szczegóły."));
    NuiSetBind(oPC, nToken, MF_BIND_WS_MSG,       JsonString(""));
    NuiSetBind(oPC, nToken, MF_BIND_WS_CRAFT_ENA, JsonBool(FALSE));
}

void MfFeedWorkshopParts(object oPC, int nToken)
{
    json jParts = MfGetParts(oPC);
    int  nCount = JsonGetLength(jParts);
    json jNames = JsonArray();
    json jQtys  = JsonArray();
    json jCols  = JsonArray();
    json jEncs  = JsonArray();
    json jWhite = NuiColor(255, 255, 255);

    int i;
    for(i = 0; i < nCount; i++)
    {
        json jRow    = JsonArrayGet(jParts, i);
        int nPart    = JsonGetInt(JsonObjectGet(jRow, "part_type"));
        int nQty     = JsonGetInt(JsonObjectGet(jRow, "quantity"));
        int nQuality = JsonGetInt(JsonObjectGet(jRow, "quality"));
        string sQ    = (nQuality == 3 ? " [Wyborne]" : (nQuality == 1 ? " [Marnej jakości]" : ""));

        jNames = JsonArrayInsert(jNames, JsonString(MfPartName(nPart) + sQ));
        jQtys  = JsonArrayInsert(jQtys,  JsonString("x" + IntToString(nQty)));
        jCols  = JsonArrayInsert(jCols,  jWhite);
        jEncs  = JsonArrayInsert(jEncs,  JsonBool(FALSE));
    }

    NuiSetBind(oPC, nToken, MF_BIND_WS_PARTS_NAME, jNames);
    NuiSetBind(oPC, nToken, MF_BIND_WS_PARTS_QTY,  jQtys);
    NuiSetBind(oPC, nToken, MF_BIND_WS_PARTS_COL,  jCols);
    NuiSetBind(oPC, nToken, MF_BIND_WS_PARTS_ENC,  jEncs);
    NuiSetBind(oPC, nToken, MF_BIND_WS_PARTS_CNT,  JsonInt(nCount));
}

// ----------------------------------------------------------------
// Recipe requirement check
// ----------------------------------------------------------------

// Returns TRUE if player has enough parts for recipe
int MfCanCraftRecipe(object oPC, int nRecipeId)
{
    switch(nRecipeId)
    {
        case MF_RECIPE_FUR_LINING:
            return (MfGetPartCount(oPC, MF_PART_PELT) >= 2 &&
                    MfGetPartCount(oPC, MF_PART_TEETH) >= 1);
        case MF_RECIPE_SCALE_CLOAK:
            return (MfGetPartCount(oPC, MF_PART_DRAGON_SCALE) >= 3);
        case MF_RECIPE_BONE_TOTEM:
            return (MfGetPartCount(oPC, MF_PART_CURSED_BONE) >= 2 &&
                    MfGetPartCount(oPC, MF_PART_SOUL_SHARD)  >= 1);
        case MF_RECIPE_ARCANE_CAT:
            return (MfGetPartCount(oPC, MF_PART_MANA_GLAND) >= 2);
        case MF_RECIPE_DFIRE_SALVE:
            return (MfGetPartCount(oPC, MF_PART_DRAGON_BLOOD) >= 1 &&
                    MfGetPartCount(oPC, MF_PART_MARROW)       >= 2);
        case MF_RECIPE_BRAND_GEH:
            return (MfGetPartCount(oPC, MF_PART_INFERNAL_ICHOR) >= 2 &&
                    MfGetPartCount(oPC, MF_PART_DEMON_HUSK)     >= 1);
        case MF_RECIPE_ELEM_FOCUS:
            return (MfGetPartCount(oPC, MF_PART_ELEMENTAL_CORE) >= 3);
        case MF_RECIPE_MUT_SERUM:
            return (MfGetPartCount(oPC, MF_PART_ABERRANT_TISSUE)  >= 1 &&
                    MfGetPartCount(oPC, MF_PART_WRITHING_TENDRIL) >= 1);
        case MF_RECIPE_BLIND_PWDR:
            return (MfGetPartCount(oPC, MF_PART_GRAVE_DUST) >= 2 &&
                    MfGetPartCount(oPC, MF_PART_TEETH)       >= 1);
        case MF_RECIPE_GLAMOUR_VEIL:
            return (MfGetPartCount(oPC, MF_PART_FEY_DUST)      >= 2 &&
                    MfGetPartCount(oPC, MF_PART_GOSSAMER_WING)  >= 1);
    }
    return FALSE;
}

string MfGetRecipeRequirements(int nRecipeId)
{
    switch(nRecipeId)
    {
        case MF_RECIPE_FUR_LINING:
            return "Skóra bestii x2 + Kły i zęby x1\n→ Podszewka ze skóry\nDodaje +1 do pancerza naturalnego.";
        case MF_RECIPE_SCALE_CLOAK:
            return "Smocza łuska x3\n→ Płaszcz z łusek\nOdporność na ogień 5.";
        case MF_RECIPE_BONE_TOTEM:
            return "Przeklęta kość x2 + Drzazga duszy x1\n→ Totem z kości\n+2 do odpędzania nieumarłych.";
        case MF_RECIPE_ARCANE_CAT:
            return "Żelazo many x2\n→ Katalizator arkaniczny\n+1 do DC zaklęć przez 24 godz.";
        case MF_RECIPE_DFIRE_SALVE:
            return "Smocza krew x1 + Kość i szpik x2\n→ Maść smoczyc ognia\nUmożliwia 1x/odpoczynek tarczę ognia.";
        case MF_RECIPE_BRAND_GEH:
            return "Piekielny jad x2 + Demoniczna powłoka x1\n→ Piętno Gehenny\n+2 do ataku, -2 do rzutów obronnych.";
        case MF_RECIPE_ELEM_FOCUS:
            return "Jądro żywiołu x3\n→ Kamień skupienia żywiołu\n+1d4 obrażeń żywiołowych.";
        case MF_RECIPE_MUT_SERUM:
            return "Aberracyjna tkanka x1 + Wijący się czułek x1\n→ Serum mutacji\nLosowy efekt na 1 godz.";
        case MF_RECIPE_BLIND_PWDR:
            return "Proch grobowy x2 + Kły i zęby x1\n→ Proszek oślepiający\nMiotany przedmiot: oślepia cel.";
        case MF_RECIPE_GLAMOUR_VEIL:
            return "Pył wróżki x2 + Przejrzyste skrzydło x1\n→ Zasłona złudzenia\n20% ukrycia na 1 min.";
    }
    return "Nieznana receptura.";
}

void MfFeedWorkshopRecipes(object oPC, int nToken)
{
    json jNames = JsonArray();
    json jEncs  = JsonArray();
    json jCols  = JsonArray();
    int  nSelId = GetLocalInt(oPC, MF_LVAR_SEL_RCP_ID);
    json jGreen = NuiColor(80, 200, 80);
    json jGray  = NuiColor(150, 150, 150);

    int i;
    for(i = 1; i <= MF_RECIPE_MAX; i++)
    {
        int bCan = MfCanCraftRecipe(oPC, i);
        jNames = JsonArrayInsert(jNames, JsonString(MfRecipeName(i)));
        jEncs  = JsonArrayInsert(jEncs,  JsonBool(nSelId == i));
        jCols  = JsonArrayInsert(jCols,  bCan ? jGreen : jGray);
    }

    NuiSetBind(oPC, nToken, MF_BIND_WS_RCP_NAME, jNames);
    NuiSetBind(oPC, nToken, MF_BIND_WS_RCP_ENC,  jEncs);
    NuiSetBind(oPC, nToken, MF_BIND_WS_RCP_COL,  jCols);
    NuiSetBind(oPC, nToken, MF_BIND_WS_RCP_CNT,  JsonInt(MF_RECIPE_MAX));
}

void MfFeedRecipeDetail(object oPC, int nToken, int nRecipeId)
{
    int bCan = MfCanCraftRecipe(oPC, nRecipeId);
    NuiSetBind(oPC, nToken, MF_BIND_WS_DETAIL,    JsonString(MfGetRecipeRequirements(nRecipeId)));
    NuiSetBind(oPC, nToken, MF_BIND_WS_CRAFT_ENA, JsonBool(bCan));
    NuiSetBind(oPC, nToken, MF_BIND_WS_MSG,
        JsonString(bCan ? "Masz wystarczające składniki." : "Brakuje składników."));
}

// ----------------------------------------------------------------
// Craft execution — consume parts, spawn item
// ----------------------------------------------------------------

void MfExecuteCraft(object oPC, int nToken, int nRecipeId)
{
    if(!MfCanCraftRecipe(oPC, nRecipeId))
    {
        NuiSetBind(oPC, nToken, MF_BIND_WS_MSG, JsonString("Niewystarczające składniki."));
        return;
    }

    // Consume parts
    switch(nRecipeId)
    {
        case MF_RECIPE_FUR_LINING:
            MfConsumePart(oPC, MF_PART_PELT,  2);
            MfConsumePart(oPC, MF_PART_TEETH, 1);
            break;
        case MF_RECIPE_SCALE_CLOAK:
            MfConsumePart(oPC, MF_PART_DRAGON_SCALE, 3);
            break;
        case MF_RECIPE_BONE_TOTEM:
            MfConsumePart(oPC, MF_PART_CURSED_BONE, 2);
            MfConsumePart(oPC, MF_PART_SOUL_SHARD,  1);
            break;
        case MF_RECIPE_ARCANE_CAT:
            MfConsumePart(oPC, MF_PART_MANA_GLAND, 2);
            break;
        case MF_RECIPE_DFIRE_SALVE:
            MfConsumePart(oPC, MF_PART_DRAGON_BLOOD, 1);
            MfConsumePart(oPC, MF_PART_MARROW,       2);
            break;
        case MF_RECIPE_BRAND_GEH:
            MfConsumePart(oPC, MF_PART_INFERNAL_ICHOR, 2);
            MfConsumePart(oPC, MF_PART_DEMON_HUSK,     1);
            break;
        case MF_RECIPE_ELEM_FOCUS:
            MfConsumePart(oPC, MF_PART_ELEMENTAL_CORE, 3);
            break;
        case MF_RECIPE_MUT_SERUM:
            MfConsumePart(oPC, MF_PART_ABERRANT_TISSUE,  1);
            MfConsumePart(oPC, MF_PART_WRITHING_TENDRIL, 1);
            break;
        case MF_RECIPE_BLIND_PWDR:
            MfConsumePart(oPC, MF_PART_GRAVE_DUST, 2);
            MfConsumePart(oPC, MF_PART_TEETH,      1);
            break;
        case MF_RECIPE_GLAMOUR_VEIL:
            MfConsumePart(oPC, MF_PART_FEY_DUST,     2);
            MfConsumePart(oPC, MF_PART_GOSSAMER_WING, 1);
            break;
    }

    // Create item in PC inventory — using generic resrefs with custom description
    // Server admins should provide proper resrefs via HAK; fallbacks used here.
    string sResRef;
    string sDesc;
    string sFlavor;
    switch(nRecipeId)
    {
        case MF_RECIPE_FUR_LINING:
            sResRef = "nw_it_msmlmisc22"; sDesc = "Podszewka ze Skóry Bestii";
            sFlavor = "Wyprawiona skóra twardej bestii, przydatna jako wzmocnienie do zbroi.";
            break;
        case MF_RECIPE_SCALE_CLOAK:
            sResRef = "nw_cloakand28"; sDesc = "Płaszcz z Łusek Smoka";
            sFlavor = "Łuski smocze są tak twarde, że gorące płomienie ślizgają się po nich jak po kamieniu.";
            break;
        case MF_RECIPE_BONE_TOTEM:
            sResRef = "nw_it_msmlmisc08"; sDesc = "Totem z Przeklętej Kości";
            sFlavor = "Pulsuje niecierpliwą złością umarłych, zamkniętą w jej porowatej strukturze.";
            break;
        case MF_RECIPE_ARCANE_CAT:
            sResRef = "nw_it_msmlmisc04"; sDesc = "Katalizator Arkaniczny";
            sFlavor = "Wydziera się z niego subtelna, niepokojąca moc. Skupia i wzmacnia przepływ many.";
            break;
        case MF_RECIPE_DFIRE_SALVE:
            sResRef = "nw_it_mpotion002"; sDesc = "Maść Smoczyc Ognia";
            sFlavor = "Żrąca maź, gorąca jak sama ziemia. Chroni przed płomieniami dzięki smoczej odporności.";
            break;
        case MF_RECIPE_BRAND_GEH:
            sResRef = "nw_it_msmlmisc16"; sDesc = "Piętno Gehenny";
            sFlavor = "Nosi w sobie jad piekielnych dolin. Ostrze uderza mocniej, lecz duszę otwiera na mroczne moce.";
            break;
        case MF_RECIPE_ELEM_FOCUS:
            sResRef = "nw_it_msmlmisc18"; sDesc = "Kamień Skupienia Żywiołu";
            sFlavor = "Skrystalizowana esencja żywiołu zamknięta w magicznie utwardzonej oprawie.";
            break;
        case MF_RECIPE_MUT_SERUM:
            sResRef = "nw_it_mpotion001"; sDesc = "Serum Mutacji";
            sFlavor = "Pulsuje niepokojąco. Aberracyjna materia jest niestabilna — skutki są nieprzewidywalne.";
            break;
        case MF_RECIPE_BLIND_PWDR:
            sResRef = "nw_it_msmlmisc30"; sDesc = "Proszek Oślepiający";
            sFlavor = "Sproszkowane kości z grobów, zmieszane z ostrymi zębami. Miotany w oczy, oślepia na chwilę.";
            break;
        case MF_RECIPE_GLAMOUR_VEIL:
            sResRef = "nw_it_msmlmisc03"; sDesc = "Zasłona Złudzenia";
            sFlavor = "Delikatna jak wróżka sieć, spleciona z jej pyłu i skrzydła. Sprawia, że ciało staje się mniej wyraźne.";
            break;
        default:
            sResRef = "nw_it_msmlmisc22"; sDesc = "Wytworzony przedmiot";
            sFlavor = "";
    }

    object oItem = CreateItemOnObject(sResRef, oPC);
    if(GetIsObjectValid(oItem))
    {
        SetName(oItem, sDesc);
        if(sFlavor != "") SetDescription(oItem, sFlavor, FALSE);
    }

    MfLogCraft(oPC, nRecipeId, 2);

    string sMsg = "Wytworzono: " + MfRecipeName(nRecipeId) + ".";
    NuiSetBind(oPC, nToken, MF_BIND_WS_MSG, JsonString(sMsg));
    SendMessageToPC(oPC, "[Szpik i Kieł] " + sMsg);

    // Refresh both panels
    MfFeedWorkshopParts(oPC, nToken);
    SetLocalInt(oPC, MF_LVAR_SEL_RCP_ID, 0);
    NuiSetBind(oPC, nToken, MF_BIND_WS_CRAFT_ENA, JsonBool(FALSE));
    NuiSetBind(oPC, nToken, MF_BIND_WS_DETAIL, JsonString("Zaznacz recepturę, by zobaczyć szczegóły."));
    MfFeedWorkshopRecipes(oPC, nToken);
}

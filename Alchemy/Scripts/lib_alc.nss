#include "sql_alc"

void CreateAlchemyWindow(object oPC);
void AlcFeedAll(object oPC, int nToken);

int AlcGetLevel(object oPC)
{
    int nLevel = 1 + AlcGetXp(oPC) / ALC_XP_PER_LEVEL;
    return nLevel > ALC_MAX_LEVEL ? ALC_MAX_LEVEL : nLevel;
}

string AlcHeatLabel(int nHeat)
{
    if(nHeat < 15) return "Zar ledwie tli sie pod tyglem";
    if(nHeat < 35) return "Cichy, rowny plomien";
    if(nHeat < 55) return "Plomien lize dno tygla";
    if(nHeat < 75) return "Ogien huczy, a opary gestnieja";
    if(nHeat < 90) return "Tygiel skwierczy i dygocze";
    return "Piekielny zar - metal jeczy z bolu";
}

string AlcQualityName(int nQuality)
{
    if(nQuality >= 80) return "Doskonala";
    if(nQuality >= 40) return "Zwykla";
    return "Zwietrzala";
}

string AlcEssenceBar(string sName, int nVal)
{
    if(nVal <= 0) return "";
    string sBar = "";
    int i;
    for(i = 0; i < nVal && i < 8; i++) sBar += "|";
    return sName + " " + sBar + "  ";
}

string AlcDescribeProfile(json jEss)
{
    string s = AlcEssenceBar("Zycie", JsonGetInt(JsonArrayGet(jEss, ALC_ESS_VIT)))
             + AlcEssenceBar("Jad",   JsonGetInt(JsonArrayGet(jEss, ALC_ESS_VEN)))
             + AlcEssenceBar("Zar",   JsonGetInt(JsonArrayGet(jEss, ALC_ESS_EMB)))
             + AlcEssenceBar("Cien",  JsonGetInt(JsonArrayGet(jEss, ALC_ESS_SHD)));
    return s == "" ? "bez wyraznej esencji" : s;
}

json AlcGetSlots(object oPC)
{
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    if(JsonGetType(jSlots) != JSON_TYPE_ARRAY || JsonGetLength(jSlots) != ALC_SLOT_COUNT)
    {
        jSlots = JsonArray();
        int i;
        for(i = 0; i < ALC_SLOT_COUNT; i++)
            jSlots = JsonArrayInsert(jSlots, JsonString(""));
    }
    return jSlots;
}

object AlcSlotItem(object oPC, json jSlots, int nSlot)
{
    string sUuid = JsonGetString(JsonArrayGet(jSlots, nSlot));
    if(sUuid == "") return OBJECT_INVALID;
    object oItem = GetObjectByUUID(sUuid);
    if(!GetIsObjectValid(oItem) || GetItemPossessor(oItem) != oPC) return OBJECT_INVALID;
    return oItem;
}

int AlcFilledSlots(object oPC)
{
    json jSlots = AlcGetSlots(oPC);
    int nFilled = 0;
    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
        if(GetIsObjectValid(AlcSlotItem(oPC, jSlots, i))) nFilled++;
    return nFilled;
}

// ----------------------------------------------------------------
// UI
// ----------------------------------------------------------------

json BuildAlchemyLayout(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, 32.0);

    json jSlotCol = JsonArray();
    jSlotCol = JsonArrayInsert(jSlotCol, NuiLabel(JsonString("Tygiel - skladniki"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)));
    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        json jBtn = NuiButton(NuiBind(ALC_BIND_SLOT_LBL + IntToString(i)));
        jBtn = NuiId(jBtn, ALC_BTN_SLOT + IntToString(i));
        jBtn = NuiHeight(jBtn, fBtnH);
        jSlotCol = JsonArrayInsert(jSlotCol, jBtn);
    }

    json jHeatLbl = NuiLabel(NuiBind(ALC_BIND_HEAT_LBL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jHeatLbl = NuiHeight(jHeatLbl, GetNuiScaleDimension(oPC, 22.0));
    json jHeat = NuiSlider(NuiBind(ALC_BIND_HEAT), JsonInt(0), JsonInt(100), JsonInt(1));
    jHeat = NuiHeight(jHeat, fBtnH);
    jSlotCol = JsonArrayInsert(jSlotCol, jHeat);
    jSlotCol = JsonArrayInsert(jSlotCol, jHeatLbl);

    json jBrew = NuiButton(JsonString("Warz"));
    jBrew = NuiId(jBrew, ALC_BTN_BREW);
    jBrew = NuiEnabled(jBrew, NuiBind(ALC_BIND_BREW_ENA));
    jBrew = NuiHeight(jBrew, fBtnH);
    json jClear = NuiButton(JsonString("Oproznij tygiel"));
    jClear = NuiId(jClear, ALC_BTN_CLEAR);
    jClear = NuiHeight(jClear, fBtnH);
    json jActRow = JsonArray();
    jActRow = JsonArrayInsert(jActRow, jClear);
    jActRow = JsonArrayInsert(jActRow, jBrew);
    jSlotCol = JsonArrayInsert(jSlotCol, NuiRow(jActRow));

    json jLog = NuiGroup(NuiText(NuiBind(ALC_BIND_LOG), FALSE), TRUE, NUI_SCROLLBARS_NONE);
    jLog = NuiHeight(jLog, GetNuiScaleDimension(oPC, 150.0));
    jSlotCol = JsonArrayInsert(jSlotCol, jLog);

    json jNameLbl = NuiLabel(NuiBind(ALC_BIND_ROW_NAME), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    json jInfoLbl = NuiLabel(NuiBind(ALC_BIND_ROW_INFO), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jInfoLbl = NuiWidth(jInfoLbl, GetNuiScaleDimension(oPC, 90.0));
    json jCellRow = JsonArray();
    jCellRow = JsonArrayInsert(jCellRow, jNameLbl);
    jCellRow = JsonArrayInsert(jCellRow, jInfoLbl);
    json jCell = NuiGroup(NuiRow(jCellRow), TRUE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, ALC_BTN_ROW);
    jCell = NuiEncouraged(jCell, NuiBind(ALC_BIND_ROW_ENC));
    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind(ALC_BIND_ROWCOUNT), GetNuiScaleDimension(oPC, 28.0));
    jList = NuiHeight(jList, GetNuiScaleDimension(oPC, 230.0));

    json jDetail = NuiGroup(NuiText(NuiBind(ALC_BIND_DETAIL), FALSE), TRUE, NUI_SCROLLBARS_NONE);
    jDetail = NuiHeight(jDetail, GetNuiScaleDimension(oPC, 130.0));

    json jBookCol = JsonArray();
    jBookCol = JsonArrayInsert(jBookCol, NuiLabel(NuiBind(ALC_BIND_LEVEL), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)));
    jBookCol = JsonArrayInsert(jBookCol, jList);
    jBookCol = JsonArrayInsert(jBookCol, jDetail);

    json jMain = JsonArray();
    jMain = JsonArrayInsert(jMain, NuiWidth(NuiCol(jSlotCol), GetNuiScaleDimension(oPC, 340.0)));
    jMain = JsonArrayInsert(jMain, NuiCol(jBookCol));

    json jClose = NuiButton(JsonString("X"));
    jClose = NuiId(jClose, ALC_BTN_CLOSE);
    jClose = NuiWidth(jClose, GetNuiScaleDimension(oPC, 30.0));
    jClose = NuiHeight(jClose, GetNuiScaleDimension(oPC, 30.0));
    json jTop = JsonArray();
    jTop = JsonArrayInsert(jTop, NuiLabel(JsonString("Ksiega Alchemika"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)));
    jTop = JsonArrayInsert(jTop, jClose);

    json jRoot = JsonArray();
    jRoot = JsonArrayInsert(jRoot, NuiRow(jTop));
    jRoot = JsonArrayInsert(jRoot, NuiRow(jMain));
    return NuiCol(jRoot);
}

void AlcSetLog(object oPC, int nToken, string sText)
{
    NuiSetBind(oPC, nToken, ALC_BIND_LOG, JsonString(sText));
}

void AlcFeedSlots(object oPC, int nToken)
{
    json jSlots = AlcGetSlots(oPC);
    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        object oItem = AlcSlotItem(oPC, jSlots, i);
        string sLbl = "[ pusty - kliknij, by wrzucic skladnik ]";
        if(GetIsObjectValid(oItem))
        {
            json jIng = AlcGetIngredient(GetResRef(oItem));
            if(JsonGetType(jIng) == JSON_TYPE_NULL)
                sLbl = GetName(oItem) + " (nieznana natura)";
            else if(AlcIngredientKnown(oPC, GetResRef(oItem)))
                sLbl = GetName(oItem) + ": " + AlcDescribeProfile(JsonObjectGet(jIng, "ess"));
            else
                sLbl = GetName(oItem) + " (esencje nieznane)";
        }
        NuiSetBind(oPC, nToken, ALC_BIND_SLOT_LBL + IntToString(i), JsonString(sLbl));
    }
    NuiSetBind(oPC, nToken, ALC_BIND_BREW_ENA, JsonBool(AlcFilledSlots(oPC) >= 2));
}

void AlcFeedHeat(object oPC, int nToken)
{
    int nHeat = JsonGetInt(NuiGetBind(oPC, nToken, ALC_BIND_HEAT));
    NuiSetBind(oPC, nToken, ALC_BIND_HEAT_LBL, JsonString(IntToString(nHeat) + "%: " + AlcHeatLabel(nHeat)));
}

void AlcFeedDetail(object oPC, int nToken, int nSel)
{
    json jBook = AlcGetBook(oPC);
    string sText = "Wybierz recepture z ksiegi, by odczytac notatki.";
    if(nSel >= 0 && nSel < JsonGetLength(jBook))
    {
        int nId = JsonGetInt(JsonObjectGet(JsonArrayGet(jBook, nSel), "id"));
        json jRecipes = AlcGetRecipes();
        int i;
        for(i = 0; i < JsonGetLength(jRecipes); i++)
        {
            json jR = JsonArrayGet(jRecipes, i);
            if(JsonGetInt(JsonObjectGet(jR, "id")) != nId) continue;
            sText = JsonGetString(JsonObjectGet(jR, "name")) + "\n\n"
                  + "Esencje: " + AlcDescribeProfile(JsonObjectGet(jR, "ess")) + "\n"
                  + "Ogien: " + IntToString(JsonGetInt(JsonObjectGet(jR, "heat_min"))) + "-"
                  + IntToString(JsonGetInt(JsonObjectGet(jR, "heat_max"))) + "%\n"
                  + "Krag sztuki: " + IntToString(JsonGetInt(JsonObjectGet(jR, "tier"))) + "\n\n"
                  + "\"" + JsonGetString(JsonObjectGet(jR, "hint")) + "\"";
            break;
        }
    }
    NuiSetBind(oPC, nToken, ALC_BIND_DETAIL, JsonString(sText));
}

void AlcFeedBook(object oPC, int nToken)
{
    json jBook = AlcGetBook(oPC);
    json jRecipes = AlcGetRecipes();
    int nSel = GetLocalInt(oPC, ALC_LVAR_BOOK_SEL) - 1;
    json jNames = JsonArray();
    json jInfos = JsonArray();
    json jEncs  = JsonArray();

    int nCount = JsonGetLength(jBook);
    int i;
    for(i = 0; i < nCount; i++)
    {
        json jEntry = JsonArrayGet(jBook, i);
        int nId = JsonGetInt(JsonObjectGet(jEntry, "id"));
        string sName = "???";
        int j;
        for(j = 0; j < JsonGetLength(jRecipes); j++)
        {
            json jR = JsonArrayGet(jRecipes, j);
            if(JsonGetInt(JsonObjectGet(jR, "id")) == nId)
                sName = JsonGetString(JsonObjectGet(jR, "name"));
        }
        jNames = JsonArrayInsert(jNames, JsonString(sName));
        jInfos = JsonArrayInsert(jInfos, JsonString(IntToString(JsonGetInt(JsonObjectGet(jEntry, "brewed"))) + " x, "
            + AlcQualityName(JsonGetInt(JsonObjectGet(jEntry, "best")))));
        jEncs  = JsonArrayInsert(jEncs, JsonBool(i == nSel));
    }
    NuiSetBind(oPC, nToken, ALC_BIND_ROW_NAME, jNames);
    NuiSetBind(oPC, nToken, ALC_BIND_ROW_INFO, jInfos);
    NuiSetBind(oPC, nToken, ALC_BIND_ROW_ENC,  jEncs);
    NuiSetBind(oPC, nToken, ALC_BIND_ROWCOUNT, JsonInt(nCount));
    NuiSetBind(oPC, nToken, ALC_BIND_LEVEL,
        JsonString("Krag sztuki: " + IntToString(AlcGetLevel(oPC)) + "   |   Odkryte receptury: " + IntToString(nCount)));
    AlcFeedDetail(oPC, nToken, nSel);
}

void AlcFeedAll(object oPC, int nToken)
{
    AlcFeedSlots(oPC, nToken);
    AlcFeedHeat(oPC, nToken);
    AlcFeedBook(oPC, nToken);
}

void CreateAlchemyWindow(object oPC)
{
    if(NuiFindWindow(oPC, ALC_WINDOW) != 0) return;

    AlcCreateCharTables(oPC);
    DeleteLocalJson(oPC, ALC_LVAR_SLOTS);
    DeleteLocalInt(oPC, ALC_LVAR_BOOK_SEL);

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - GetNuiScaleDimension(oPC, ALC_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - GetNuiScaleDimension(oPC, ALC_H)) / 2.0;
    json jGeom = NuiRect(fCX, fCY, GetNuiScaleDimension(oPC, ALC_W), GetNuiScaleDimension(oPC, ALC_H));

    json jWin = NuiWindow(BuildAlchemyLayout(oPC),
        JsonBool(FALSE),
        NuiBind(ALC_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE));

    int nToken = NuiCreate(oPC, jWin, ALC_WINDOW, ALC_EV_SCRIPT);
    NuiSetBind(oPC, nToken, ALC_WIN_GEOM, jGeom);
    NuiSetBind(oPC, nToken, ALC_BIND_HEAT, JsonInt(ALC_HEAT_DEFAULT));
    NuiSetBindWatch(oPC, nToken, ALC_BIND_HEAT, TRUE);
    AlcSetLog(oPC, nToken, "Tygiel stygnie w mroku. Wrzuc dwa lub trzy skladniki, rozpal ogien i zaryzykuj. "
        + "Zaden mistrz nie zdradzi ci receptur - te trzeba wydrzec losowi.");
    AlcFeedAll(oPC, nToken);
}

// ----------------------------------------------------------------
// Slots
// ----------------------------------------------------------------

void AlcOnSlotClick(object oPC, int nToken, int nSlot)
{
    json jSlots = AlcGetSlots(oPC);
    if(GetIsObjectValid(AlcSlotItem(oPC, jSlots, nSlot)))
    {
        jSlots = JsonArraySet(jSlots, nSlot, JsonString(""));
        SetLocalJson(oPC, ALC_LVAR_SLOTS, jSlots);
        AlcFeedSlots(oPC, nToken);
        return;
    }
    SetLocalInt(oPC, ALC_LVAR_PICK, nSlot + 1);
    AlcSetLog(oPC, nToken, "Wskaz skladnik ze swojego plecaka...");
    EnterTargetingMode(oPC, OBJECT_TYPE_ITEM);
}

void AlcOnPlayerTarget(object oPC)
{
    int nToken = NuiFindWindow(oPC, ALC_WINDOW);
    int nSlot = GetLocalInt(oPC, ALC_LVAR_PICK) - 1;
    if(nToken == 0 || nSlot < 0) return;
    DeleteLocalInt(oPC, ALC_LVAR_PICK);

    object oItem = GetTargetingModeSelectedObject();
    if(!GetIsObjectValid(oItem) || GetItemPossessor(oItem) != oPC)
    {
        AlcSetLog(oPC, nToken, "Mozesz wrzucic tylko to, co niesiesz przy sobie.");
        return;
    }
    if(JsonGetType(AlcGetIngredient(GetResRef(oItem))) == JSON_TYPE_NULL)
    {
        AlcSetLog(oPC, nToken, GetName(oItem) + " nie nadaje sie do tygla.");
        return;
    }

    json jSlots = AlcGetSlots(oPC);
    string sUuid = GetObjectUUID(oItem);
    int i;
    int nUsed = 0;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
        if(JsonGetString(JsonArrayGet(jSlots, i)) == sUuid) nUsed++;
    if(nUsed >= GetItemStackSize(oItem))
    {
        AlcSetLog(oPC, nToken, "Nie masz tego wiecej - tygiel juz to pochlania.");
        return;
    }

    jSlots = JsonArraySet(jSlots, nSlot, JsonString(sUuid));
    SetLocalJson(oPC, ALC_LVAR_SLOTS, jSlots);
    AlcSetLog(oPC, nToken, GetName(oItem) + " wpada do tygla z cichym syczeniem.");
    AlcFeedSlots(oPC, nToken);
}

// ----------------------------------------------------------------
// Brewing
// ----------------------------------------------------------------

int AlcClamp(int nVal, int nMin, int nMax)
{
    return nVal < nMin ? nMin : (nVal > nMax ? nMax : nVal);
}

json AlcFindRecipe(json jSum, int nHeat)
{
    json jRecipes = AlcGetRecipes();
    json jBest = JsonNull();
    int nBestDist = 999;
    int i;
    for(i = 0; i < JsonGetLength(jRecipes); i++)
    {
        json jR = JsonArrayGet(jRecipes, i);
        if(nHeat < JsonGetInt(JsonObjectGet(jR, "heat_min")) || nHeat > JsonGetInt(JsonObjectGet(jR, "heat_max")))
            continue;
        json jEss = JsonObjectGet(jR, "ess");
        int nDist = 0;
        int e;
        for(e = 0; e < 4; e++)
            nDist += abs(JsonGetInt(JsonArrayGet(jSum, e)) - JsonGetInt(JsonArrayGet(jEss, e)));
        if(nDist <= JsonGetInt(JsonObjectGet(jR, "tol")) && nDist < nBestDist)
        {
            nBestDist = nDist;
            jBest = JsonObjectSet(jR, "dist", JsonInt(nDist));
        }
    }
    return jBest;
}

void AlcConsume(object oItem)
{
    int nStack = GetItemStackSize(oItem);
    if(nStack > 1) SetItemStackSize(oItem, nStack - 1);
    else DestroyObject(oItem);
}

void AlcExplode(object oPC, int nInstab)
{
    int nDice = 1 + nInstab / 8;
    int nDmg = d6(nDice);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_FIREBALL), oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(nDmg, DAMAGE_TYPE_FIRE), oPC);
}

void AlcBrew(object oPC, int nToken)
{
    json jSlots = AlcGetSlots(oPC);
    int nHeat = JsonGetInt(NuiGetBind(oPC, nToken, ALC_BIND_HEAT));
    json jSum = JsonArrayInsert(JsonArrayInsert(JsonArrayInsert(JsonArrayInsert(JsonArray(),
        JsonInt(0)), JsonInt(0)), JsonInt(0)), JsonInt(0));
    int nVol = 0;
    json jResRefs = JsonArray();

    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        object oItem = AlcSlotItem(oPC, jSlots, i);
        if(!GetIsObjectValid(oItem)) continue;
        json jIng = AlcGetIngredient(GetResRef(oItem));
        if(JsonGetType(jIng) == JSON_TYPE_NULL) continue;
        json jEss = JsonObjectGet(jIng, "ess");
        int e;
        for(e = 0; e < 4; e++)
            jSum = JsonArraySet(jSum, e, JsonInt(JsonGetInt(JsonArrayGet(jSum, e)) + JsonGetInt(JsonArrayGet(jEss, e))));
        nVol += JsonGetInt(JsonObjectGet(jIng, "vol"));
        jResRefs = JsonArrayInsert(jResRefs, JsonString(GetResRef(oItem)));
    }
    if(JsonGetLength(jResRefs) < 2)
    {
        AlcSetLog(oPC, nToken, "Tygiel jest zbyt pusty, by cokolwiek uwarzyc.");
        return;
    }

    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        object oItem = AlcSlotItem(oPC, jSlots, i);
        if(GetIsObjectValid(oItem)) AlcConsume(oItem);
    }
    for(i = 0; i < JsonGetLength(jResRefs); i++)
        AlcMarkIngredientKnown(oPC, JsonGetString(JsonArrayGet(jResRefs, i)));

    int nInstab = nVol + (nHeat > 60 ? (nHeat - 60) / 2 : 0);
    int nLevel = AlcGetLevel(oPC);
    json jRecipe = AlcFindRecipe(jSum, nHeat);
    string sLog = "";
    int bTooHard = FALSE;

    if(JsonGetType(jRecipe) != JSON_TYPE_NULL && JsonGetInt(JsonObjectGet(jRecipe, "tier")) > nLevel)
    {
        bTooHard = TRUE;
        sLog = "Czujesz, ze ta mikstura przerasta twoja sztuke. Opary wymykaja ci sie spod kontroli...\n";
    }

    if(JsonGetType(jRecipe) != JSON_TYPE_NULL && !bTooHard)
    {
        int nHeatMid = (JsonGetInt(JsonObjectGet(jRecipe, "heat_min")) + JsonGetInt(JsonObjectGet(jRecipe, "heat_max"))) / 2;
        int nQuality = 100 - JsonGetInt(JsonObjectGet(jRecipe, "dist")) * 8 - abs(nHeat - nHeatMid) * 3 / 2
                     + (nLevel - JsonGetInt(JsonObjectGet(jRecipe, "tier"))) * 3 + GetSkillRank(SKILL_LORE, oPC) / 2;
        nQuality = AlcClamp(nQuality, 5, 100);

        if(Random(100) < AlcClamp(nInstab - 18, 0, 60))
        {
            sLog += "Mikstura prawie sie udala, ale tygiel pekl z trzaskiem!";
            AlcExplode(oPC, nInstab);
            AlcAddXp(oPC, 1);
        }
        else
        {
            int nRecipeId = JsonGetInt(JsonObjectGet(jRecipe, "id"));
            int bNew = !AlcRecipeKnown(oPC, nRecipeId);
            object oPotion = CreateItemOnObject(JsonGetString(JsonObjectGet(jRecipe, "product")), oPC);
            if(GetIsObjectValid(oPotion))
            {
                SetLocalInt(oPotion, ALC_LVAR_QUALITY, nQuality);
                SetName(oPotion, GetName(oPotion) + " (" + AlcQualityName(nQuality) + ")");
            }
            AlcRecordBrew(oPC, nRecipeId, nQuality);
            AlcAddXp(oPC, bNew ? 5 : 3);
            sLog += "Z tygla unosi sie gesty dym, a na dnie lsni " + GetStringLowerCase(JsonGetString(JsonObjectGet(jRecipe, "name")))
                  + ". Jakosc: " + AlcQualityName(nQuality) + " (" + IntToString(nQuality) + ").";
            if(bNew)
            {
                sLog += "\n\nNowa receptura zapisana w Ksiedze Alchemika!";
                FloatingTextStringOnCreature("Odkrywasz nowa recepture!", oPC, FALSE);
            }
        }
    }
    else
    {
        CreateItemOnObject(ALC_SLUDGE_RESREF, oPC);
        AlcAddXp(oPC, 1);
        if(Random(100) < AlcClamp(nInstab * 3, 0, 80))
        {
            sLog += "Breja kipi, bulgocze i wybucha ci prosto w twarz!";
            AlcExplode(oPC, nInstab);
        }
        else
            sLog += "Na dnie zostaje tylko cuchnaca breja. Cos poszlo nie tak - ale nastepnym razem bedziesz madrzejszy.";
    }

    DeleteLocalJson(oPC, ALC_LVAR_SLOTS);
    AlcSetLog(oPC, nToken, sLog);
    AlcFeedAll(oPC, nToken);
}

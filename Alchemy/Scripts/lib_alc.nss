#include "lib_alc_def"

void AlcOpenWindow(object oPC);
void AlcFeedAll(object oPC, int nToken);

string AlcEssenceText(struct AlcEssence e)
{
    string s = "";
    if(e.nVit > 0) s += ", Krew " + IntToString(e.nVit);
    if(e.nVen > 0) s += ", Jad " + IntToString(e.nVen);
    if(e.nIgn > 0) s += ", Żar " + IntToString(e.nIgn);
    if(e.nUmb > 0) s += ", Cień " + IntToString(e.nUmb);
    if(s == "") return "brak";
    return GetSubString(s, 2, GetStringLength(s) - 2);
}

string AlcHeatName(int nHeat)
{
    if(nHeat <= 1) return "Słaby żar";
    if(nHeat == 2) return "Równy żar";
    return "Piekielny żar";
}

string AlcRankName(int nBrews)
{
    if(nBrews < 5)  return "Uczeń kociołka";
    if(nBrews < 20) return "Czeladnik retorty";
    if(nBrews < 60) return "Mistrz alembiku";
    return "Arcyalchemik";
}

int AlcRankBonus(int nBrews)
{
    if(nBrews < 5)  return 0;
    if(nBrews < 20) return 1;
    if(nBrews < 60) return 2;
    return 3;
}

object AlcGetSlot(object oPC, int nSlot)
{
    return GetLocalObject(oPC, ALC_LVAR_SLOT + IntToString(nSlot));
}

void AlcSetSlot(object oPC, int nSlot, object oItem)
{
    SetLocalObject(oPC, ALC_LVAR_SLOT + IntToString(nSlot), oItem);
}

void AlcClearAllSlots(object oPC)
{
    int i;
    for(i = 0; i < ALC_SLOTS; i++)
        DeleteLocalObject(oPC, ALC_LVAR_SLOT + IntToString(i));
    DeleteLocalInt(oPC, ALC_LVAR_TARGET_SLOT);
}

// Items can be dropped or traded while the window is open, so every action revalidates the slots.
void AlcPruneSlots(object oPC)
{
    int i;
    for(i = 0; i < ALC_SLOTS; i++)
    {
        object oItem = AlcGetSlot(oPC, i);
        if(GetIsObjectValid(oItem) && GetItemPossessor(oItem) != oPC)
            AlcSetSlot(oPC, i, OBJECT_INVALID);
    }
}

int AlcCountSlotUses(object oPC, object oItem, int nExcept)
{
    int nUses = 0;
    int i;
    for(i = 0; i < ALC_SLOTS; i++)
    {
        if(i != nExcept && AlcGetSlot(oPC, i) == oItem)
            nUses++;
    }
    return nUses;
}

int AlcCountFilled(object oPC)
{
    int nFilled = 0;
    int i;
    for(i = 0; i < ALC_SLOTS; i++)
    {
        if(GetIsObjectValid(AlcGetSlot(oPC, i)))
            nFilled++;
    }
    return nFilled;
}

void AlcConsumeOne(object oItem)
{
    int nStack = GetItemStackSize(oItem);
    if(nStack > 1)
        SetItemStackSize(oItem, nStack - 1);
    else
        DestroyObject(oItem);
}

void AlcLog(object oPC, int nToken, string sText)
{
    NuiSetBind(oPC, nToken, ALC_BIND_LOG, JsonString(sText));
    SendMessageToPC(oPC, "[Alchemia] " + sText);
}

// ----------------------------------------------------------------
// Backfire
// ----------------------------------------------------------------

void AlcBackfire(object oPC, struct AlcEssence eSum, int nHeat)
{
    int nDom = eSum.nVit;
    int nKind = 1;
    if(eSum.nVen > nDom) { nDom = eSum.nVen; nKind = 2; }
    if(eSum.nIgn > nDom) { nDom = eSum.nIgn; nKind = 3; }
    if(eSum.nUmb > nDom) { nDom = eSum.nUmb; nKind = 4; }

    switch(nKind)
    {
        case 1:
            SendMessageToPC(oPC, "Kocioł wypluwa gęsty, krwawy szlam. Cuchnie, lecz nie parzy.");
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectHeal(1), oPC);
            break;
        case 2:
            SendMessageToPC(oPC, "Jadowite opary wżerają się w gardło!");
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_ACID_S), oPC);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(d4(nHeat), DAMAGE_TYPE_ACID), oPC);
            break;
        case 3:
            SendMessageToPC(oPC, "Kocioł eksploduje płomieniem prosto w twarz!");
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_FLAME_S), oPC);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(d6(nHeat), DAMAGE_TYPE_FIRE), oPC);
            break;
        default:
            SendMessageToPC(oPC, "Czarny dym zalewa ci oczy. Świat gaśnie na chwilę.");
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DOOM), oPC);
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectBlindness(), oPC, RoundsToSeconds(nHeat));
            break;
    }
}

// ----------------------------------------------------------------
// Analysis and brewing
// ----------------------------------------------------------------

void AlcAnalyze(object oPC, int nToken, int nSlot)
{
    AlcPruneSlots(oPC);
    object oItem = AlcGetSlot(oPC, nSlot);
    if(!GetIsObjectValid(oItem)) return;

    string sRes = GetResRef(oItem);
    if(AlcIsIngredientKnown(oPC, sRes))
    {
        AlcLog(oPC, nToken, "Ten składnik już znasz.");
        return;
    }

    int bLast = (GetItemStackSize(oItem) <= 1);
    AlcConsumeOne(oItem);
    if(bLast)
    {
        int i;
        for(i = 0; i < ALC_SLOTS; i++)
        {
            if(AlcGetSlot(oPC, i) == oItem)
                AlcSetSlot(oPC, i, OBJECT_INVALID);
        }
    }

    int nRoll = d20() + GetSkillRank(SKILL_LORE, oPC);
    if(nRoll >= ALC_ANALYZE_DC)
    {
        AlcLearnIngredient(oPC, sRes);
        AlcLog(oPC, nToken, "Rozcierasz szczyptę w palcach i czytasz jej naturę: " + AlcGetIngredientName(sRes) + ".");
    }
    else
    {
        AlcLog(oPC, nToken, "Próbka rozsypuje się w proch, nie zdradzając tajemnic.");
    }
    AlcFeedAll(oPC, nToken);
}

void AlcBrew(object oPC, int nToken)
{
    AlcPruneSlots(oPC);
    if(AlcCountFilled(oPC) < ALC_MIN_INGREDIENTS)
    {
        AlcLog(oPC, nToken, "Kocioł wymaga co najmniej dwóch składników.");
        AlcFeedAll(oPC, nToken);
        return;
    }

    int nHeat = GetLocalInt(oPC, ALC_LVAR_HEAT);
    struct AlcEssence eSum;
    json jUsed = JsonArray();
    int i;
    for(i = 0; i < ALC_SLOTS; i++)
    {
        object oItem = AlcGetSlot(oPC, i);
        if(!GetIsObjectValid(oItem)) continue;
        string sRes = GetResRef(oItem);
        struct AlcEssence e = AlcGetIngredient(sRes);
        eSum.nVit += e.nVit;
        eSum.nVen += e.nVen;
        eSum.nIgn += e.nIgn;
        eSum.nUmb += e.nUmb;
        jUsed = JsonArrayInsert(jUsed, JsonString(sRes));
        AlcConsumeOne(oItem);
    }
    AlcClearAllSlots(oPC);

    AlcAddStat(oPC, ALC_STAT_BREWS, 1);
    int nBrews = AlcGetStat(oPC, ALC_STAT_BREWS);

    json jMatch = AlcFindClosestRecipe(eSum, nHeat);
    int nDist = 99;
    int nHeatDiff = 0;
    if(JsonGetType(jMatch) != JSON_TYPE_NULL)
    {
        nDist = JsonGetInt(JsonObjectGet(jMatch, "dist"));
        nHeatDiff = JsonGetInt(JsonObjectGet(jMatch, "heatdiff"));
    }

    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_SMOKE_PUFF), oPC);

    if(nDist == 0 && nHeatDiff != 0)
    {
        if(nHeatDiff > 0)
        {
            AlcLog(oPC, nToken, "Skład był właściwy, lecz żar zbyt wściekły — wywar zwęgla się na dnie kotła.");
            AlcBackfire(oPC, eSum, nHeat);
        }
        else
        {
            AlcLog(oPC, nToken, "Skład był właściwy, lecz żar zbyt słaby — wywar pozostaje letni i rzadki jak woda z bagna.");
        }
    }
    else if(nDist == 1)
    {
        AlcLog(oPC, nToken, "Wywar ledwie drgnął. Czegoś brakuje — albo jedna drobina jest o jedną za dużo.");
    }
    else if(nDist != 0)
    {
        AlcLog(oPC, nToken, "Mieszanina zwija się w bezkształtny szlam. Nie ma w niej żadnego prawa.");
        AlcBackfire(oPC, eSum, nHeat);
    }
    else
    {
        int nRecipe = JsonGetInt(JsonObjectGet(jMatch, "id"));
        json jRec = AlcGetRecipe(nRecipe);
        int nTier = JsonGetInt(JsonObjectGet(jRec, "tier"));
        int bKnown = AlcIsRecipeKnown(oPC, nRecipe);

        int nDC = ALC_BASE_DC + nTier * ALC_DC_PER_TIER;
        if(bKnown) nDC -= ALC_KNOWN_DC_BONUS;
        int nRoll = d20() + GetSkillRank(SKILL_LORE, oPC) + AlcRankBonus(nBrews);

        if(nRoll < nDC)
        {
            AlcLog(oPC, nToken, "Proporcje były dobre, lecz ręka zadrżała — wywar zwarzył się w kotle.");
            if(nHeat >= 3)
                AlcBackfire(oPC, eSum, nHeat);
        }
        else
        {
            int nYield = JsonGetInt(JsonObjectGet(jRec, "yield"));
            string sName = JsonGetString(JsonObjectGet(jRec, "name"));
            string sMsg = "Z kotła unosi się para i zapach, który znasz już z snów: " + sName + ".";
            if(nRoll >= nDC + ALC_MASTERWORK_MARGIN)
            {
                nYield++;
                sMsg += " Mistrzowska robota — wychodzi więcej, niż zakładałeś.";
            }

            object oPotion = CreateItemOnObject(JsonGetString(JsonObjectGet(jRec, "result")), oPC, nYield);
            if(!GetIsObjectValid(oPotion))
                SendMessageToPC(oPC, "[Alchemia] Brak szablonu przedmiotu dla tej mikstury — poinformuj DM-a.");

            int n;
            for(n = 0; n < JsonGetLength(jUsed); n++)
                AlcLearnIngredient(oPC, JsonGetString(JsonArrayGet(jUsed, n)));

            if(!bKnown)
            {
                AlcLearnRecipe(oPC, nRecipe);
                GiveXPToCreature(oPC, 25 * nTier);
                sMsg += " Przepis trafia do twojego grimuaru.";
            }
            AlcBumpRecipe(oPC, nRecipe);
            AlcAddStat(oPC, ALC_STAT_SUCCESS, 1);
            AlcLog(oPC, nToken, sMsg);
        }
    }

    AlcFeedAll(oPC, nToken);
}

// ----------------------------------------------------------------
// Targeting
// ----------------------------------------------------------------

void AlcOnPlayerTarget(object oPC)
{
    int nSlot = GetLocalInt(oPC, ALC_LVAR_TARGET_SLOT) - 1;
    if(nSlot < 0) return;
    DeleteLocalInt(oPC, ALC_LVAR_TARGET_SLOT);

    int nToken = NuiFindWindow(oPC, ALC_WINDOW);
    if(nToken == 0) return;

    object oItem = GetTargetingModeSelectedObject();
    if(!GetIsObjectValid(oItem) || GetItemPossessor(oItem) != oPC)
    {
        AlcLog(oPC, nToken, "Składnik musi leżeć w twoim plecaku.");
        return;
    }

    struct AlcEssence e = AlcGetIngredient(GetResRef(oItem));
    if(!e.nFound)
    {
        AlcLog(oPC, nToken, "To nie jest nic, co kocioł mógłby przetrawić.");
        return;
    }

    if(GetItemStackSize(oItem) <= AlcCountSlotUses(oPC, oItem, nSlot))
    {
        AlcLog(oPC, nToken, "Masz za mało tego składnika na kolejną porcję.");
        return;
    }

    AlcSetSlot(oPC, nSlot, oItem);
    AlcFeedAll(oPC, nToken);
}

// ----------------------------------------------------------------
// Feeds
// ----------------------------------------------------------------

void AlcFeedHeader(object oPC, int nToken)
{
    int nBrews = AlcGetStat(oPC, ALC_STAT_BREWS);
    int nOk = AlcGetStat(oPC, ALC_STAT_SUCCESS);
    NuiSetBind(oPC, nToken, ALC_BIND_TITLE, JsonString(AlcRankName(nBrews) + " — warzeń: " +
        IntToString(nBrews) + ", udanych: " + IntToString(nOk)));
}

void AlcFeedSlots(object oPC, int nToken)
{
    int i;
    for(i = 0; i < ALC_SLOTS; i++)
    {
        string sIdx = IntToString(i);
        object oItem = AlcGetSlot(oPC, i);
        if(!GetIsObjectValid(oItem))
        {
            NuiSetBind(oPC, nToken, ALC_BIND_SLOT_LBL + sIdx, JsonString("— pusty —"));
            NuiSetBind(oPC, nToken, ALC_BIND_SLOT_ESS + sIdx, JsonString(""));
            NuiSetBind(oPC, nToken, ALC_BIND_SLOT_ANA_ENA + sIdx, JsonBool(FALSE));
            continue;
        }

        string sRes = GetResRef(oItem);
        int bKnown = AlcIsIngredientKnown(oPC, sRes);
        string sEss = "??? (nieprzebadany)";
        if(bKnown)
            sEss = AlcEssenceText(AlcGetIngredient(sRes));

        NuiSetBind(oPC, nToken, ALC_BIND_SLOT_LBL + sIdx, JsonString(GetName(oItem)));
        NuiSetBind(oPC, nToken, ALC_BIND_SLOT_ESS + sIdx, JsonString(sEss));
        NuiSetBind(oPC, nToken, ALC_BIND_SLOT_ANA_ENA + sIdx, JsonBool(!bKnown));
    }
}

void AlcFeedHeat(object oPC, int nToken)
{
    int nHeat = GetLocalInt(oPC, ALC_LVAR_HEAT);
    int h;
    for(h = 1; h <= 3; h++)
    {
        string sMark = "[   ] ";
        if(h == nHeat) sMark = "[ x ] ";
        NuiSetBind(oPC, nToken, ALC_BIND_HEAT_LBL + IntToString(h), JsonString(sMark + AlcHeatName(h)));
    }
}

void AlcFeedDetail(object oPC, int nToken)
{
    int nSel = GetLocalInt(oPC, ALC_LVAR_SEL_RECIPE);
    if(nSel <= 0 || !AlcIsRecipeKnown(oPC, nSel))
    {
        NuiSetBind(oPC, nToken, ALC_BIND_DETAIL, JsonString("Wybierz przepis z grimuaru. Pozostałe kartki wciąż są puste — trzeba je wypełnić doświadczeniem."));
        return;
    }

    json jRec = AlcGetRecipe(nSel);
    struct AlcEssence e;
    e.nVit = JsonGetInt(JsonObjectGet(jRec, "vit"));
    e.nVen = JsonGetInt(JsonObjectGet(jRec, "ven"));
    e.nIgn = JsonGetInt(JsonObjectGet(jRec, "ign"));
    e.nUmb = JsonGetInt(JsonObjectGet(jRec, "umb"));

    string sText = JsonGetString(JsonObjectGet(jRec, "name")) + "\n\n" +
        "Esencje: " + AlcEssenceText(e) + "\n" +
        "Żar: " + AlcHeatName(JsonGetInt(JsonObjectGet(jRec, "heat"))) + "\n" +
        "Stopień trudności: " + IntToString(JsonGetInt(JsonObjectGet(jRec, "tier"))) + "\n" +
        "Uwarzono razy: " + IntToString(JsonGetInt(JsonObjectGet(jRec, "times"))) + "\n\n" +
        JsonGetString(JsonObjectGet(jRec, "flavor"));
    NuiSetBind(oPC, nToken, ALC_BIND_DETAIL, JsonString(sText));
}

void AlcFeedRecipes(object oPC, int nToken)
{
    json jKnown = AlcGetKnownRecipes(oPC);
    int nCount = JsonGetLength(jKnown);
    int nSel = GetLocalInt(oPC, ALC_LVAR_SEL_RECIPE);

    json jNames = JsonArray();
    int i;
    for(i = 0; i < nCount; i++)
    {
        json jRec = JsonArrayGet(jKnown, i);
        string sName = JsonGetString(JsonObjectGet(jRec, "name"));
        if(JsonGetInt(JsonObjectGet(jRec, "id")) == nSel)
            sName = "> " + sName;
        jNames = JsonArrayInsert(jNames, JsonString(sName));
    }
    NuiSetBind(oPC, nToken, ALC_BIND_REC_NAME, jNames);
    NuiSetBind(oPC, nToken, ALC_BIND_REC_COUNT, JsonInt(nCount));
}

void AlcFeedAll(object oPC, int nToken)
{
    AlcPruneSlots(oPC);
    AlcFeedHeader(oPC, nToken);
    AlcFeedSlots(oPC, nToken);
    AlcFeedHeat(oPC, nToken);
    AlcFeedRecipes(oPC, nToken);
    AlcFeedDetail(oPC, nToken);
    NuiSetBind(oPC, nToken, ALC_BIND_BREW_ENA, JsonBool(AlcCountFilled(oPC) >= ALC_MIN_INGREDIENTS));
}

// ----------------------------------------------------------------
// Window
// ----------------------------------------------------------------

json AlcBuildSlotRow(object oPC, int nSlot)
{
    string sIdx = IntToString(nSlot);

    json jSlot = NuiButton(NuiBind(ALC_BIND_SLOT_LBL + sIdx));
    jSlot = NuiId(jSlot, ALC_BTN_SLOT + sIdx);
    jSlot = NuiWidth(jSlot, GetNuiScaleDimension(oPC, 150.0));
    jSlot = NuiHeight(jSlot, GetNuiScaleDimension(oPC, 30.0));
    jSlot = NuiTooltip(jSlot, JsonString("Kliknij, a potem wskaż składnik w plecaku. Ponowne kliknięcie opróżnia miejsce."));

    json jEss = NuiLabel(NuiBind(ALC_BIND_SLOT_ESS + sIdx), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));

    json jAna = NuiButton(JsonString("Zbadaj"));
    jAna = NuiId(jAna, ALC_BTN_ANALYZE + sIdx);
    jAna = NuiEnabled(jAna, NuiBind(ALC_BIND_SLOT_ANA_ENA + sIdx));
    jAna = NuiWidth(jAna, GetNuiScaleDimension(oPC, 64.0));
    jAna = NuiHeight(jAna, GetNuiScaleDimension(oPC, 30.0));
    jAna = NuiTooltip(jAna, JsonString("Poświęca jedną szczyptę, by poznać esencje składnika (test Wiedzy)."));

    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, jSlot);
    jRow = JsonArrayInsert(jRow, jEss);
    jRow = JsonArrayInsert(jRow, jAna);
    return NuiRow(jRow);
}

json AlcBuildCauldronColumn(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, 30.0);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiLabel(JsonString("Kocioł"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)));
    int i;
    for(i = 0; i < ALC_SLOTS; i++)
        jCol = JsonArrayInsert(jCol, AlcBuildSlotRow(oPC, i));

    jCol = JsonArrayInsert(jCol, NuiLabel(JsonString("Palenisko"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)));
    json jHeatRow = JsonArray();
    int h;
    for(h = 1; h <= 3; h++)
    {
        json jHeat = NuiButton(NuiBind(ALC_BIND_HEAT_LBL + IntToString(h)));
        jHeat = NuiId(jHeat, ALC_BTN_HEAT + IntToString(h));
        jHeat = NuiHeight(jHeat, fBtnH);
        jHeatRow = JsonArrayInsert(jHeatRow, jHeat);
    }
    jCol = JsonArrayInsert(jCol, NuiRow(jHeatRow));

    json jBrew = NuiButton(JsonString("Warz"));
    jBrew = NuiId(jBrew, ALC_BTN_BREW);
    jBrew = NuiEnabled(jBrew, NuiBind(ALC_BIND_BREW_ENA));
    jBrew = NuiHeight(jBrew, GetNuiScaleDimension(oPC, 36.0));
    jCol = JsonArrayInsert(jCol, jBrew);

    json jLog = NuiGroup(NuiText(NuiBind(ALC_BIND_LOG), FALSE), TRUE, NUI_SCROLLBARS_NONE);
    jLog = NuiHeight(jLog, GetNuiScaleDimension(oPC, 130.0));
    jCol = JsonArrayInsert(jCol, jLog);

    return NuiCol(jCol);
}

json AlcBuildGrimoireColumn(object oPC)
{
    json jBtn = NuiButton(NuiBind(ALC_BIND_REC_NAME));
    jBtn = NuiId(jBtn, ALC_BTN_RECIPE);
    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jBtn, 0.0, TRUE));

    json jList = NuiList(jTmpl, NuiBind(ALC_BIND_REC_COUNT), GetNuiScaleDimension(oPC, 28.0));
    jList = NuiHeight(jList, GetNuiScaleDimension(oPC, 190.0));

    json jDetail = NuiGroup(NuiText(NuiBind(ALC_BIND_DETAIL), FALSE), TRUE, NUI_SCROLLBARS_AUTO);
    jDetail = NuiHeight(jDetail, GetNuiScaleDimension(oPC, 190.0));

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiLabel(JsonString("Grimuar"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)));
    jCol = JsonArrayInsert(jCol, jList);
    jCol = JsonArrayInsert(jCol, jDetail);
    return NuiCol(jCol);
}

void AlcOpenWindow(object oPC)
{
    AlcCreateCharTables(oPC);
    AlcPruneSlots(oPC);

    int nOld = NuiFindWindow(oPC, ALC_WINDOW);
    if(nOld != 0)
    {
        AlcFeedAll(oPC, nOld);
        return;
    }

    if(!GetLocalInt(oPC, ALC_LVAR_HEAT))
        SetLocalInt(oPC, ALC_LVAR_HEAT, 2);

    json jTitle = NuiLabel(NuiBind(ALC_BIND_TITLE), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiHeight(jTitle, GetNuiScaleDimension(oPC, 26.0));

    json jMain = JsonArray();
    jMain = JsonArrayInsert(jMain, NuiWidth(AlcBuildCauldronColumn(oPC), GetNuiScaleDimension(oPC, 400.0)));
    jMain = JsonArrayInsert(jMain, AlcBuildGrimoireColumn(oPC));

    json jRoot = JsonArray();
    jRoot = JsonArrayInsert(jRoot, jTitle);
    jRoot = JsonArrayInsert(jRoot, NuiRow(jMain));

    json jWin = NuiWindow(NuiCol(jRoot),
        JsonString("Pracownia alchemiczna"),
        NuiBind(ALC_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE),
        JsonBool(TRUE));

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH)) - GetNuiScaleDimension(oPC, ALC_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - GetNuiScaleDimension(oPC, ALC_H)) / 2.0;

    int nToken = NuiCreate(oPC, jWin, ALC_WINDOW, ALC_EV_SCRIPT);
    NuiSetBind(oPC, nToken, ALC_WIN_GEOM, NuiRect(fCX, fCY, GetNuiScaleDimension(oPC, ALC_W), GetNuiScaleDimension(oPC, ALC_H)));
    NuiSetBind(oPC, nToken, ALC_BIND_LOG, JsonString("Kocioł jest zimny i cierpliwy. Dorzuć składniki i rozpal ogień."));
    AlcFeedAll(oPC, nToken);
}

void AlcOnClientEnter(object oPC)
{
    AlcCreateCharTables(oPC);
    if(AlcGetStat(oPC, ALC_STAT_INIT) == 0)
    {
        AlcLearnRecipe(oPC, ALC_STARTER_RECIPE);
        AlcAddStat(oPC, ALC_STAT_INIT, 1);
    }
}

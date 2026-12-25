#include "lib_alc_def"

void FeedAlcWindow(object oPC, int nToken);
void AlcToxTick(object oPC);

void AlcFloat(object oPC, string sMsg)
{
    FloatingTextStringOnCreature(sMsg, oPC, FALSE);
}

void AlcLog(object oPC, string sMsg)
{
    SetLocalString(oPC, ALC_LVAR_LOG, sMsg);
}

// ----------------------------------------------------------------
// State
// ----------------------------------------------------------------

void AlcInitPlayer(object oPC)
{
    AlcCreateTablesObject(oPC);
    SetLocalInt(oPC, ALC_LVAR_XP, AlcSqlGetXp(oPC));
    SetLocalInt(oPC, ALC_LVAR_TOX, AlcSqlGetTox(oPC));
    AlcLog(oPC, "Kocioł czeka. Dorzuć składniki i rozpal ogień...");

    if(!GetLocalInt(oPC, ALC_LVAR_TICKING))
    {
        SetLocalInt(oPC, ALC_LVAR_TICKING, TRUE);
        DelayCommand(ALC_TOX_TICK, AlcToxTick(oPC));
    }
}

void AlcClearSlots(object oPC)
{
    int i;
    for(i = 0; i < ALC_SLOTS; i++)
        SetLocalInt(oPC, ALC_LVAR_SLOT + IntToString(i), -1);
}

int AlcGetSlot(object oPC, int nSlot)
{
    return GetLocalInt(oPC, ALC_LVAR_SLOT + IntToString(nSlot));
}

int AlcSlotMask(object oPC)
{
    int nMask = 0;
    int i;
    for(i = 0; i < ALC_SLOTS; i++)
    {
        int nIng = AlcGetSlot(oPC, i);
        if(nIng >= 0) nMask = nMask | (1 << nIng);
    }
    return nMask;
}

int AlcCountBits(int nMask)
{
    int nCount = 0;
    while(nMask > 0)
    {
        nCount += nMask & 1;
        nMask = nMask >> 1;
    }
    return nCount;
}

int AlcSlotsFilled(object oPC)
{
    return AlcCountBits(AlcSlotMask(oPC));
}

int AlcGetRank(object oPC)
{
    return AlcRankFromXp(GetLocalInt(oPC, ALC_LVAR_XP));
}

void AlcAddXp(object oPC, int nAmount)
{
    int nOldRank = AlcGetRank(oPC);
    AlcSqlAddXp(oPC, nAmount);
    SetLocalInt(oPC, ALC_LVAR_XP, GetLocalInt(oPC, ALC_LVAR_XP) + nAmount);
    if(AlcGetRank(oPC) > nOldRank)
    {
        AlcFloat(oPC, "Twoje dłonie pewniej obejmują retortę. Zostajesz: "
            + AlcRankName(AlcGetRank(oPC)) + ".");
        PlaySound("gui_level_up");
    }
}

// ----------------------------------------------------------------
// Inventory
// ----------------------------------------------------------------

int AlcCountIngredient(object oPC, int nIng)
{
    string sTag = AlcIngTag(nIng);
    int nTotal = 0;
    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem))
    {
        if(GetTag(oItem) == sTag) nTotal += GetItemStackSize(oItem);
        oItem = GetNextItemInInventory(oPC);
    }
    return nTotal;
}

void AlcConsumeIngredient(object oPC, int nIng)
{
    object oItem = GetItemPossessedBy(oPC, AlcIngTag(nIng));
    if(!GetIsObjectValid(oItem)) return;
    int nStack = GetItemStackSize(oItem);
    if(nStack > 1) SetItemStackSize(oItem, nStack - 1);
    else DestroyObject(oItem);
}

// ----------------------------------------------------------------
// Toxicity
// ----------------------------------------------------------------

void AlcSetTox(object oPC, int nTox)
{
    if(nTox < 0) nTox = 0;
    SetLocalInt(oPC, ALC_LVAR_TOX, nTox);
    AlcSqlSetTox(oPC, nTox);
}

void AlcPoisoningCrisis(object oPC)
{
    AlcFloat(oPC, "Krew zaczyna płonąć żółcią! Eliksiry zatruły cię od środka.");
    effect eDmg = EffectDamage(d4(2), DAMAGE_TYPE_MAGICAL);
    effect eCon = EffectAbilityDecrease(ABILITY_CONSTITUTION, 2);
    effect eVfx = EffectVisualEffect(VFX_IMP_POISON_L);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eDmg, oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eVfx, oPC);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eCon, oPC, 180.0);
    AlcSetTox(oPC, ALC_TOX_WARN);
}

void AlcAddTox(object oPC, int nAmount)
{
    int nTox = GetLocalInt(oPC, ALC_LVAR_TOX) + nAmount;
    if(nTox >= ALC_TOX_MAX)
    {
        AlcPoisoningCrisis(oPC);
        return;
    }
    AlcSetTox(oPC, nTox);
    if(nTox >= ALC_TOX_WARN)
        AlcFloat(oPC, "W żyłach szumi gorzki osad... jeszcze jeden łyk i padniesz.");
}

void AlcToxTick(object oPC)
{
    if(!GetIsObjectValid(oPC))
        return;
    int nTox = GetLocalInt(oPC, ALC_LVAR_TOX);
    if(nTox > 0) AlcSetTox(oPC, nTox - ALC_TOX_DECAY);

    int nWin = NuiFindWindow(oPC, ALC_WINDOW);
    if(nWin != 0) FeedAlcWindow(oPC, nWin);

    DelayCommand(ALC_TOX_TICK, AlcToxTick(oPC));
}

// ----------------------------------------------------------------
// Brewing
// ----------------------------------------------------------------

// Returns recipe id whose ingredient set equals the mask, or -1.
int AlcFindRecipeExact(int nMask)
{
    int i;
    for(i = 0; i < ALC_RECIPE_COUNT; i++)
        if(AlcRecipeMask(i) == nMask) return i;
    return -1;
}

// Returns TRUE if some recipe shares at least two ingredients with the mask.
int AlcHasPartialMatch(int nMask)
{
    int i;
    for(i = 0; i < ALC_RECIPE_COUNT; i++)
        if(AlcCountBits(AlcRecipeMask(i) & nMask) >= 2) return TRUE;
    return FALSE;
}

// Distance to the recipe's temperature window; 0 inside, negative below, positive above.
int AlcHeatDeviation(int nRecipe, int nHeat)
{
    int nLo = AlcRecipeHeatLo(nRecipe);
    int nHi = AlcRecipeHeatHi(nRecipe);
    if(nHeat < nLo) return nHeat - nLo;
    if(nHeat > nHi) return nHeat - nHi;
    return 0;
}

int AlcRollQuality(object oPC, int nRecipe, int nHeat)
{
    int nDev = AlcHeatDeviation(nRecipe, nHeat);
    int nScore;
    if(nDev == 0)
    {
        int nMid = (AlcRecipeHeatLo(nRecipe) + AlcRecipeHeatHi(nRecipe)) / 2;
        int nOff = nHeat - nMid;
        if(nOff < 0) nOff = -nOff;
        nScore = 100 - 2 * nOff;
    }
    else
    {
        int nAbs = nDev < 0 ? -nDev : nDev;
        nScore = 60 - 2 * nAbs;
    }
    nScore += GetSkillRank(SKILL_LORE, oPC) / 2 + AlcGetRank(oPC) * 4 + Random(21) - 10;

    if(nScore >= 110) return 3;
    if(nScore >= 85)  return 2;
    if(nScore >= 50)  return 1;
    return 0;
}

void AlcCreatePotion(object oPC, int nRecipe, int nQuality)
{
    object oPotion = CreateItemOnObject(ALC_POTION_RESREF, oPC);
    if(!GetIsObjectValid(oPotion)) return;
    SetName(oPotion, AlcRecipeName(nRecipe) + " (" + AlcQualityName(nQuality) + ")");
    SetDescription(oPotion, AlcRecipeFlavor(nRecipe)
        + "\n\nJakość: " + AlcQualityName(nQuality)
        + "\nToksyczność: +" + IntToString(AlcRecipeTox(nRecipe)));
    SetLocalInt(oPotion, ALC_ITEM_RECIPE, nRecipe);
    SetLocalInt(oPotion, ALC_ITEM_QUALITY, nQuality);
}

void AlcBoilOver(object oPC, int nDev)
{
    effect eDmg = EffectDamage(d6(), DAMAGE_TYPE_FIRE);
    effect eVfx = EffectVisualEffect(VFX_IMP_FLAME_S);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eDmg, oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eVfx, oPC);
    string sWhy = nDev > 0 ? "Ogień był zbyt gwałtowny" : "Kocioł ledwo się tlił";
    AlcLog(oPC, sWhy + " - zawartość wykipiała ci na dłonie! Składniki zdawały się jednak do siebie pasować.");
}

// Wrong ingredients - sludge. Close-but-wrong sets still teach something.
void AlcBrewSludge(object oPC, int nMask)
{
    CreateItemOnObject(ALC_SLUDGE_RESREF, oPC);
    AlcAddXp(oPC, 2);
    if(AlcHasPartialMatch(nMask))
        AlcLog(oPC, "Kocioł syczy i bulgocze - czujesz, że jesteś blisko, lecz coś w mieszance zgrzyta.");
    else
        AlcLog(oPC, "Z kotła wypływa cuchnąca breja. Ta mieszanka nie ma przyszłości.");
}

void AlcBrew(object oPC, int nHeat)
{
    int nMask = AlcSlotMask(oPC);
    int nFilled = AlcCountBits(nMask);
    if(nFilled < 2)
    {
        AlcLog(oPC, "Kocioł potrzebuje co najmniej dwóch składników.");
        return;
    }

    int i;
    for(i = 0; i < ALC_ING_COUNT; i++)
    {
        if((nMask & (1 << i)) && AlcCountIngredient(oPC, i) < 1)
        {
            AlcLog(oPC, "Brakuje ci składnika: " + AlcIngName(i) + ".");
            return;
        }
    }

    for(i = 0; i < ALC_ING_COUNT; i++)
        if(nMask & (1 << i)) AlcConsumeIngredient(oPC, i);

    int nRecipe = AlcFindRecipeExact(nMask);
    if(nRecipe < 0)
    {
        AlcBrewSludge(oPC, nMask);
        AlcClearSlots(oPC);
        return;
    }

    int nDev = AlcHeatDeviation(nRecipe, nHeat);
    int nAbs = nDev < 0 ? -nDev : nDev;
    if(nAbs > ALC_BOIL_MARGIN)
    {
        AlcBoilOver(oPC, nDev);
        AlcAddXp(oPC, 2);
        AlcClearSlots(oPC);
        return;
    }

    int nQuality = AlcRollQuality(oPC, nRecipe, nHeat);
    int bNew = AlcSqlGetBestQuality(oPC, nRecipe) < 0;
    AlcSqlLearn(oPC, nRecipe);
    AlcSqlRecordBrew(oPC, nRecipe, nQuality);
    AlcCreatePotion(oPC, nRecipe, nQuality);
    AlcAddXp(oPC, 10 + 5 * nQuality);

    string sMsg = "Z kotła unosi się para: " + AlcRecipeName(nRecipe)
        + " (" + AlcQualityName(nQuality) + ").";
    if(bNew)
    {
        AlcAddXp(oPC, 25);
        sMsg = "ODKRYCIE! " + sMsg + " Receptura trafia do twojej księgi.";
        if(AlcSqlClaimFirst(nRecipe, GetName(oPC)))
        {
            SendMessageToAllDMs(GetName(oPC) + " jako pierwszy odkrył recepturę: "
                + AlcRecipeName(nRecipe));
            sMsg += " Nikt przed tobą jej nie spisał.";
        }
    }
    AlcLog(oPC, sMsg);
    AlcClearSlots(oPC);
}

// ----------------------------------------------------------------
// Grimoire / slot actions
// ----------------------------------------------------------------

void AlcPutIngredient(object oPC, int nIng)
{
    if(nIng < 0 || nIng >= ALC_ING_COUNT) return;
    if(AlcSlotMask(oPC) & (1 << nIng))
    {
        AlcLog(oPC, AlcIngName(nIng) + " już pływa w kotle.");
        return;
    }
    if(AlcCountIngredient(oPC, nIng) < 1)
    {
        AlcLog(oPC, "Nie masz już: " + AlcIngName(nIng) + ".");
        return;
    }
    int i;
    for(i = 0; i < ALC_SLOTS; i++)
    {
        if(AlcGetSlot(oPC, i) < 0)
        {
            SetLocalInt(oPC, ALC_LVAR_SLOT + IntToString(i), nIng);
            AlcLog(oPC, "Wrzucasz do kotła: " + AlcIngName(nIng) + ".");
            return;
        }
    }
    AlcLog(oPC, "Kocioł nie pomieści więcej - najpierw wyjmij któryś składnik.");
}

void AlcTakeOutSlot(object oPC, int nSlot)
{
    if(nSlot < 0 || nSlot >= ALC_SLOTS) return;
    SetLocalInt(oPC, ALC_LVAR_SLOT + IntToString(nSlot), -1);
}

// Fills the cauldron from a known recipe and returns the heat window midpoint.
int AlcLoadRecipe(object oPC, int nRecipe)
{
    if(nRecipe < 0 || nRecipe >= ALC_RECIPE_COUNT) return -1;
    if(AlcSqlGetBestQuality(oPC, nRecipe) < 0)
    {
        AlcLog(oPC, "Ta strona księgi jest jeszcze pusta.");
        return -1;
    }
    AlcClearSlots(oPC);
    int nMask = AlcRecipeMask(nRecipe);
    int nSlot = 0;
    int i;
    for(i = 0; i < ALC_ING_COUNT; i++)
    {
        if((nMask & (1 << i)) && nSlot < ALC_SLOTS)
        {
            SetLocalInt(oPC, ALC_LVAR_SLOT + IntToString(nSlot), i);
            nSlot++;
        }
    }
    AlcLog(oPC, "Przewracasz karty księgi: " + AlcRecipeName(nRecipe) + ".");
    return (AlcRecipeHeatLo(nRecipe) + AlcRecipeHeatHi(nRecipe)) / 2;
}

// ----------------------------------------------------------------
// Window
// ----------------------------------------------------------------

json BuildAlcIngredientRow(object oPC)
{
    json jBtn = NuiButton(NuiBind(ALC_BIND_ING_NAME));
    jBtn = NuiId(jBtn, ALC_BTN_ING_ROW);
    jBtn = NuiEnabled(jBtn, NuiBind(ALC_BIND_ING_ENA));
    return jBtn;
}

json BuildAlcRecipeRow(object oPC)
{
    json jBtn = NuiButton(NuiBind(ALC_BIND_REC_NAME));
    jBtn = NuiId(jBtn, ALC_BTN_REC_ROW);
    jBtn = NuiEnabled(jBtn, NuiBind(ALC_BIND_REC_ENA));

    json jInfo = NuiLabel(NuiBind(ALC_BIND_REC_INFO),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jInfo = NuiStyleForegroundColor(jInfo, NuiBind(ALC_BIND_REC_COLOR));

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jBtn);
    jCol = JsonArrayInsert(jCol, jInfo);
    return NuiGroup(NuiCol(jCol), TRUE, NUI_SCROLLBARS_NONE);
}

void CreateAlcWindow(object oPC)
{
    int nExisting = NuiFindWindow(oPC, ALC_WINDOW);
    if(nExisting != 0)
    {
        FeedAlcWindow(oPC, nExisting);
        return;
    }

    AlcInitPlayer(oPC);
    AlcClearSlots(oPC);

    float fW    = GetNuiScaleDimension(oPC, ALC_W);
    float fH    = GetNuiScaleDimension(oPC, ALC_H);
    float fBtnH = GetNuiScaleDimension(oPC, 30.0);
    float fColW = GetNuiScaleDimension(oPC, 230.0);

    json jTitle = NuiLabel(NuiBind(ALC_BIND_TITLE),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiHeight(jTitle, fBtnH);

    json jRank = NuiLabel(NuiBind(ALC_BIND_RANK),
        JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jRank = NuiWidth(jRank, GetNuiScaleDimension(oPC, 260.0));

    json jClose = NuiId(NuiButton(JsonString("X")), ALC_BTN_CLOSE);
    jClose = NuiWidth(jClose, GetNuiScaleDimension(oPC, 35.0));
    jClose = NuiHeight(jClose, fBtnH);

    json jTopRow = JsonArray();
    jTopRow = JsonArrayInsert(jTopRow, jTitle);
    jTopRow = JsonArrayInsert(jTopRow, NuiSpacer());
    jTopRow = JsonArrayInsert(jTopRow, jRank);
    jTopRow = JsonArrayInsert(jTopRow, jClose);

    json jToxLbl = NuiLabel(NuiBind(ALC_BIND_TOX_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jToxLbl = NuiWidth(jToxLbl, GetNuiScaleDimension(oPC, 170.0));
    json jToxBar = NuiProgress(NuiBind(ALC_BIND_TOX_PROG));
    jToxBar = NuiStyleForegroundColor(jToxBar, NuiBind(ALC_BIND_TOX_COLOR));
    jToxBar = NuiHeight(jToxBar, GetNuiScaleDimension(oPC, 18.0));

    json jToxRow = JsonArray();
    jToxRow = JsonArrayInsert(jToxRow, jToxLbl);
    jToxRow = JsonArrayInsert(jToxRow, jToxBar);

    // Ingredients (left)
    json jIngTmpl = JsonArrayInsert(JsonArray(),
        NuiListTemplateCell(BuildAlcIngredientRow(oPC), 0.0, TRUE));
    json jIngList = NuiList(jIngTmpl, NuiBind(ALC_BIND_ING_LEN),
        GetNuiScaleDimension(oPC, 34.0), TRUE, NUI_SCROLLBARS_Y);
    jIngList = NuiHeight(jIngList, GetNuiScaleDimension(oPC, ALC_H - 140.0));
    json jIngHdr = NuiLabel(JsonString("Składniki w sakwie"),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jIngHdr = NuiHeight(jIngHdr, GetNuiScaleDimension(oPC, 22.0));
    json jLeft = JsonArray();
    jLeft = JsonArrayInsert(jLeft, jIngHdr);
    jLeft = JsonArrayInsert(jLeft, jIngList);

    // Cauldron (middle)
    json jCauldron = JsonArray();
    json jCauHdr = NuiLabel(JsonString("Kocioł"),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jCauHdr = NuiHeight(jCauHdr, GetNuiScaleDimension(oPC, 22.0));
    jCauldron = JsonArrayInsert(jCauldron, jCauHdr);

    int i;
    for(i = 0; i < ALC_SLOTS; i++)
    {
        json jSlot = NuiButton(NuiBind(ALC_BIND_SLOT_LBL + IntToString(i)));
        jSlot = NuiId(jSlot, ALC_BTN_SLOT + IntToString(i));
        jSlot = NuiHeight(jSlot, fBtnH);
        jCauldron = JsonArrayInsert(jCauldron, jSlot);
    }

    json jHeatLbl = NuiLabel(NuiBind(ALC_BIND_HEAT_LBL),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jHeatLbl = NuiHeight(jHeatLbl, GetNuiScaleDimension(oPC, 24.0));
    json jHeat = NuiSlider(NuiBind(ALC_BIND_HEAT), JsonInt(0), JsonInt(100), JsonInt(1));
    jHeat = NuiHeight(jHeat, fBtnH);
    jCauldron = JsonArrayInsert(jCauldron, jHeatLbl);
    jCauldron = JsonArrayInsert(jCauldron, jHeat);

    json jBrew = NuiButton(JsonString("Warz"));
    jBrew = NuiId(jBrew, ALC_BTN_BREW);
    jBrew = NuiEnabled(jBrew, NuiBind(ALC_BIND_BREW_ENA));
    jBrew = NuiHeight(jBrew, GetNuiScaleDimension(oPC, 38.0));
    jCauldron = JsonArrayInsert(jCauldron, jBrew);

    json jLog = NuiGroup(NuiText(NuiBind(ALC_BIND_LOG), FALSE), TRUE, NUI_SCROLLBARS_NONE);
    jLog = NuiHeight(jLog, GetNuiScaleDimension(oPC, 170.0));
    jCauldron = JsonArrayInsert(jCauldron, jLog);

    // Grimoire (right)
    json jRecTmpl = JsonArrayInsert(JsonArray(),
        NuiListTemplateCell(BuildAlcRecipeRow(oPC), 0.0, TRUE));
    json jRecList = NuiList(jRecTmpl, NuiBind(ALC_BIND_REC_LEN),
        GetNuiScaleDimension(oPC, 62.0), TRUE, NUI_SCROLLBARS_Y);
    jRecList = NuiHeight(jRecList, GetNuiScaleDimension(oPC, ALC_H - 140.0));
    json jRecHdr = NuiLabel(JsonString("Księga receptur"),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jRecHdr = NuiHeight(jRecHdr, GetNuiScaleDimension(oPC, 22.0));
    json jRight = JsonArray();
    jRight = JsonArrayInsert(jRight, jRecHdr);
    jRight = JsonArrayInsert(jRight, jRecList);

    json jMain = JsonArray();
    jMain = JsonArrayInsert(jMain, NuiWidth(NuiCol(jLeft), fColW));
    jMain = JsonArrayInsert(jMain, NuiCol(jCauldron));
    jMain = JsonArrayInsert(jMain, NuiWidth(NuiCol(jRight), fColW));

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiRow(jTopRow));
    jCol = JsonArrayInsert(jCol, NuiRow(jToxRow));
    jCol = JsonArrayInsert(jCol, NuiRow(jMain));

    json jNui = NuiWindow(NuiCol(jCol),
        JsonBool(FALSE), NuiBind(WINDOW_GEOMETRY),
        JsonBool(FALSE), JsonBool(FALSE),
        JsonBool(FALSE), JsonBool(TRUE), JsonBool(FALSE));

    int nTk = NuiCreate(oPC, jNui, ALC_WINDOW, ALC_EV_SCRIPT);
    NuiSetBind(oPC, nTk, WINDOW_GEOMETRY, NuiRect(-1.0, -1.0, fW, fH));
    NuiSetBind(oPC, nTk, ALC_BIND_TITLE, JsonString("Kocioł Alchemika"));
    NuiSetBind(oPC, nTk, ALC_BIND_HEAT, JsonInt(50));
    NuiSetBindWatch(oPC, nTk, ALC_BIND_HEAT, TRUE);
    FeedAlcWindow(oPC, nTk);
}

string AlcHeatText(int nHeat)
{
    string sState = "ledwo tlące się węgle";
    if(nHeat >= 85) sState = "biały, gryzący żar";
    else if(nHeat >= 65) sState = "huczący płomień";
    else if(nHeat >= 40) sState = "równy, czerwony żar";
    else if(nHeat >= 20) sState = "słabe, drżące płomyki";
    return "Ogień: " + IntToString(nHeat) + " - " + sState;
}

void FeedAlcWindow(object oPC, int nToken)
{
    int nXp   = GetLocalInt(oPC, ALC_LVAR_XP);
    int nRank = AlcRankFromXp(nXp);
    string sRank = AlcRankName(nRank) + " (" + IntToString(nXp) + " dośw.)";
    NuiSetBind(oPC, nToken, ALC_BIND_RANK, JsonString(sRank));

    int nTox = GetLocalInt(oPC, ALC_LVAR_TOX);
    NuiSetBind(oPC, nToken, ALC_BIND_TOX_PROG, JsonFloat(IntToFloat(nTox) / ALC_TOX_MAX));
    NuiSetBind(oPC, nToken, ALC_BIND_TOX_LBL,
        JsonString("Toksyczność: " + IntToString(nTox) + "/" + IntToString(ALC_TOX_MAX)));
    if(nTox >= ALC_TOX_WARN)
        NuiSetBind(oPC, nToken, ALC_BIND_TOX_COLOR, NuiColor(190, 40, 40));
    else if(nTox >= ALC_TOX_WARN / 2)
        NuiSetBind(oPC, nToken, ALC_BIND_TOX_COLOR, NuiColor(200, 160, 40));
    else
        NuiSetBind(oPC, nToken, ALC_BIND_TOX_COLOR, NuiColor(90, 150, 70));

    json jIngName = JsonArray();
    json jIngEna  = JsonArray();
    int i;
    for(i = 0; i < ALC_ING_COUNT; i++)
    {
        int nCnt = AlcCountIngredient(oPC, i);
        jIngName = JsonArrayInsert(jIngName,
            JsonString(AlcIngName(i) + "  x" + IntToString(nCnt)));
        jIngEna = JsonArrayInsert(jIngEna, JsonBool(nCnt > 0));
    }
    NuiSetBind(oPC, nToken, ALC_BIND_ING_LEN, JsonInt(ALC_ING_COUNT));
    NuiSetBind(oPC, nToken, ALC_BIND_ING_NAME, jIngName);
    NuiSetBind(oPC, nToken, ALC_BIND_ING_ENA, jIngEna);

    for(i = 0; i < ALC_SLOTS; i++)
    {
        int nIng = AlcGetSlot(oPC, i);
        string sLbl = nIng >= 0 ? AlcIngName(nIng) + "  (wyjmij)" : "- pusty -";
        NuiSetBind(oPC, nToken, ALC_BIND_SLOT_LBL + IntToString(i), JsonString(sLbl));
    }

    int nHeat = JsonGetInt(NuiGetBind(oPC, nToken, ALC_BIND_HEAT));
    NuiSetBind(oPC, nToken, ALC_BIND_HEAT_LBL, JsonString(AlcHeatText(nHeat)));
    NuiSetBind(oPC, nToken, ALC_BIND_BREW_ENA, JsonBool(AlcSlotsFilled(oPC) >= 2));
    NuiSetBind(oPC, nToken, ALC_BIND_LOG, JsonString(GetLocalString(oPC, ALC_LVAR_LOG)));

    json jRecName  = JsonArray();
    json jRecInfo  = JsonArray();
    json jRecColor = JsonArray();
    json jRecEna   = JsonArray();
    for(i = 0; i < ALC_RECIPE_COUNT; i++)
    {
        int nBest = AlcSqlGetBestQuality(oPC, i);
        if(nBest < 0)
        {
            jRecName  = JsonArrayInsert(jRecName, JsonString("???"));
            jRecInfo  = JsonArrayInsert(jRecInfo, JsonString("Nieodkryta receptura"));
            jRecColor = JsonArrayInsert(jRecColor, NuiColor(120, 120, 120));
            jRecEna   = JsonArrayInsert(jRecEna, JsonBool(FALSE));
            continue;
        }
        string sInfo = "Ogień " + IntToString(AlcRecipeHeatLo(i)) + "-"
            + IntToString(AlcRecipeHeatHi(i)) + " | najlepszy: "
            + AlcQualityName(nBest) + " | uwarzono: " + IntToString(AlcSqlGetBrewed(oPC, i));
        jRecName  = JsonArrayInsert(jRecName, JsonString(AlcRecipeName(i)));
        jRecInfo  = JsonArrayInsert(jRecInfo, JsonString(sInfo));
        jRecColor = JsonArrayInsert(jRecColor, NuiColor(220, 200, 150));
        jRecEna   = JsonArrayInsert(jRecEna, JsonBool(TRUE));
    }
    NuiSetBind(oPC, nToken, ALC_BIND_REC_LEN, JsonInt(ALC_RECIPE_COUNT));
    NuiSetBind(oPC, nToken, ALC_BIND_REC_NAME, jRecName);
    NuiSetBind(oPC, nToken, ALC_BIND_REC_INFO, jRecInfo);
    NuiSetBind(oPC, nToken, ALC_BIND_REC_COLOR, jRecColor);
    NuiSetBind(oPC, nToken, ALC_BIND_REC_ENA, jRecEna);
}

// ----------------------------------------------------------------
// Potions
// ----------------------------------------------------------------

void AlcApplyPotion(object oPC, int nRecipe, int nQuality)
{
    int nPower = nQuality + 1;
    float fDur = 60.0 * nPower;
    effect eEffect;

    switch(nRecipe)
    {
        case 0:
            eEffect = EffectRegenerate(nPower, 6.0);
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEffect, oPC, fDur);
            break;
        case 1:
            eEffect = EffectACIncrease(nPower, AC_NATURAL_BONUS);
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEffect, oPC, fDur * 2.0);
            break;
        case 2:
            eEffect = EffectLinkEffects(EffectUltravision(),
                EffectSkillIncrease(SKILL_SPOT, 2 * nPower));
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEffect, oPC, fDur * 3.0);
            break;
        case 3:
            eEffect = EffectLinkEffects(EffectAbilityIncrease(ABILITY_STRENGTH, nPower),
                EffectDamageImmunityIncrease(DAMAGE_TYPE_FIRE, 15 + 10 * nPower));
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEffect, oPC, fDur);
            break;
        case 4:
            eEffect = EffectLinkEffects(EffectSavingThrowIncrease(SAVING_THROW_WILL, nPower),
                EffectDamageImmunityIncrease(DAMAGE_TYPE_COLD, 15 + 10 * nPower));
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEffect, oPC, fDur * 2.0);
            break;
        case 5:
        {
            effect eCheck = GetFirstEffect(oPC);
            while(GetIsEffectValid(eCheck))
            {
                int nType = GetEffectType(eCheck);
                if(nType == EFFECT_TYPE_POISON || nType == EFFECT_TYPE_DISEASE)
                    RemoveEffect(oPC, eCheck);
                eCheck = GetNextEffect(oPC);
            }
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectHeal(10 * nPower), oPC);
            AlcSetTox(oPC, GetLocalInt(oPC, ALC_LVAR_TOX) - 20 * nPower);
            break;
        }
    }
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_HEAD_NATURE), oPC);
}

void AlcDrinkPotion(object oPC, object oPotion)
{
    int nRecipe  = GetLocalInt(oPotion, ALC_ITEM_RECIPE);
    int nQuality = GetLocalInt(oPotion, ALC_ITEM_QUALITY);
    AlcApplyPotion(oPC, nRecipe, nQuality);

    int nTox = AlcRecipeTox(nRecipe);
    if(nQuality == 0) nTox = nTox * 3 / 2;
    if(nTox > 0) AlcAddTox(oPC, nTox);

    AlcFloat(oPC, AlcRecipeFlavor(nRecipe));
    int nWin = NuiFindWindow(oPC, ALC_WINDOW);
    if(nWin != 0) FeedAlcWindow(oPC, nWin);
}

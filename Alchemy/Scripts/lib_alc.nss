#include "lib_alc_def"

void FeedAlcWindow(object oPC, int nToken);

void AlcFloat(object oPC, string sMsg)
{
    string sFull = "[Tygiel] " + sMsg;
    FloatingTextStringOnCreature(sFull, oPC, FALSE, FALSE);
    SendMessageToPC(oPC, sFull);
}

void AlcSetLog(object oPC, string sMsg)
{
    SetLocalString(oPC, ALC_LVAR_LOG, sMsg);
}

// ----------------------------------------------------------------
// Rank
// ----------------------------------------------------------------

int AlcRankFromBrews(int nBrews)
{
    int nRank = 1;
    int i;
    for(i = 2; i <= ALC_RANK_COUNT; i++)
    {
        if(nBrews >= AlcRankBrewsReq(i)) nRank = i;
    }
    return nRank;
}

int AlcGetRank(object oPC)
{
    return AlcRankFromBrews(AlcGetBrewsOk(oPC));
}

// ----------------------------------------------------------------
// Ingredient items
// ----------------------------------------------------------------

string AlcIngTag(int nIng)
{
    return ALC_ING_TAG_PREFIX + IntToString(nIng);
}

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

void AlcConsumeOne(object oItem)
{
    int nStack = GetItemStackSize(oItem);
    if(nStack > 1) SetItemStackSize(oItem, nStack - 1);
    else           DestroyObject(oItem);
}

void AlcConsumeIngredient(object oPC, int nIng)
{
    string sTag = AlcIngTag(nIng);
    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem))
    {
        if(GetTag(oItem) == sTag)
        {
            AlcConsumeOne(oItem);
            return;
        }
        oItem = GetNextItemInInventory(oPC);
    }
}

void AlcGiveIngredient(object oPC, int nIng, int nAmount)
{
    object oItem = CreateItemOnObject(ALC_ING_BLUEPRINT, oPC, nAmount);
    if(!GetIsObjectValid(oItem)) return;
    SetTag(oItem, AlcIngTag(nIng));
    SetName(oItem, AlcIngName(nIng));
    SetDescription(oItem, "Skladnik alchemiczny. " + AlcIngAspectText(nIng) + ".");
}

// ----------------------------------------------------------------
// Slots
// ----------------------------------------------------------------

int AlcGetSlot(object oPC, int nSlot)
{
    string sVar = ALC_LVAR_SLOT_PREFIX + IntToString(nSlot);
    if(!GetLocalInt(oPC, sVar + "_SET")) return -1;
    return GetLocalInt(oPC, sVar);
}

void AlcSetSlot(object oPC, int nSlot, int nIng)
{
    string sVar = ALC_LVAR_SLOT_PREFIX + IntToString(nSlot);
    if(nIng < 0)
    {
        DeleteLocalInt(oPC, sVar);
        DeleteLocalInt(oPC, sVar + "_SET");
        return;
    }
    SetLocalInt(oPC, sVar, nIng);
    SetLocalInt(oPC, sVar + "_SET", TRUE);
}

void AlcClearSlots(object oPC)
{
    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++) AlcSetSlot(oPC, i, -1);
}

int AlcSlotsFilled(object oPC)
{
    int n = 0;
    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        if(AlcGetSlot(oPC, i) >= 0) n++;
    }
    return n;
}

int AlcSlotUsage(object oPC, int nIng)
{
    int n = 0;
    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        if(AlcGetSlot(oPC, i) == nIng) n++;
    }
    return n;
}

int AlcSumAspect(object oPC, int nAspect)
{
    int nSum = 0;
    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        int nIng = AlcGetSlot(oPC, i);
        if(nIng >= 0) nSum += AlcIngAspect(nIng, nAspect);
    }
    return nSum;
}

// ----------------------------------------------------------------
// Recipe matching
// ----------------------------------------------------------------

// The most demanding recipe whose requirements are all met wins, so a
// Vitae+Venom blend becomes an antidote rather than a plain healing draught.
int AlcMatchRecipe(object oPC)
{
    int nBest = ALC_REC_NONE;
    int nBestScore = 0;
    int r;
    for(r = 0; r < ALC_REC_COUNT; r++)
    {
        int nScore = 0;
        int bOk = TRUE;
        int a;
        for(a = 0; a < ALC_ASP_COUNT; a++)
        {
            int nReq = AlcRecipeReq(r, a);
            if(nReq <= 0) continue;
            if(AlcSumAspect(oPC, a) < nReq) bOk = FALSE;
            nScore += nReq;
        }
        if(bOk && nScore > nBestScore)
        {
            nBest = r;
            nBestScore = nScore;
        }
    }
    return nBest;
}

int AlcRecipeSurplus(object oPC, int nRecipe)
{
    int nSurplus = 0;
    int a;
    for(a = 0; a < ALC_ASP_COUNT; a++)
    {
        int nReq = AlcRecipeReq(nRecipe, a);
        if(nReq <= 0) continue;
        nSurplus += AlcSumAspect(oPC, a) - nReq;
    }
    return nSurplus;
}

// ----------------------------------------------------------------
// Potions
// ----------------------------------------------------------------

void AlcStripItemProperties(object oItem)
{
    itemproperty ip = GetFirstItemProperty(oItem);
    while(GetIsItemPropertyValid(ip))
    {
        RemoveItemProperty(oItem, ip);
        ip = GetFirstItemProperty(oItem);
    }
}

object AlcCreatePotion(object oPC, int nRecipe, int nQuality)
{
    object oPot = CreateItemOnObject(ALC_POTION_BLUEPRINT, oPC, 1);
    if(!GetIsObjectValid(oPot)) return OBJECT_INVALID;

    AlcStripItemProperties(oPot);
    AddItemProperty(DURATION_TYPE_PERMANENT,
        ItemPropertyCastSpell(IP_CONST_CASTSPELL_UNIQUE_POWER_SELF_ONLY,
            IP_CONST_CASTSPELL_NUMUSES_UNLIMITED_USE), oPot);

    SetTag(oPot, ALC_POTION_TAG_PREFIX + IntToString(nRecipe) + "_" + IntToString(nQuality));
    SetName(oPot, AlcRecipeName(nRecipe) + " (" + AlcQualityName(nQuality) + ")");
    SetDescription(oPot, AlcRecipeEffectText(nRecipe)
        + " Kazdy lyk obciaza cialo toksynami alchemicznymi.");
    return oPot;
}

void AlcRemoveAilments(object oPC)
{
    effect e = GetFirstEffect(oPC);
    while(GetIsEffectValid(e))
    {
        int nType = GetEffectType(e);
        if(nType == EFFECT_TYPE_POISON || nType == EFFECT_TYPE_DISEASE)
            RemoveEffect(oPC, e);
        e = GetNextEffect(oPC);
    }
}

int AlcDamageBonusForQuality(int nQuality)
{
    if(nQuality >= ALC_Q_FINE)   return DAMAGE_BONUS_1d8;
    if(nQuality == ALC_Q_COMMON) return DAMAGE_BONUS_1d6;
    return DAMAGE_BONUS_1d4;
}

void AlcApplyPotionEffect(object oPC, int nRecipe, int nQ)
{
    effect eFx;
    switch(nRecipe)
    {
        case ALC_REC_HEAL:
        {
            int nPct = 15 + 10 * nQ;
            int nHeal = (GetMaxHitPoints(oPC) * nPct) / 100;
            if(nHeal < 1) nHeal = 1;
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectHeal(nHeal), oPC);
            ApplyEffectToObject(DURATION_TYPE_INSTANT,
                EffectVisualEffect(VFX_IMP_HEALING_M), oPC);
            return;
        }
        case ALC_REC_ANTIDOTE:
        {
            AlcRemoveAilments(oPC);
            ApplyEffectToObject(DURATION_TYPE_INSTANT,
                EffectVisualEffect(VFX_IMP_REMOVE_CONDITION), oPC);
            if(nQ >= ALC_Q_COMMON)
            {
                eFx = EffectLinkEffects(EffectImmunity(IMMUNITY_TYPE_POISON),
                                        EffectImmunity(IMMUNITY_TYPE_DISEASE));
                ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                    ExtraordinaryEffect(eFx), oPC, ALC_EFFECT_DURATION * nQ);
            }
            return;
        }
        case ALC_REC_FIREOIL:
        {
            eFx = EffectDamageIncrease(AlcDamageBonusForQuality(nQ), DAMAGE_TYPE_FIRE);
            ApplyEffectToObject(DURATION_TYPE_INSTANT,
                EffectVisualEffect(VFX_IMP_FLAME_S), oPC);
            break;
        }
        case ALC_REC_VENOM:
        {
            eFx = EffectLinkEffects(
                EffectDamageIncrease(AlcDamageBonusForQuality(nQ), DAMAGE_TYPE_ACID),
                EffectAttackIncrease(nQ));
            ApplyEffectToObject(DURATION_TYPE_INSTANT,
                EffectVisualEffect(VFX_IMP_ACID_S), oPC);
            break;
        }
        case ALC_REC_SHADE:
        {
            eFx = EffectLinkEffects(EffectSkillIncrease(SKILL_MOVE_SILENTLY, 4 * nQ),
                                    EffectSkillIncrease(SKILL_HIDE, 4 * nQ));
            eFx = EffectLinkEffects(eFx, EffectConcealment(10 * nQ));
            ApplyEffectToObject(DURATION_TYPE_INSTANT,
                EffectVisualEffect(VFX_IMP_HEAD_EVIL), oPC);
            break;
        }
        case ALC_REC_BERSERK:
        {
            eFx = EffectLinkEffects(EffectAbilityIncrease(ABILITY_STRENGTH, 1 + nQ),
                                    EffectTemporaryHitpoints(10 * nQ));
            eFx = EffectLinkEffects(eFx, EffectACDecrease(2));
            ApplyEffectToObject(DURATION_TYPE_INSTANT,
                EffectVisualEffect(VFX_IMP_DEATH), oPC);
            break;
        }
        default:
            return;
    }
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, ExtraordinaryEffect(eFx), oPC,
        ALC_EFFECT_DURATION);
}

void AlcRefreshWindow(object oPC)
{
    int nTk = NuiFindWindow(oPC, ALC_WINDOW);
    if(nTk != 0) FeedAlcWindow(oPC, nTk);
}

// Toxicity decays with wall-clock time, so the open window re-reads it periodically.
void AlcTickWindow(object oPC, int nToken)
{
    if(!GetIsObjectValid(oPC)) return;
    if(NuiFindWindow(oPC, ALC_WINDOW) != nToken) return;
    FeedAlcWindow(oPC, nToken);
    DelayCommand(ALC_TICK_S, AlcTickWindow(oPC, nToken));
}

void AlcAddToxicity(object oPC, int nAmount)
{
    int nTox = AlcGetToxicity(oPC, ALC_TOX_DECAY_S) + nAmount;
    if(nTox > ALC_TOX_MAX)
    {
        nTox = ALC_TOX_MAX;
        effect eSick = EffectLinkEffects(
            EffectAbilityDecrease(ABILITY_CONSTITUTION, 2),
            EffectAbilityDecrease(ABILITY_DEXTERITY, 2));
        ApplyEffectToObject(DURATION_TYPE_TEMPORARY, ExtraordinaryEffect(eSick),
            oPC, ALC_OVERDOSE_DURATION);
        ApplyEffectToObject(DURATION_TYPE_INSTANT,
            EffectVisualEffect(VFX_IMP_POISON_S), oPC);
        AlcFloat(oPC, "Zoladek skreca sie w supel. Krew cuchnie siarka - przedawkowales(as) toksyny.");
    }
    AlcSetToxicity(oPC, nTox);
}

void AlcDrinkPotion(object oPC, object oItem)
{
    string sTag = GetTag(oItem);
    if(GetStringLeft(sTag, GetStringLength(ALC_POTION_TAG_PREFIX)) != ALC_POTION_TAG_PREFIX) return;

    int nBase   = GetStringLength(ALC_POTION_TAG_PREFIX);
    int nRecipe = StringToInt(GetSubString(sTag, nBase, 1));
    int nQ      = StringToInt(GetSubString(sTag, nBase + 2, 1));
    if(nRecipe < 0 || nRecipe >= ALC_REC_COUNT) return;

    AlcConsumeOne(oItem);
    AlcApplyPotionEffect(oPC, nRecipe, nQ);
    AlcAddToxicity(oPC, ALC_TOX_PER_POTION);
    AlcFloat(oPC, "Wypijasz " + AlcRecipeName(nRecipe) + ". Smak popiolu zostaje na jezyku.");
    AlcRefreshWindow(oPC);
}

// ----------------------------------------------------------------
// Slot actions
// ----------------------------------------------------------------

void AlcAddIngredient(object oPC, int nIng)
{
    if(nIng < 0 || nIng >= ALC_ING_COUNT) return;

    int nFree = -1;
    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        if(AlcGetSlot(oPC, i) < 0)
        {
            nFree = i;
            break;
        }
    }
    if(nFree < 0)
    {
        AlcFloat(oPC, "Tygiel jest pelny.");
        return;
    }
    if(AlcCountIngredient(oPC, nIng) <= AlcSlotUsage(oPC, nIng))
    {
        AlcFloat(oPC, "Nie masz wiecej: " + AlcIngName(nIng) + ".");
        return;
    }

    AlcSetSlot(oPC, nFree, nIng);
    AlcRefreshWindow(oPC);
}

void AlcRemoveSlot(object oPC, int nSlot)
{
    if(nSlot < 0 || nSlot >= ALC_SLOT_COUNT) return;
    AlcSetSlot(oPC, nSlot, -1);
    AlcRefreshWindow(oPC);
}

// ----------------------------------------------------------------
// Brewing
// ----------------------------------------------------------------

void AlcFailBrew(object oPC, string sWhy)
{
    AlcCountBrew(oPC, FALSE);
    ApplyEffectToObject(DURATION_TYPE_INSTANT,
        EffectDamage(d4(), DAMAGE_TYPE_ACID), oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT,
        EffectVisualEffect(VFX_FNF_SMOKE_PUFF), oPC);
    AlcSetLog(oPC, sWhy);
    AlcFloat(oPC, sWhy);
}

void AlcBrew(object oPC)
{
    if(AlcSlotsFilled(oPC) < ALC_MIN_INGREDIENTS)
    {
        AlcFloat(oPC, "Wrzuc do tygla co najmniej dwa skladniki.");
        return;
    }

    int i;
    for(i = 0; i < ALC_ING_COUNT; i++)
    {
        if(AlcCountIngredient(oPC, i) < AlcSlotUsage(oPC, i))
        {
            AlcClearSlots(oPC);
            AlcFloat(oPC, "Czegos brakuje w sakwie. Tygiel zostaje oproznione.");
            AlcRefreshWindow(oPC);
            return;
        }
    }

    int nRecipe  = AlcMatchRecipe(oPC);
    int nSurplus = 0;
    if(nRecipe != ALC_REC_NONE) nSurplus = AlcRecipeSurplus(oPC, nRecipe);

    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        int nIng = AlcGetSlot(oPC, i);
        if(nIng >= 0) AlcConsumeIngredient(oPC, nIng);
    }
    AlcClearSlots(oPC);

    int nRank = AlcGetRank(oPC);

    if(nRecipe == ALC_REC_NONE)
    {
        AlcFailBrew(oPC, "Mieszanka burzy sie i syczy, po czym zamienia sie w cuchnaca brej.");
        AlcRefreshWindow(oPC);
        return;
    }

    int nFailPct = 40 - nRank * 8;
    if(nFailPct < 5) nFailPct = 5;
    if(d100() <= nFailPct)
    {
        AlcFailBrew(oPC, "Tygiel pluje czarnym dymem. Wywar sie zwarzyl.");
        AlcRefreshWindow(oPC);
        return;
    }

    if(nSurplus > 3) nSurplus = 3;
    int nScore = d6() + nRank + nSurplus;
    int nQuality = ALC_Q_POOR;
    if(nScore >= 9)      nQuality = ALC_Q_FINE;
    else if(nScore >= 5) nQuality = ALC_Q_COMMON;

    object oPot = AlcCreatePotion(oPC, nRecipe, nQuality);
    if(!GetIsObjectValid(oPot))
    {
        AlcFloat(oPC, "Fiolka peka w twoich dloniach.");
        return;
    }

    int nOldRank = nRank;
    AlcCountBrew(oPC, TRUE);
    int bNew = AlcRecordBrew(oPC, nRecipe, nQuality);

    string sMsg = "Z tygla wyplywa: " + AlcRecipeName(nRecipe)
        + " (" + AlcQualityName(nQuality) + ").";
    if(bNew)
    {
        string sFirst = AlcWorldDiscoverer(nRecipe);
        if(sFirst == "")
        {
            AlcWorldRecordDiscovery(nRecipe, GetName(oPC));
            sMsg += " Nikt przed toba nie poznal tej receptury!";
        }
        else
        {
            sMsg += " Odkrywasz nowa recepture. Przed toba dokonal tego: " + sFirst + ".";
        }
    }
    if(AlcGetRank(oPC) > nOldRank)
    {
        sMsg += " Twoja reka staje sie pewniejsza: " + AlcRankName(AlcGetRank(oPC)) + ".";
    }

    ApplyEffectToObject(DURATION_TYPE_INSTANT,
        EffectVisualEffect(VFX_IMP_HEAD_NATURE), oPC);
    AlcSetLog(oPC, sMsg);
    AlcFloat(oPC, sMsg);
    AlcRefreshWindow(oPC);
}

// ----------------------------------------------------------------
// Herb gathering
// ----------------------------------------------------------------

void AlcGatherHerb(object oPC, object oPatch)
{
    if(GetLocalInt(oPatch, "ALC_PICKED"))
    {
        AlcFloat(oPC, "Ktos juz tu wyrwal wszystko, co wartowalo.");
        return;
    }

    int nIng = GetLocalInt(oPatch, "ALC_HERB_ID") - 1;
    if(nIng < 0 || nIng >= ALC_ING_COUNT) nIng = Random(ALC_ING_COUNT);
    int nAmount = 1 + Random(2);

    AlcGiveIngredient(oPC, nIng, nAmount);
    AlcFloat(oPC, "Zbierasz: " + AlcIngName(nIng) + " x" + IntToString(nAmount) + ".");

    SetLocalInt(oPatch, "ALC_PICKED", TRUE);
    DelayCommand(300.0, DeleteLocalInt(oPatch, "ALC_PICKED"));
}

// ----------------------------------------------------------------
// UI
// ----------------------------------------------------------------

json AlcBuildIngredientRow(object oPC)
{
    json jName = NuiLabel(NuiBind(ALC_BIND_ING_NAME),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jName = NuiWidth(jName, GetNuiScaleDimension(oPC, 150.0));

    json jAsp = NuiLabel(NuiBind(ALC_BIND_ING_ASP),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jAsp = NuiWidth(jAsp, GetNuiScaleDimension(oPC, 230.0));

    json jHave = NuiLabel(NuiBind(ALC_BIND_ING_HAVE),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jHave = NuiWidth(jHave, GetNuiScaleDimension(oPC, 50.0));

    json jBtn = NuiId(NuiButton(JsonString("Dodaj")), ALC_BTN_ADD);
    jBtn = NuiEnabled(jBtn, NuiBind(ALC_BIND_ING_ENA));
    jBtn = NuiWidth(jBtn, GetNuiScaleDimension(oPC, 80.0));

    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, jName);
    jRow = JsonArrayInsert(jRow, jAsp);
    jRow = JsonArrayInsert(jRow, jHave);
    jRow = JsonArrayInsert(jRow, jBtn);
    return NuiGroup(NuiRow(jRow), FALSE, NUI_SCROLLBARS_NONE);
}

json AlcBuildSlotRow(object oPC)
{
    json jName = NuiLabel(NuiBind(ALC_BIND_SLOT_NAME),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));

    json jBtn = NuiId(NuiButton(JsonString("Wyjmij")), ALC_BTN_REMOVE);
    jBtn = NuiEnabled(jBtn, NuiBind(ALC_BIND_SLOT_ENA));
    jBtn = NuiWidth(jBtn, GetNuiScaleDimension(oPC, 80.0));

    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, jName);
    jRow = JsonArrayInsert(jRow, jBtn);
    return NuiGroup(NuiRow(jRow), FALSE, NUI_SCROLLBARS_NONE);
}

json AlcBuildRecipeRow(object oPC)
{
    json jName = NuiLabel(NuiBind(ALC_BIND_REC_NAME),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jName = NuiWidth(jName, GetNuiScaleDimension(oPC, 230.0));

    json jDesc = NuiLabel(NuiBind(ALC_BIND_REC_DESC),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));

    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, jName);
    jRow = JsonArrayInsert(jRow, jDesc);
    return NuiGroup(NuiRow(jRow), TRUE, NUI_SCROLLBARS_NONE);
}

json AlcBoundList(object oPC, json jRowCell, string sLenBind, float fRowH, float fListH)
{
    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jRowCell, 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind(sLenBind),
        GetNuiScaleDimension(oPC, fRowH), TRUE, NUI_SCROLLBARS_NONE);
    jList = NuiHeight(jList, GetNuiScaleDimension(oPC, fListH));
    return jList;
}

json AlcHeader(object oPC, string sBindOrText, int bBind, float fH)
{
    json jLbl;
    if(bBind) jLbl = NuiLabel(NuiBind(sBindOrText), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    else      jLbl = NuiLabel(JsonString(sBindOrText), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    return NuiHeight(jLbl, GetNuiScaleDimension(oPC, fH));
}

void CreateAlcWindow(object oPC)
{
    int nExisting = NuiFindWindow(oPC, ALC_WINDOW);
    if(nExisting != 0)
    {
        FeedAlcWindow(oPC, nExisting);
        return;
    }

    AlcCreateCharTables(oPC);
    AlcClearSlots(oPC);
    DeleteLocalString(oPC, ALC_LVAR_LOG);

    float fW    = GetNuiScaleDimension(oPC, ALC_W);
    float fH    = GetNuiScaleDimension(oPC, ALC_H);
    float fBtnH = GetNuiScaleDimension(oPC, 30.0);

    json jClose = NuiId(NuiButton(JsonString("X")), ALC_BTN_CLOSE);
    jClose = NuiWidth(jClose, GetNuiScaleDimension(oPC, 35.0));
    jClose = NuiHeight(jClose, fBtnH);

    json jTopRow = JsonArray();
    jTopRow = JsonArrayInsert(jTopRow, AlcHeader(oPC, ALC_BIND_TITLE, TRUE, 30.0));
    jTopRow = JsonArrayInsert(jTopRow, NuiSpacer());
    jTopRow = JsonArrayInsert(jTopRow, jClose);

    json jProg = NuiProgress(NuiBind(ALC_BIND_TOX_PROG));
    jProg = NuiStyleForegroundColor(jProg, NuiBind(ALC_BIND_TOX_COLOR));
    jProg = NuiWidth(jProg, GetNuiScaleDimension(oPC, 260.0));
    jProg = NuiHeight(jProg, GetNuiScaleDimension(oPC, 22.0));

    json jToxLbl = AlcHeader(oPC, ALC_BIND_TOX_LBL, TRUE, 22.0);
    jToxLbl = NuiWidth(jToxLbl, GetNuiScaleDimension(oPC, 180.0));

    json jToxRow = JsonArray();
    jToxRow = JsonArrayInsert(jToxRow, jToxLbl);
    jToxRow = JsonArrayInsert(jToxRow, jProg);

    json jBrew = NuiId(NuiButton(JsonString("Warz")), ALC_BTN_BREW);
    jBrew = NuiEnabled(jBrew, NuiBind(ALC_BIND_BREW_ENA));
    jBrew = NuiWidth(jBrew, GetNuiScaleDimension(oPC, 160.0));
    jBrew = NuiHeight(jBrew, fBtnH);

    json jClear = NuiId(NuiButton(JsonString("Opusc tygiel")), ALC_BTN_CLEAR);
    jClear = NuiWidth(jClear, GetNuiScaleDimension(oPC, 160.0));
    jClear = NuiHeight(jClear, fBtnH);

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());
    jBtnRow = JsonArrayInsert(jBtnRow, jBrew);
    jBtnRow = JsonArrayInsert(jBtnRow, jClear);
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiRow(jTopRow));
    jCol = JsonArrayInsert(jCol, AlcHeader(oPC, ALC_BIND_RANK_LBL, TRUE, 24.0));
    jCol = JsonArrayInsert(jCol, NuiRow(jToxRow));
    jCol = JsonArrayInsert(jCol, AlcHeader(oPC, "Skladniki w sakwie:", FALSE, 24.0));
    jCol = JsonArrayInsert(jCol, AlcBoundList(oPC, AlcBuildIngredientRow(oPC),
        ALC_BIND_ING_LEN, 34.0, 34.0 * ALC_ING_COUNT + 6.0));
    jCol = JsonArrayInsert(jCol, AlcHeader(oPC, "W tyglu:", FALSE, 24.0));
    jCol = JsonArrayInsert(jCol, AlcBoundList(oPC, AlcBuildSlotRow(oPC),
        ALC_BIND_SLOT_LEN, 34.0, 34.0 * ALC_SLOT_COUNT + 6.0));
    jCol = JsonArrayInsert(jCol, AlcHeader(oPC, ALC_BIND_PREVIEW, TRUE, 40.0));
    jCol = JsonArrayInsert(jCol, NuiRow(jBtnRow));
    jCol = JsonArrayInsert(jCol, AlcHeader(oPC, ALC_BIND_LOG, TRUE, 44.0));
    jCol = JsonArrayInsert(jCol, AlcHeader(oPC, "Kodeks receptur:", FALSE, 24.0));
    jCol = JsonArrayInsert(jCol, AlcBoundList(oPC, AlcBuildRecipeRow(oPC),
        ALC_BIND_REC_LEN, 44.0, 44.0 * ALC_REC_COUNT + 6.0));

    json jNui = NuiWindow(NuiCol(jCol),
        JsonBool(FALSE), NuiBind(WINDOW_GEOMETRY),
        JsonBool(FALSE), JsonBool(FALSE),
        JsonBool(FALSE), JsonBool(TRUE), JsonBool(FALSE));

    int nTk = NuiCreate(oPC, jNui, ALC_WINDOW, ALC_EV_SCRIPT);
    NuiSetBind(oPC, nTk, WINDOW_GEOMETRY, NuiRect(-1.0, -1.0, fW, fH));
    NuiSetBind(oPC, nTk, ALC_BIND_TITLE, JsonString("Tygiel Alchemika"));
    NuiSetBind(oPC, nTk, ALC_BIND_ING_LEN, JsonInt(ALC_ING_COUNT));
    NuiSetBind(oPC, nTk, ALC_BIND_SLOT_LEN, JsonInt(ALC_SLOT_COUNT));
    NuiSetBind(oPC, nTk, ALC_BIND_REC_LEN, JsonInt(ALC_REC_COUNT));

    FeedAlcWindow(oPC, nTk);
    DelayCommand(ALC_TICK_S, AlcTickWindow(oPC, nTk));
}

json AlcToxColor(int nTox)
{
    if(nTox >= 80) return NuiColor(190, 40, 40);
    if(nTox >= 50) return NuiColor(220, 150, 40);
    return NuiColor(110, 170, 80);
}

void FeedAlcWindow(object oPC, int nToken)
{
    int nBrews = AlcGetBrewsOk(oPC);
    int nRank  = AlcRankFromBrews(nBrews);
    string sRank = "Ranga: " + AlcRankName(nRank) + "  (udane warzenia: " + IntToString(nBrews) + ")";
    if(nRank < ALC_RANK_COUNT)
    {
        sRank += " - nastepna ranga po " + IntToString(AlcRankBrewsReq(nRank + 1));
    }
    NuiSetBind(oPC, nToken, ALC_BIND_RANK_LBL, JsonString(sRank));

    int nTox = AlcGetToxicity(oPC, ALC_TOX_DECAY_S);
    NuiSetBind(oPC, nToken, ALC_BIND_TOX_PROG, JsonFloat(IntToFloat(nTox) / ALC_TOX_MAX));
    NuiSetBind(oPC, nToken, ALC_BIND_TOX_COLOR, AlcToxColor(nTox));
    NuiSetBind(oPC, nToken, ALC_BIND_TOX_LBL,
        JsonString("Toksyny: " + IntToString(nTox) + " / " + IntToString(ALC_TOX_MAX)));

    int nFilled = AlcSlotsFilled(oPC);

    json jNames = JsonArray();
    json jAsp   = JsonArray();
    json jHave  = JsonArray();
    json jEna   = JsonArray();
    int i;
    for(i = 0; i < ALC_ING_COUNT; i++)
    {
        int nHave = AlcCountIngredient(oPC, i);
        jNames = JsonArrayInsert(jNames, JsonString(AlcIngName(i)));
        jAsp   = JsonArrayInsert(jAsp,   JsonString(AlcIngAspectText(i)));
        jHave  = JsonArrayInsert(jHave,  JsonString("x" + IntToString(nHave)));
        jEna   = JsonArrayInsert(jEna,   JsonBool(nHave > AlcSlotUsage(oPC, i)
                                                  && nFilled < ALC_SLOT_COUNT));
    }
    NuiSetBind(oPC, nToken, ALC_BIND_ING_NAME, jNames);
    NuiSetBind(oPC, nToken, ALC_BIND_ING_ASP,  jAsp);
    NuiSetBind(oPC, nToken, ALC_BIND_ING_HAVE, jHave);
    NuiSetBind(oPC, nToken, ALC_BIND_ING_ENA,  jEna);

    json jSlotNames = JsonArray();
    json jSlotEna   = JsonArray();
    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        int nIng = AlcGetSlot(oPC, i);
        if(nIng < 0)
        {
            jSlotNames = JsonArrayInsert(jSlotNames, JsonString("(puste)"));
            jSlotEna   = JsonArrayInsert(jSlotEna, JsonBool(FALSE));
        }
        else
        {
            jSlotNames = JsonArrayInsert(jSlotNames, JsonString(AlcIngName(nIng)));
            jSlotEna   = JsonArrayInsert(jSlotEna, JsonBool(TRUE));
        }
    }
    NuiSetBind(oPC, nToken, ALC_BIND_SLOT_NAME, jSlotNames);
    NuiSetBind(oPC, nToken, ALC_BIND_SLOT_ENA,  jSlotEna);

    string sPreview;
    if(nFilled == 0)
    {
        sPreview = "Tygiel jest zimny i pusty.";
    }
    else
    {
        sPreview = "";
        int a;
        for(a = 0; a < ALC_ASP_COUNT; a++)
        {
            int nSum = AlcSumAspect(oPC, a);
            if(nSum > 0)
            {
                if(sPreview != "") sPreview += ", ";
                sPreview += AlcAspectName(a) + " " + IntToString(nSum);
            }
        }
        int nMatch = AlcMatchRecipe(oPC);
        if(nMatch == ALC_REC_NONE)
            sPreview += ". Mieszanka nie zdradza zadnej mocy.";
        else if(AlcIsKnown(oPC, nMatch))
            sPreview += ". Wywar: " + AlcRecipeName(nMatch) + ".";
        else
            sPreview += ". Cos nieznanego zaczyna sie w niej rodzic...";
    }
    NuiSetBind(oPC, nToken, ALC_BIND_PREVIEW, JsonString(sPreview));
    NuiSetBind(oPC, nToken, ALC_BIND_BREW_ENA, JsonBool(nFilled >= ALC_MIN_INGREDIENTS));
    NuiSetBind(oPC, nToken, ALC_BIND_LOG, JsonString(GetLocalString(oPC, ALC_LVAR_LOG)));

    json jRecName = JsonArray();
    json jRecDesc = JsonArray();
    for(i = 0; i < ALC_REC_COUNT; i++)
    {
        if(AlcIsKnown(oPC, i))
        {
            jRecName = JsonArrayInsert(jRecName, JsonString(AlcRecipeName(i)
                + " [" + AlcQualityName(AlcGetBestQuality(oPC, i)) + "]"));
            jRecDesc = JsonArrayInsert(jRecDesc, JsonString(AlcRecipeEffectText(i)
                + " Odkrywca: " + AlcWorldDiscoverer(i)));
        }
        else
        {
            jRecName = JsonArrayInsert(jRecName, JsonString("???"));
            jRecDesc = JsonArrayInsert(jRecDesc, JsonString(AlcRecipeHint(i)));
        }
    }
    NuiSetBind(oPC, nToken, ALC_BIND_REC_NAME, jRecName);
    NuiSetBind(oPC, nToken, ALC_BIND_REC_DESC, jRecDesc);
}

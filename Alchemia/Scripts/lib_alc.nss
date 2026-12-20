#include "lib_alc_data"
#include "sql_alc"

void FeedAlcWindow(object oPC, int nToken);
void AlcTick(object oPC, int nToken);

void AlcMsg(object oPC, string sMsg)
{
    string sFull = "[Alchemia] " + sMsg;
    FloatingTextStringOnCreature(sFull, oPC, FALSE, FALSE);
    SendMessageToPC(oPC, sFull);
}

int AlcLevelForXp(int nXp)
{
    int nLvl = 1;
    while(nLvl < ALC_MAX_LEVEL && nXp >= 40 * nLvl * nLvl)
        nLvl++;
    return nLvl;
}

// ----------------------------------------------------------------
// Inventory + cauldron slots
// ----------------------------------------------------------------

int AlcIngIdFromTag(string sTag)
{
    int nPrefix = GetStringLength(ALC_TAG_PREFIX);
    if(GetStringLeft(sTag, nPrefix) != ALC_TAG_PREFIX) return -1;
    int i;
    for(i = 0; i < ALC_ING_COUNT; i++)
    {
        if(AlcIngTag(i) == sTag) return i;
    }
    return -1;
}

json AlcScanIngredients(object oPC)
{
    json jCounts = JsonArray();
    int i;
    for(i = 0; i < ALC_ING_COUNT; i++)
        jCounts = JsonArrayInsert(jCounts, JsonInt(0));

    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem))
    {
        int nId = AlcIngIdFromTag(GetTag(oItem));
        if(nId >= 0)
        {
            int nHave = JsonGetInt(JsonArrayGet(jCounts, nId)) + GetItemStackSize(oItem);
            jCounts = JsonArraySet(jCounts, nId, JsonInt(nHave));
        }
        oItem = GetNextItemInInventory(oPC);
    }
    return jCounts;
}

// Retags a single-item stack before destroying it: DestroyObject is deferred,
// so a second take in the same script would otherwise hit the same item.
int AlcTakeIngredient(object oPC, int nIng)
{
    string sTag = AlcIngTag(nIng);
    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem))
    {
        if(GetTag(oItem) == sTag)
        {
            int nStack = GetItemStackSize(oItem);
            if(nStack > 1)
            {
                SetItemStackSize(oItem, nStack - 1);
            }
            else
            {
                SetTag(oItem, "alc_spent");
                DestroyObject(oItem);
            }
            return TRUE;
        }
        oItem = GetNextItemInInventory(oPC);
    }
    return FALSE;
}

json AlcGetSlots(object oPC)
{
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    if(JsonGetType(jSlots) == JSON_TYPE_ARRAY) return jSlots;

    jSlots = JsonArray();
    int i;
    for(i = 0; i < ALC_SLOTS; i++)
        jSlots = JsonArrayInsert(jSlots, JsonInt(-1));
    return jSlots;
}

int AlcSlotUse(json jSlots, int nIng)
{
    int nUse = 0;
    int i;
    for(i = 0; i < ALC_SLOTS; i++)
    {
        if(JsonGetInt(JsonArrayGet(jSlots, i)) == nIng) nUse++;
    }
    return nUse;
}

int AlcSlotsFilled(json jSlots)
{
    int nFilled = 0;
    int i;
    for(i = 0; i < ALC_SLOTS; i++)
    {
        if(JsonGetInt(JsonArrayGet(jSlots, i)) >= 0) nFilled++;
    }
    return nFilled;
}

int AlcEssTotal(json jSlots, int nEss)
{
    int nTotal = 0;
    int i;
    for(i = 0; i < ALC_SLOTS; i++)
    {
        int nIng = JsonGetInt(JsonArrayGet(jSlots, i));
        if(nIng >= 0) nTotal += AlcIngEss(nIng, nEss);
    }
    return nTotal;
}

// Highest-demand recipe whose essence requirements are all covered; ties go to the lower id.
int AlcResolve(json jSlots)
{
    int nBest = -1;
    int nBestSum = 0;
    int r;
    for(r = 0; r < ALC_REC_COUNT; r++)
    {
        int bOk = TRUE;
        int e;
        for(e = 0; e < ALC_ESS_COUNT; e++)
        {
            if(AlcEssTotal(jSlots, e) < AlcRecReq(r, e)) bOk = FALSE;
        }
        if(bOk && AlcRecReqSum(r) > nBestSum)
        {
            nBest = r;
            nBestSum = AlcRecReqSum(r);
        }
    }
    return nBest;
}

// ----------------------------------------------------------------
// Effects
// ----------------------------------------------------------------

void AlcRemoveTagged(object oPC, string sTag)
{
    effect eFx = GetFirstEffect(oPC);
    while(GetIsEffectValid(eFx))
    {
        if(GetEffectTag(eFx) == sTag) RemoveEffect(oPC, eFx);
        eFx = GetNextEffect(oPC);
    }
}

void AlcApplyRecipeEffects(object oPC, int nRec, float fDur)
{
    effect eFx;
    switch(nRec)
    {
        case 0:
            eFx = EffectRegenerate(2, 6.0);
            break;
        case 1:
            eFx = EffectACIncrease(4, AC_NATURAL_BONUS);
            break;
        case 2:
            eFx = EffectDamageIncrease(DAMAGE_BONUS_1d6, DAMAGE_TYPE_FIRE);
            break;
        case 3:
            eFx = EffectLinkEffects(EffectConcealment(25), EffectSkillIncrease(SKILL_HIDE, 8));
            eFx = EffectLinkEffects(eFx, EffectSkillIncrease(SKILL_MOVE_SILENTLY, 8));
            break;
        case 4:
            eFx = EffectLinkEffects(EffectDamageImmunityIncrease(DAMAGE_TYPE_NEGATIVE, 50),
                EffectImmunity(IMMUNITY_TYPE_DISEASE));
            break;
        case 5:
            eFx = EffectLinkEffects(EffectAbilityIncrease(ABILITY_WISDOM, 4),
                EffectAbilityIncrease(ABILITY_INTELLIGENCE, 2));
            break;
        case 6:
            eFx = EffectLinkEffects(EffectAbilityIncrease(ABILITY_STRENGTH, 4),
                EffectAbilityIncrease(ABILITY_CONSTITUTION, 2));
            eFx = EffectLinkEffects(eFx, EffectACDecrease(2));
            break;
        case 7:
            eFx = EffectLinkEffects(EffectUltravision(), EffectSkillIncrease(SKILL_SPOT, 6));
            break;
        case 8:
            eFx = EffectLinkEffects(EffectImmunity(IMMUNITY_TYPE_MIND_SPELLS),
                EffectImmunity(IMMUNITY_TYPE_FEAR));
            break;
    }
    string sTag = "alc_fx_" + IntToString(nRec);
    AlcRemoveTagged(oPC, sTag);
    eFx = TagEffect(SupernaturalEffect(eFx), sTag);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eFx, oPC, fDur);
}

void AlcHurt(object oPC, int nDamage, int nType)
{
    int nCap = GetCurrentHitPoints(oPC) - 1;
    if(nDamage > nCap) nDamage = nCap;
    if(nDamage < 1) return;
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(nDamage, nType), oPC);
}

// ----------------------------------------------------------------
// Actions
// ----------------------------------------------------------------

void AlcSetResult(object oPC, int nToken, string sText)
{
    NuiSetBind(oPC, nToken, ALC_BIND_RESULT, JsonString(sText));
}

void AlcSlotAdd(object oPC, int nToken, int nIng)
{
    json jSlots = AlcGetSlots(oPC);
    json jCounts = AlcScanIngredients(oPC);
    if(JsonGetInt(JsonArrayGet(jCounts, nIng)) - AlcSlotUse(jSlots, nIng) <= 0)
    {
        AlcMsg(oPC, "Nie masz juz wiecej tego skladnika.");
        return;
    }

    int i;
    for(i = 0; i < ALC_SLOTS; i++)
    {
        if(JsonGetInt(JsonArrayGet(jSlots, i)) < 0)
        {
            jSlots = JsonArraySet(jSlots, i, JsonInt(nIng));
            SetLocalJson(oPC, ALC_LVAR_SLOTS, jSlots);
            FeedAlcWindow(oPC, nToken);
            return;
        }
    }
    AlcMsg(oPC, "Kociol jest pelny. Wyjmij cos, nim dorzucisz kolejny skladnik.");
}

void AlcSlotClear(object oPC, int nToken, int nSlot)
{
    json jSlots = AlcGetSlots(oPC);
    jSlots = JsonArraySet(jSlots, nSlot, JsonInt(-1));
    SetLocalJson(oPC, ALC_LVAR_SLOTS, jSlots);
    FeedAlcWindow(oPC, nToken);
}

void AlcStudy(object oPC, int nToken, int nIng)
{
    if(AlcIsIngStudied(oPC, nIng))
    {
        AlcMsg(oPC, "Znasz juz ten skladnik.");
        return;
    }
    json jSlots = AlcGetSlots(oPC);
    json jCounts = AlcScanIngredients(oPC);
    if(JsonGetInt(JsonArrayGet(jCounts, nIng)) - AlcSlotUse(jSlots, nIng) <= 0)
    {
        AlcMsg(oPC, "Brak skladnika do zbadania.");
        return;
    }
    if(!AlcTakeIngredient(oPC, nIng)) return;

    AlcMarkIngStudied(oPC, nIng);
    AlcAddXp(oPC, 3);
    string sText = AlcIngName(nIng) + " rozpada sie w mozdzierzu. Wyczuwasz: "
        + AlcEssName(AlcIngEssA(nIng)) + " i " + AlcEssName(AlcIngEssB(nIng)) + ".";
    AlcSetResult(oPC, nToken, sText);
    DelayCommand(0.3, FeedAlcWindow(oPC, nToken));
}

void AlcBrew(object oPC, int nToken)
{
    json jSlots = AlcGetSlots(oPC);
    if(AlcSlotsFilled(jSlots) < ALC_MIN_INGREDIENTS)
    {
        AlcMsg(oPC, "Kociol potrzebuje co najmniej dwoch skladnikow.");
        return;
    }
    if(AlcVialTotal(oPC) >= ALC_MAX_VIALS)
    {
        AlcMsg(oPC, "Masz pelny pas fiolek. Wypij cos, nim zaczniesz warzyc.");
        return;
    }

    json jCounts = AlcScanIngredients(oPC);
    int i;
    for(i = 0; i < ALC_ING_COUNT; i++)
    {
        if(AlcSlotUse(jSlots, i) > JsonGetInt(JsonArrayGet(jCounts, i)))
        {
            AlcMsg(oPC, "Skladniki w kotle nie zgadzaja sie z zawartoscia plecaka.");
            FeedAlcWindow(oPC, nToken);
            return;
        }
    }

    int nRec = AlcResolve(jSlots);
    int nTaint = 0;
    if(nRec >= 0) nTaint = AlcSlotsFilled(jSlots) * 2 - AlcRecReqSum(nRec);

    for(i = 0; i < ALC_SLOTS; i++)
    {
        int nIng = JsonGetInt(JsonArrayGet(jSlots, i));
        if(nIng >= 0) AlcTakeIngredient(oPC, nIng);
    }

    int nLevel = AlcLevelForXp(AlcGetXp(oPC));
    string sText;

    if(nRec < 0)
    {
        AlcSetTox(oPC, AlcGetTox(oPC) + 5);
        AlcAddXp(oPC, 3);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_POISON_S), oPC);
        sText = "Mikstura zsiada sie w cuchnacy szlam. Zadna znana receptura nie pasuje do tych esencji.";
    }
    else
    {
        int nTier = AlcRecTier(nRec);
        int nDc = 8 + 3 * nTier;
        int nDie = d20();
        int nRoll = nDie + nLevel + GetAbilityModifier(ABILITY_INTELLIGENCE) - nTaint;
        string sRoll = " (k20=" + IntToString(nDie) + " + poz." + IntToString(nLevel)
            + " + INT " + IntToString(GetAbilityModifier(ABILITY_INTELLIGENCE))
            + " - skaza " + IntToString(nTaint) + " = " + IntToString(nRoll)
            + " vs " + IntToString(nDc) + ")";

        if(nRoll >= nDc)
        {
            int nQuality = nRoll >= nDc + 5 ? 2 : 1;
            int bFirstEver = AlcRecipeBrewed(oPC, nRec) == 0;

            AlcAddVial(oPC, nRec, nQuality);
            AlcRecordBrew(oPC, nRec, nQuality);
            AlcAddXp(oPC, 10 + 6 * nTier);
            for(i = 0; i < ALC_SLOTS; i++)
            {
                int nUsed = JsonGetInt(JsonArrayGet(jSlots, i));
                if(nUsed >= 0) AlcMarkIngStudied(oPC, nUsed);
            }

            sText = "Z kotla unosi sie " + (nQuality == 2 ? "czysty, lsniacy" : "metny")
                + " opar. Uwarzono: " + AlcRecName(nRec) + " (" + AlcQualityName(nQuality) + ")." + sRoll;
            if(bFirstEver)
            {
                AlcAddXp(oPC, 25);
                sText += " Nowa receptura trafia do Ksiegi!";
                if(AlcClaimFirst(nRec, GetName(oPC)))
                    sText += " Nikt przed toba nie zglebil tej tajemnicy.";
            }
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_HEAD_NATURE), oPC);
        }
        else if(nRoll >= nDc - 5)
        {
            AlcAddXp(oPC, 4);
            sText = "Miks sie warzy, lecz esencje buntuja sie przeciw sobie. Zostaje tylko szlam." + sRoll;
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_POISON_S), oPC);
        }
        else
        {
            AlcAddXp(oPC, 4);
            AlcAddBlast(oPC);
            AlcSetTox(oPC, AlcGetTox(oPC) + 20);
            AlcHurt(oPC, d6(2), DAMAGE_TYPE_FIRE);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_FLAME_M), oPC);
            sText = "Kociol wybucha! Zar i trujace opary buchaja ci w twarz." + sRoll;
        }
    }

    DeleteLocalJson(oPC, ALC_LVAR_SLOTS);
    AlcSetResult(oPC, nToken, sText);
    DelayCommand(0.3, FeedAlcWindow(oPC, nToken));
}

void AlcDrink(object oPC, int nToken, int nRec, int nQuality)
{
    if(!AlcTakeVial(oPC, nRec, nQuality))
    {
        FeedAlcWindow(oPC, nToken);
        return;
    }

    float fDur = ALC_BASE_DURATION * (nQuality >= 2 ? 1.5 : 1.0);
    AlcApplyRecipeEffects(oPC, nRec, fDur);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_HEAD_NATURE), oPC);

    int nCost = AlcRecTox(nRec) * (nQuality >= 2 ? 3 : 4) / 4;
    int nTox = AlcGetTox(oPC) + nCost;
    string sText = "Wypijasz " + AlcRecName(nRec) + ". " + AlcRecDesc(nRec);

    if(nTox > ALC_TOX_MAX)
    {
        AlcRemoveTagged(oPC, "alc_od");
        effect eOd = TagEffect(SupernaturalEffect(EffectAbilityDecrease(ABILITY_CONSTITUTION, 4)), "alc_od");
        ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eOd, oPC, 300.0);
        AlcHurt(oPC, d6(3), DAMAGE_TYPE_MAGICAL);
        nTox = 60;
        sText += " Krew zamienia sie w ogien i zelazo. Organizm odrzuca trucizne gwaltownie!";
    }
    else if(nTox >= ALC_TOX_SICK)
    {
        AlcRemoveTagged(oPC, "alc_sick");
        effect eSick = EffectLinkEffects(EffectAttackDecrease(2),
            EffectAbilityDecrease(ABILITY_CONSTITUTION, 2));
        eSick = TagEffect(SupernaturalEffect(eSick), "alc_sick");
        ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eSick, oPC, 120.0);
        sText += " Zoladek podchodzi do gardla, a dlonie drza.";
    }

    AlcSetTox(oPC, nTox);
    AlcSetResult(oPC, nToken, sText);
    FeedAlcWindow(oPC, nToken);
}

// ----------------------------------------------------------------
// UI
// ----------------------------------------------------------------

string AlcIngEssText(int nIng)
{
    return AlcEssName(AlcIngEssA(nIng)) + "/" + AlcEssName(AlcIngEssB(nIng));
}

string AlcToxState(int nTox)
{
    if(nTox >= 80) return "grozi przedawkowaniem";
    if(nTox >= ALC_TOX_SICK) return "mdlosci";
    if(nTox > 0) return "do zniesienia";
    return "czysty";
}

void AlcFeedTox(object oPC, int nToken)
{
    int nTox = AlcGetTox(oPC);
    NuiSetBind(oPC, nToken, ALC_BIND_TOX_LBL,
        JsonString("Toksycznosc: " + IntToString(nTox) + "/" + IntToString(ALC_TOX_MAX)
            + " - " + AlcToxState(nTox)));
    NuiSetBind(oPC, nToken, ALC_BIND_TOX_PROG, JsonFloat(IntToFloat(nTox) / IntToFloat(ALC_TOX_MAX)));

    json jColor = NuiColor(90, 160, 90);
    if(nTox >= 80) jColor = NuiColor(190, 50, 40);
    else if(nTox >= ALC_TOX_SICK) jColor = NuiColor(210, 140, 40);
    NuiSetBind(oPC, nToken, ALC_BIND_TOX_COLOR, jColor);
}

void AlcFeedPreview(object oPC, int nToken, json jSlots)
{
    int nUnknown = 0;
    json jEss = JsonArray();
    int i;
    for(i = 0; i < ALC_ESS_COUNT; i++)
        jEss = JsonArrayInsert(jEss, JsonInt(0));

    for(i = 0; i < ALC_SLOTS; i++)
    {
        int nIng = JsonGetInt(JsonArrayGet(jSlots, i));
        if(nIng < 0) continue;
        if(!AlcIsIngStudied(oPC, nIng))
        {
            nUnknown++;
            continue;
        }
        int nA = AlcIngEssA(nIng);
        int nB = AlcIngEssB(nIng);
        jEss = JsonArraySet(jEss, nA, JsonInt(JsonGetInt(JsonArrayGet(jEss, nA)) + 1));
        jEss = JsonArraySet(jEss, nB, JsonInt(JsonGetInt(JsonArrayGet(jEss, nB)) + 1));
    }

    string sText = "";
    for(i = 0; i < ALC_ESS_COUNT; i++)
    {
        int nAmount = JsonGetInt(JsonArrayGet(jEss, i));
        if(nAmount <= 0) continue;
        if(sText != "") sText += ", ";
        sText += AlcEssName(i) + " x" + IntToString(nAmount);
    }
    if(nUnknown > 0)
    {
        if(sText != "") sText += " ";
        sText += "+ " + IntToString(nUnknown) + " nieznane";
    }
    if(sText == "") sText = "Kociol jest pusty.";
    NuiSetBind(oPC, nToken, ALC_BIND_PREVIEW, JsonString("Esencje: " + sText));
}

void FeedAlcWindow(object oPC, int nToken)
{
    json jSlots  = AlcGetSlots(oPC);
    json jCounts = AlcScanIngredients(oPC);

    json jRows   = JsonArray();
    json jNames  = JsonArray();
    json jAdd    = JsonArray();
    json jStudy  = JsonArray();
    int i;
    for(i = 0; i < ALC_ING_COUNT; i++)
    {
        int nHave = JsonGetInt(JsonArrayGet(jCounts, i));
        if(nHave <= 0) continue;

        int bStudied = AlcIsIngStudied(oPC, i);
        string sName = AlcIngName(i) + " x" + IntToString(nHave)
            + (bStudied ? "  [" + AlcIngEssText(i) + "]" : "  [???]");
        jRows  = JsonArrayInsert(jRows, JsonInt(i));
        jNames = JsonArrayInsert(jNames, JsonString(sName));
        jAdd   = JsonArrayInsert(jAdd, JsonBool(nHave - AlcSlotUse(jSlots, i) > 0));
        jStudy = JsonArrayInsert(jStudy, JsonBool(!bStudied && nHave - AlcSlotUse(jSlots, i) > 0));
    }
    SetLocalJson(oPC, ALC_LVAR_ROWS, jRows);
    NuiSetBind(oPC, nToken, ALC_BIND_ING_NAME, jNames);
    NuiSetBind(oPC, nToken, ALC_BIND_ING_ADD, jAdd);
    NuiSetBind(oPC, nToken, ALC_BIND_ING_STUDY, jStudy);
    NuiSetBind(oPC, nToken, ALC_BIND_ING_LEN, JsonInt(JsonGetLength(jRows)));

    for(i = 0; i < ALC_SLOTS; i++)
    {
        int nIng = JsonGetInt(JsonArrayGet(jSlots, i));
        string sLbl = IntToString(i + 1) + ". " + (nIng >= 0 ? AlcIngName(nIng) : "- pusto -");
        NuiSetBind(oPC, nToken, ALC_BIND_SLOT_LBL + IntToString(i), JsonString(sLbl));
        NuiSetBind(oPC, nToken, ALC_BIND_SLOT_ENA + IntToString(i), JsonBool(nIng >= 0));
    }
    NuiSetBind(oPC, nToken, ALC_BIND_BREW_ENA,
        JsonBool(AlcSlotsFilled(jSlots) >= ALC_MIN_INGREDIENTS));
    AlcFeedPreview(oPC, nToken, jSlots);

    int nXp = AlcGetXp(oPC);
    int nLevel = AlcLevelForXp(nXp);
    string sSkill = "Alchemik: poziom " + IntToString(nLevel) + "/" + IntToString(ALC_MAX_LEVEL);
    if(nLevel < ALC_MAX_LEVEL)
        sSkill += " (" + IntToString(nXp) + "/" + IntToString(40 * nLevel * nLevel) + " dosw.)";
    sSkill += "  Wybuchy: " + IntToString(AlcGetBlasts(oPC));
    NuiSetBind(oPC, nToken, ALC_BIND_SKILL, JsonString(sSkill));
    AlcFeedTox(oPC, nToken);

    json jVials = AlcGetVials(oPC);
    json jVNames = JsonArray();
    json jVTips = JsonArray();
    int nCount = JsonGetLength(jVials);
    for(i = 0; i < nCount; i++)
    {
        json jRow = JsonArrayGet(jVials, i);
        int nRec = JsonGetInt(JsonArrayGet(jRow, 0));
        int nQ   = JsonGetInt(JsonArrayGet(jRow, 1));
        int nQty = JsonGetInt(JsonArrayGet(jRow, 2));
        jVNames = JsonArrayInsert(jVNames, JsonString(AlcRecName(nRec) + " ("
            + AlcQualityName(nQ) + ") x" + IntToString(nQty)));
        jVTips = JsonArrayInsert(jVTips, JsonString(AlcRecDesc(nRec) + " Toksycznosc +"
            + IntToString(AlcRecTox(nRec) * (nQ >= 2 ? 3 : 4) / 4) + "."));
    }
    SetLocalJson(oPC, ALC_LVAR_VIALS, jVials);
    NuiSetBind(oPC, nToken, ALC_BIND_VIAL_NAME, jVNames);
    NuiSetBind(oPC, nToken, ALC_BIND_VIAL_TIP, jVTips);
    NuiSetBind(oPC, nToken, ALC_BIND_VIAL_LEN, JsonInt(nCount));
    NuiSetBind(oPC, nToken, ALC_BIND_VIAL_HDR,
        JsonString("Fiolki przy pasie (" + IntToString(AlcVialTotal(oPC)) + "/"
            + IntToString(ALC_MAX_VIALS) + ")"));
}

void AlcTick(object oPC, int nToken)
{
    if(!GetIsObjectValid(oPC)) return;
    if(NuiFindWindow(oPC, ALC_WINDOW) != nToken) return;
    AlcFeedTox(oPC, nToken);
    DelayCommand(ALC_TICK_SECS, AlcTick(oPC, nToken));
}

string AlcBuildBookText(object oPC)
{
    int nLevel = AlcLevelForXp(AlcGetXp(oPC));
    string sText = "";
    int r;
    for(r = 0; r < ALC_REC_COUNT; r++)
    {
        int nBrewed = AlcRecipeBrewed(oPC, r);
        int nTier = AlcRecTier(r);
        if(nBrewed > 0)
        {
            sText += AlcRecName(r) + "  [krag " + IntToString(nTier) + "]\n"
                + AlcRecDesc(r) + "\nWymaga: " + AlcRecReqText(r)
                + "\nUwarzono " + IntToString(nBrewed) + " razy, najlepszy: "
                + AlcQualityName(AlcRecipeBestQuality(oPC, r)) + ".";
            string sFirst = AlcGetFirstDiscoverer(r);
            if(sFirst != "") sText += "\nPierwszy odkryl: " + sFirst + ".";
        }
        else if(nLevel >= nTier * 2)
        {
            sText += "??? [krag " + IntToString(nTier) + "]\n"
                + "Wprawne oko dostrzega w notatkach: " + AlcRecReqText(r) + ".";
        }
        else
        {
            sText += "??? [krag " + IntToString(nTier) + "]\n"
                + "Strony sa poplamione i nieczytelne. Brakuje ci wprawy.";
        }
        sText += "\n\n";
    }
    return sText;
}

void CreateAlcBookWindow(object oPC)
{
    int nExisting = NuiFindWindow(oPC, ALC_WIN_BOOK);
    if(nExisting != 0) NuiDestroy(oPC, nExisting);

    json jText = NuiText(NuiBind(ALC_BIND_BOOK_TXT));
    jText = NuiWidth(jText, GetNuiScaleDimension(oPC, 440.0));
    jText = NuiHeight(jText, GetNuiScaleDimension(oPC, 420.0));

    json jNui = NuiWindow(NuiCol(JsonArrayInsert(JsonArray(), NuiRow(JsonArrayInsert(JsonArray(), jText)))),
        JsonString("Ksiega Receptur"), NuiBind(WINDOW_GEOMETRY),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(TRUE), JsonBool(FALSE), JsonBool(TRUE));

    int nTk = NuiCreate(oPC, jNui, ALC_WIN_BOOK, ALC_EV_SCRIPT);
    NuiSetBind(oPC, nTk, WINDOW_GEOMETRY, NuiRect(-1.0, -1.0,
        GetNuiScaleDimension(oPC, 470.0), GetNuiScaleDimension(oPC, 460.0)));
    NuiSetBind(oPC, nTk, ALC_BIND_BOOK_TXT, JsonString(AlcBuildBookText(oPC)));
}

json BuildAlcIngredientRow(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, 28.0);

    json jName = NuiLabel(NuiBind(ALC_BIND_ING_NAME), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));

    json jAdd = NuiId(NuiButton(JsonString("Dodaj")), ALC_BTN_ADD);
    jAdd = NuiEnabled(jAdd, NuiBind(ALC_BIND_ING_ADD));
    jAdd = NuiHeight(jAdd, fBtnH);

    json jStudy = NuiId(NuiButton(JsonString("Zbadaj")), ALC_BTN_STUDY);
    jStudy = NuiEnabled(jStudy, NuiBind(ALC_BIND_ING_STUDY));
    jStudy = NuiTooltip(jStudy, JsonString("Zuzywa jedna sztuke, by trwale poznac esencje skladnika."));
    jStudy = NuiHeight(jStudy, fBtnH);

    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, NuiListTemplateCell(jName, 0.0, TRUE));
    jRow = JsonArrayInsert(jRow, NuiListTemplateCell(jAdd, GetNuiScaleDimension(oPC, 60.0), FALSE));
    jRow = JsonArrayInsert(jRow, NuiListTemplateCell(jStudy, GetNuiScaleDimension(oPC, 70.0), FALSE));
    return jRow;
}

json BuildAlcVialRow(object oPC)
{
    json jName = NuiLabel(NuiBind(ALC_BIND_VIAL_NAME), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jName = NuiTooltip(jName, NuiBind(ALC_BIND_VIAL_TIP));

    json jDrink = NuiId(NuiButton(JsonString("Wypij")), ALC_BTN_DRINK);
    jDrink = NuiHeight(jDrink, GetNuiScaleDimension(oPC, 28.0));

    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, NuiListTemplateCell(jName, 0.0, TRUE));
    jRow = JsonArrayInsert(jRow, NuiListTemplateCell(jDrink, GetNuiScaleDimension(oPC, 70.0), FALSE));
    return jRow;
}

void CreateAlcWindow(object oPC)
{
    int nExisting = NuiFindWindow(oPC, ALC_WINDOW);
    if(nExisting != 0)
    {
        FeedAlcWindow(oPC, nExisting);
        return;
    }

    AlcCreateTables(oPC);

    float fBtnH = GetNuiScaleDimension(oPC, 30.0);
    float fLblH = GetNuiScaleDimension(oPC, 22.0);

    json jTitle = NuiLabel(NuiBind(ALC_BIND_SKILL), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiHeight(jTitle, fBtnH);
    json jBook = NuiId(NuiButton(JsonString("Ksiega receptur")), ALC_BTN_BOOK);
    jBook = NuiWidth(jBook, GetNuiScaleDimension(oPC, 140.0));
    jBook = NuiHeight(jBook, fBtnH);
    json jTop = JsonArray();
    jTop = JsonArrayInsert(jTop, jTitle);
    jTop = JsonArrayInsert(jTop, NuiSpacer());
    jTop = JsonArrayInsert(jTop, jBook);

    json jIngHdr = NuiLabel(JsonString("Skladniki w plecaku"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jIngHdr = NuiHeight(jIngHdr, fLblH);
    json jIngList = NuiList(JsonArrayInsert(JsonArray(), BuildAlcIngredientRow(oPC)),
        NuiBind(ALC_BIND_ING_LEN), GetNuiScaleDimension(oPC, 32.0), TRUE, NUI_SCROLLBARS_Y);
    jIngList = NuiWidth(jIngList, GetNuiScaleDimension(oPC, 340.0));
    jIngList = NuiHeight(jIngList, GetNuiScaleDimension(oPC, 250.0));

    json jLeft = JsonArray();
    jLeft = JsonArrayInsert(jLeft, jIngHdr);
    jLeft = JsonArrayInsert(jLeft, jIngList);

    json jPotHdr = NuiLabel(JsonString("Kociol"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jPotHdr = NuiHeight(jPotHdr, fLblH);

    json jRight = JsonArray();
    jRight = JsonArrayInsert(jRight, jPotHdr);
    int i;
    for(i = 0; i < ALC_SLOTS; i++)
    {
        json jSlot = NuiLabel(NuiBind(ALC_BIND_SLOT_LBL + IntToString(i)),
            JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
        jSlot = NuiHeight(jSlot, fBtnH);
        json jX = NuiId(NuiButton(JsonString("X")), ALC_BTN_SLOT + IntToString(i));
        jX = NuiEnabled(jX, NuiBind(ALC_BIND_SLOT_ENA + IntToString(i)));
        jX = NuiWidth(jX, GetNuiScaleDimension(oPC, 35.0));
        jX = NuiHeight(jX, fBtnH);
        json jSlotRow = JsonArray();
        jSlotRow = JsonArrayInsert(jSlotRow, jSlot);
        jSlotRow = JsonArrayInsert(jSlotRow, jX);
        jRight = JsonArrayInsert(jRight, NuiRow(jSlotRow));
    }

    json jPreview = NuiLabel(NuiBind(ALC_BIND_PREVIEW), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jPreview = NuiHeight(jPreview, fLblH);
    jRight = JsonArrayInsert(jRight, jPreview);

    json jBrew = NuiId(NuiButton(JsonString("Warz")), ALC_BTN_BREW);
    jBrew = NuiEnabled(jBrew, NuiBind(ALC_BIND_BREW_ENA));
    jBrew = NuiHeight(jBrew, fBtnH);
    jRight = JsonArrayInsert(jRight, jBrew);

    json jResult = NuiText(NuiBind(ALC_BIND_RESULT));
    jResult = NuiHeight(jResult, GetNuiScaleDimension(oPC, 80.0));
    jRight = JsonArrayInsert(jRight, jResult);

    json jToxLbl = NuiLabel(NuiBind(ALC_BIND_TOX_LBL), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jToxLbl = NuiHeight(jToxLbl, fLblH);
    json jToxBar = NuiProgress(NuiBind(ALC_BIND_TOX_PROG));
    jToxBar = NuiStyleForegroundColor(jToxBar, NuiBind(ALC_BIND_TOX_COLOR));
    jToxBar = NuiHeight(jToxBar, fLblH);
    jRight = JsonArrayInsert(jRight, jToxLbl);
    jRight = JsonArrayInsert(jRight, jToxBar);

    json jMid = JsonArray();
    jMid = JsonArrayInsert(jMid, NuiCol(jLeft));
    jMid = JsonArrayInsert(jMid, NuiCol(jRight));

    json jVialHdr = NuiLabel(NuiBind(ALC_BIND_VIAL_HDR), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jVialHdr = NuiHeight(jVialHdr, fLblH);
    json jVialList = NuiList(JsonArrayInsert(JsonArray(), BuildAlcVialRow(oPC)),
        NuiBind(ALC_BIND_VIAL_LEN), GetNuiScaleDimension(oPC, 32.0), TRUE, NUI_SCROLLBARS_Y);
    jVialList = NuiHeight(jVialList, GetNuiScaleDimension(oPC, 130.0));

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiRow(jTop));
    jCol = JsonArrayInsert(jCol, NuiRow(jMid));
    jCol = JsonArrayInsert(jCol, jVialHdr);
    jCol = JsonArrayInsert(jCol, jVialList);

    json jNui = NuiWindow(NuiCol(jCol), JsonString("Pracownia Alchemiczna"),
        NuiBind(WINDOW_GEOMETRY), JsonBool(FALSE), JsonBool(FALSE),
        JsonBool(TRUE), JsonBool(FALSE), JsonBool(TRUE));

    int nTk = NuiCreate(oPC, jNui, ALC_WINDOW, ALC_EV_SCRIPT);
    NuiSetBind(oPC, nTk, WINDOW_GEOMETRY, NuiRect(-1.0, -1.0,
        GetNuiScaleDimension(oPC, ALC_WIN_W), GetNuiScaleDimension(oPC, ALC_WIN_H)));
    NuiSetBind(oPC, nTk, ALC_BIND_RESULT,
        JsonString("Kociol bulgocze cicho. Dorzuc skladniki i zaryzykuj - oby opary nie okazaly sie zbyt gorzkie."));
    NuiSetBind(oPC, nTk, ALC_BIND_TOX_PROG, JsonFloat(0.0));
    NuiSetBind(oPC, nTk, ALC_BIND_TOX_COLOR, NuiColor(90, 160, 90));

    FeedAlcWindow(oPC, nTk);
    DelayCommand(ALC_TICK_SECS, AlcTick(oPC, nTk));
}

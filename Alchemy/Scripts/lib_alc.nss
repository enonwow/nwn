#include "lib_nui"
#include "sql_alc"

void AlcOpenWindow(object oPC);
void AlcRefreshAll(object oPC, int nToken);

// Aspect order everywhere: salt, sulfur, mercury, blood.
// Returns [name, salt, sulfur, mercury, blood] or null.
json AlcGetIngredient(string sTag)
{
    if(sTag == "alc_grave_salt")   return JsonParse("[\"Sól grobowa\",4,0,1,0]");
    if(sTag == "alc_brimstone")    return JsonParse("[\"Siarka z Kopalni Żaru\",0,4,1,0]");
    if(sTag == "alc_quicksilver")  return JsonParse("[\"Rtęć żywa\",0,1,4,0]");
    if(sTag == "alc_bloodmoss")    return JsonParse("[\"Krwawy mech\",0,0,1,4]");
    if(sTag == "alc_nightshade")   return JsonParse("[\"Pokrzyk\",1,0,2,2]");
    if(sTag == "alc_ashroot")      return JsonParse("[\"Korzeń popiołu\",2,3,0,0]");
    if(sTag == "alc_wraith_dust")  return JsonParse("[\"Pył upiora\",3,0,3,0]");
    if(sTag == "alc_ghoul_marrow") return JsonParse("[\"Szpik ghula\",1,1,0,3]");
    return JsonNull();
}

string AlcIngredientName(string sTag)
{
    json jIng = AlcGetIngredient(sTag);
    if(JsonGetType(jIng) == JSON_TYPE_NULL) return sTag;
    return JsonGetString(JsonArrayGet(jIng, 0));
}

int AlcCountTag(object oPC, string sTag)
{
    int nCount = 0;
    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem))
    {
        if(GetTag(oItem) == sTag)
            nCount += GetItemStackSize(oItem);
        oItem = GetNextItemInInventory(oPC);
    }
    return nCount;
}

void AlcConsumeTag(object oPC, string sTag, int nAmount)
{
    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem) && nAmount > 0)
    {
        if(GetTag(oItem) == sTag)
        {
            int nStack = GetItemStackSize(oItem);
            if(nStack > nAmount)
            {
                SetItemStackSize(oItem, nStack - nAmount);
                nAmount = 0;
            }
            else
            {
                nAmount -= nStack;
                DestroyObject(oItem);
            }
        }
        oItem = GetNextItemInInventory(oPC);
    }
}

int AlcSlotUsage(json jSlots, string sTag)
{
    int n = 0;
    int i;
    for(i = 0; i < JsonGetLength(jSlots); i++)
        if(JsonGetString(JsonArrayGet(jSlots, i)) == sTag) n++;
    return n;
}

// [salt, sulfur, mercury, blood]
json AlcSumAspects(json jSlots)
{
    int nS, nF, nM, nB;
    int i;
    for(i = 0; i < JsonGetLength(jSlots); i++)
    {
        json jIng = AlcGetIngredient(JsonGetString(JsonArrayGet(jSlots, i)));
        if(JsonGetType(jIng) == JSON_TYPE_NULL) continue;
        nS += JsonGetInt(JsonArrayGet(jIng, 1));
        nF += JsonGetInt(JsonArrayGet(jIng, 2));
        nM += JsonGetInt(JsonArrayGet(jIng, 3));
        nB += JsonGetInt(JsonArrayGet(jIng, 4));
    }
    json j = JsonArray();
    j = JsonArrayInsert(j, JsonInt(nS));
    j = JsonArrayInsert(j, JsonInt(nF));
    j = JsonArrayInsert(j, JsonInt(nM));
    j = JsonArrayInsert(j, JsonInt(nB));
    return j;
}

int AlcAbs(int n) { return n < 0 ? -n : n; }

// Lore lets a seasoned alchemist get away with sloppier proportions.
int AlcToleranceBonus(object oPC)
{
    return GetSkillRank(SKILL_LORE, oPC, TRUE) / ALC_LORE_PER_TOL;
}

// Closest recipe within tolerance; bIgnoreHeat lets the preview hint that only the heat is wrong.
int AlcFindRecipe(object oPC, json jSum, int nHeat, int bIgnoreHeat = FALSE)
{
    int nBonus = AlcToleranceBonus(oPC);
    int nBest = 0;
    int nBestDist = 9999;
    sqlquery q = SqlPrepareQueryCampaign("alchemy",
        "SELECT id, t_salt, t_sulfur, t_mercury, t_blood, tol, heat_min, heat_max FROM alc_recipes");
    while(SqlStep(q))
    {
        int nDist = AlcAbs(JsonGetInt(JsonArrayGet(jSum, 0)) - SqlGetInt(q, 1))
                  + AlcAbs(JsonGetInt(JsonArrayGet(jSum, 1)) - SqlGetInt(q, 2))
                  + AlcAbs(JsonGetInt(JsonArrayGet(jSum, 2)) - SqlGetInt(q, 3))
                  + AlcAbs(JsonGetInt(JsonArrayGet(jSum, 3)) - SqlGetInt(q, 4));
        if(nDist > SqlGetInt(q, 5) + nBonus) continue;
        if(!bIgnoreHeat && (nHeat < SqlGetInt(q, 6) || nHeat > SqlGetInt(q, 7))) continue;
        if(nDist < nBestDist)
        {
            nBestDist = nDist;
            nBest = SqlGetInt(q, 0);
        }
    }
    return nBest;
}

string AlcRecipeName(int nId)
{
    sqlquery q = SqlPrepareQueryCampaign("alchemy", "SELECT name FROM alc_recipes WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    if(SqlStep(q)) return SqlGetString(q, 0);
    return "";
}

string AlcBuildPreview(object oPC, json jSlots, int nHeat)
{
    if(JsonGetLength(jSlots) == 0)
        return "Kocioł jest pusty. Zimny żelazny brzuch czeka na składniki.";

    json jSum = AlcSumAspects(jSlots);
    int nMatch = AlcFindRecipe(oPC, jSum, nHeat);
    if(nMatch > 0)
        return "Zawiesina układa się w znajomy wzór. Ogień trzyma równo.";
    if(AlcFindRecipe(oPC, jSum, nHeat, TRUE) > 0)
        return "Proporcje są bliskie czemuś, lecz ogień pali nie tak, jak trzeba.";
    if(nHeat >= ALC_HEAT_EXPLODE)
        return "Kocioł dygocze i pluje czarną parą. Lepiej się odsuń.";
    return "Mikstura bulgocze bez ładu. Aspekty nie składają się w całość.";
}

string AlcBuildSumText(json jSlots)
{
    json jSum = AlcSumAspects(jSlots);
    return "Sól " + IntToString(JsonGetInt(JsonArrayGet(jSum, 0))) +
         "   Siarka " + IntToString(JsonGetInt(JsonArrayGet(jSum, 1))) +
         "   Rtęć " + IntToString(JsonGetInt(JsonArrayGet(jSum, 2))) +
         "   Krew " + IntToString(JsonGetInt(JsonArrayGet(jSum, 3)));
}

string AlcToxicityText(int nTox)
{
    if(nTox >= ALC_TOX_POISON) return "Ciało odmawia posłuszeństwa";
    if(nTox >= ALC_TOX_NAUSEA) return "Mdłości i drżenie rąk";
    if(nTox > 0)               return "Krew lekko zatruta";
    return "Czysta krew";
}

string AlcSlotBind(int n)
{
    if(n == 0) return ALC_BIND_SLOT_0;
    if(n == 1) return ALC_BIND_SLOT_1;
    if(n == 2) return ALC_BIND_SLOT_2;
    return ALC_BIND_SLOT_3;
}

string AlcSlotButton(int n)
{
    if(n == 0) return ALC_BTN_SLOT_0;
    if(n == 1) return ALC_BTN_SLOT_1;
    if(n == 2) return ALC_BTN_SLOT_2;
    return ALC_BTN_SLOT_3;
}

void AlcFeedInventory(object oPC, int nToken)
{
    json jTags = JsonArray();
    json jLabels = JsonArray();
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);

    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem))
    {
        string sTag = GetTag(oItem);
        if(JsonGetType(AlcGetIngredient(sTag)) != JSON_TYPE_NULL)
        {
            int bSeen = FALSE;
            int i;
            for(i = 0; i < JsonGetLength(jTags); i++)
                if(JsonGetString(JsonArrayGet(jTags, i)) == sTag) { bSeen = TRUE; break; }
            if(!bSeen)
            {
                int nFree = AlcCountTag(oPC, sTag) - AlcSlotUsage(jSlots, sTag);
                jTags = JsonArrayInsert(jTags, JsonString(sTag));
                jLabels = JsonArrayInsert(jLabels, JsonString(AlcIngredientName(sTag) + "  x" + IntToString(nFree)));
            }
        }
        oItem = GetNextItemInInventory(oPC);
    }

    SetLocalJson(oPC, ALC_LVAR_INV_TAGS, jTags);
    NuiSetBind(oPC, nToken, ALC_BIND_INV_COUNT, JsonInt(JsonGetLength(jTags)));
    NuiSetBind(oPC, nToken, ALC_BIND_INV_LABEL, jLabels);
}

void AlcFeedRecipeBook(object oPC, int nToken)
{
    json jLabels = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("alchemy",
        "SELECT id, name, t_salt, t_sulfur, t_mercury, t_blood, heat_min, heat_max FROM alc_recipes ORDER BY id");
    while(SqlStep(q))
    {
        string sLine;
        if(AlcIsKnown(oPC, SqlGetInt(q, 0)))
            sLine = SqlGetString(q, 1) + " — Sól " + IntToString(SqlGetInt(q, 2)) +
                ", Siarka " + IntToString(SqlGetInt(q, 3)) + ", Rtęć " + IntToString(SqlGetInt(q, 4)) +
                ", Krew " + IntToString(SqlGetInt(q, 5)) + "; żar " + IntToString(SqlGetInt(q, 6)) +
                "-" + IntToString(SqlGetInt(q, 7));
        else
            sLine = "??? — karty zlepione krwią. Receptura jeszcze nieodkryta.";
        jLabels = JsonArrayInsert(jLabels, JsonString(sLine));
    }
    NuiSetBind(oPC, nToken, ALC_BIND_RB_COUNT, JsonInt(JsonGetLength(jLabels)));
    NuiSetBind(oPC, nToken, ALC_BIND_RB_LABEL, jLabels);
}

void AlcFeedState(object oPC, int nToken)
{
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    int nHeat = JsonGetInt(NuiGetBind(oPC, nToken, ALC_BIND_HEAT));

    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        string sLabel = "— pusto —";
        if(i < JsonGetLength(jSlots))
            sLabel = AlcIngredientName(JsonGetString(JsonArrayGet(jSlots, i)));
        NuiSetBind(oPC, nToken, AlcSlotBind(i), JsonString(sLabel));
    }

    NuiSetBind(oPC, nToken, ALC_BIND_SUM, JsonString(AlcBuildSumText(jSlots)));
    NuiSetBind(oPC, nToken, ALC_BIND_HEAT_LBL, JsonString("Żar: " + IntToString(nHeat)));
    NuiSetBind(oPC, nToken, ALC_BIND_PREVIEW, JsonString(AlcBuildPreview(oPC, jSlots, nHeat)));
    NuiSetBind(oPC, nToken, ALC_BIND_BREW_ENA,
        JsonBool(JsonGetLength(jSlots) > 0 && !GetLocalInt(oPC, ALC_LVAR_BUSY)));

    int nTox = AlcGetToxicity(oPC);
    NuiSetBind(oPC, nToken, ALC_BIND_TOX, JsonFloat(IntToFloat(nTox > 100 ? 100 : nTox) / 100.0));
    NuiSetBind(oPC, nToken, ALC_BIND_TOX_LBL,
        JsonString("Toksyny: " + IntToString(nTox) + " — " + AlcToxicityText(nTox)));
}

void AlcRefreshAll(object oPC, int nToken)
{
    AlcFeedInventory(oPC, nToken);
    AlcFeedRecipeBook(oPC, nToken);
    AlcFeedState(oPC, nToken);
}

void AlcAddToSlot(object oPC, int nToken, int nInvIdx)
{
    json jTags = GetLocalJson(oPC, ALC_LVAR_INV_TAGS);
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    if(nInvIdx < 0 || nInvIdx >= JsonGetLength(jTags)) return;
    if(JsonGetLength(jSlots) >= ALC_SLOT_COUNT)
    {
        SendMessageToPC(oPC, "[Alchemia] Kocioł pomieści tylko " + IntToString(ALC_SLOT_COUNT) + " składniki.");
        return;
    }
    string sTag = JsonGetString(JsonArrayGet(jTags, nInvIdx));
    if(AlcCountTag(oPC, sTag) <= AlcSlotUsage(jSlots, sTag))
    {
        SendMessageToPC(oPC, "[Alchemia] Nie masz już więcej: " + AlcIngredientName(sTag) + ".");
        return;
    }
    SetLocalJson(oPC, ALC_LVAR_SLOTS, JsonArrayInsert(jSlots, JsonString(sTag)));
    AlcFeedInventory(oPC, nToken);
    AlcFeedState(oPC, nToken);
}

void AlcRemoveFromSlot(object oPC, int nToken, int nSlot)
{
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    if(nSlot >= JsonGetLength(jSlots)) return;
    SetLocalJson(oPC, ALC_LVAR_SLOTS, JsonArrayDel(jSlots, nSlot));
    AlcFeedInventory(oPC, nToken);
    AlcFeedState(oPC, nToken);
}

void AlcClearSlots(object oPC, int nToken)
{
    SetLocalJson(oPC, ALC_LVAR_SLOTS, JsonArray());
    AlcFeedInventory(oPC, nToken);
    AlcFeedState(oPC, nToken);
}

void AlcAddToxicity(object oPC, int nDelta)
{
    AlcSetToxicity(oPC, AlcGetToxicity(oPC) + nDelta);
    int nToken = NuiFindWindow(oPC, ALC_WINDOW);
    if(nToken) AlcFeedState(oPC, nToken);
}

void AlcExplode(object oPC)
{
    effect eDmg = EffectDamage(d6(3), DAMAGE_TYPE_FIRE);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_FIREBALL), oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eDmg, oPC);
    AlcAddToxicity(oPC, 20);
    SendMessageToPC(oPC, "[Alchemia] Kocioł eksploduje w chmurze siarki i sadzy! Wywar przepadł.");
}

void AlcFinishBrew(object oPC, int nRecipe)
{
    DeleteLocalInt(oPC, ALC_LVAR_BUSY);
    if(!GetIsObjectValid(oPC)) return;

    if(nRecipe == -1)
    {
        AlcExplode(oPC);
    }
    else if(nRecipe == 0)
    {
        SendMessageToPC(oPC, "[Alchemia] Z kotła unosi się smród zgnilizny. Powstała tylko cuchnąca maź, którą wylewasz na kamienie.");
    }
    else
    {
        object oFlask = CreateItemOnObject(ALC_FLASK_RESREF, oPC);
        if(!GetIsObjectValid(oFlask))
        {
            SendMessageToPC(oPC, "[Alchemia] Brak blueprintu fiolki (" + ALC_FLASK_RESREF + "). Wywar rozlewa się po ziemi.");
        }
        else
        {
            SetLocalInt(oFlask, ALC_LVAR_RECIPE, nRecipe);
            SetName(oFlask, "Fiolka: " + AlcRecipeName(nRecipe));
            SetIdentified(oFlask, TRUE);
            int bNew = AlcRegisterBrew(oPC, nRecipe);
            SendMessageToPC(oPC, "[Alchemia] Fiolka gotowa: " + AlcRecipeName(nRecipe) + ".");
            if(bNew)
                SendMessageToPC(oPC, "[Alchemia] Zapisujesz recepturę w księdze, drżącą ręką, zanim wspomnienie zblaknie.");
        }
    }

    int nToken = NuiFindWindow(oPC, ALC_WINDOW);
    if(nToken) AlcRefreshAll(oPC, nToken);
}

void AlcBrew(object oPC, int nToken)
{
    if(GetLocalInt(oPC, ALC_LVAR_BUSY)) return;

    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    if(JsonGetLength(jSlots) == 0) return;

    int i;
    for(i = 0; i < JsonGetLength(jSlots); i++)
    {
        string sTag = JsonGetString(JsonArrayGet(jSlots, i));
        if(AlcCountTag(oPC, sTag) < AlcSlotUsage(jSlots, sTag))
        {
            SendMessageToPC(oPC, "[Alchemia] Brakuje ci składnika: " + AlcIngredientName(sTag) + ".");
            AlcClearSlots(oPC, nToken);
            return;
        }
    }

    int nHeat = JsonGetInt(NuiGetBind(oPC, nToken, ALC_BIND_HEAT));
    int nRecipe = AlcFindRecipe(oPC, AlcSumAspects(jSlots), nHeat);
    if(nRecipe == 0 && nHeat >= ALC_HEAT_EXPLODE) nRecipe = -1;

    // ingredients are spent regardless of the outcome
    for(i = 0; i < JsonGetLength(jSlots); i++)
        AlcConsumeTag(oPC, JsonGetString(JsonArrayGet(jSlots, i)), 1);
    SetLocalJson(oPC, ALC_LVAR_SLOTS, JsonArray());
    SetLocalInt(oPC, ALC_LVAR_BUSY, TRUE);

    AssignCommand(oPC, ClearAllActions(TRUE));
    AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0, ALC_BREW_SECONDS));
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectVisualEffect(VFX_DUR_SMOKE), oPC, ALC_BREW_SECONDS);
    SendMessageToPC(oPC, "[Alchemia] Wrzucasz składniki do kotła i mieszasz drewnianą łyżką…");

    AlcRefreshAll(oPC, nToken);
    DelayCommand(ALC_BREW_SECONDS, AlcFinishBrew(oPC, nRecipe));
}

void AlcApplyTimed(object oPC, effect eEffect, int nSeconds)
{
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEffect, oPC, IntToFloat(nSeconds));
}

void AlcPenalizeToxicity(object oPC)
{
    int nTox = AlcGetToxicity(oPC);
    if(nTox >= ALC_TOX_POISON)
    {
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(d6(2), DAMAGE_TYPE_ACID), oPC);
        AlcApplyTimed(oPC, EffectKnockdown(), 6);
        FloatingTextStringOnCreature("Krew płonie od trucizn. Padasz na kolana.", oPC, FALSE);
    }
    else if(nTox >= ALC_TOX_NAUSEA)
    {
        AlcApplyTimed(oPC, EffectAbilityDecrease(ABILITY_DEXTERITY, 2), 120);
        FloatingTextStringOnCreature("Ręce ci drżą, w gardle czujesz żółć.", oPC, FALSE);
    }
}

void AlcDrinkFlask(object oPC, object oFlask)
{
    int nId = GetLocalInt(oFlask, ALC_LVAR_RECIPE);
    sqlquery q = SqlPrepareQueryCampaign("alchemy",
        "SELECT tox, effect, power, duration, flavor FROM alc_recipes WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    if(!SqlStep(q))
    {
        SendMessageToPC(oPC, "[Alchemia] Zawartość fiolki zwietrzała w nicość.");
        DestroyObject(oFlask);
        return;
    }

    int nTox = SqlGetInt(q, 0);
    string sEffect = SqlGetString(q, 1);
    int nPower = SqlGetInt(q, 2);
    int nDuration = SqlGetInt(q, 3);
    string sFlavor = SqlGetString(q, 4);

    if(sEffect == "ac")           AlcApplyTimed(oPC, EffectACIncrease(nPower, AC_NATURAL_BONUS), nDuration);
    else if(sEffect == "fire")    AlcApplyTimed(oPC, EffectDamageIncrease(DAMAGE_BONUS_1d6, DAMAGE_TYPE_FIRE), nDuration);
    else if(sEffect == "regen")   AlcApplyTimed(oPC, EffectRegenerate(nPower, 6.0), nDuration);
    else if(sEffect == "haste")   AlcApplyTimed(oPC, EffectHaste(), nDuration);
    else if(sEffect == "conceal") AlcApplyTimed(oPC, EffectConcealment(nPower), nDuration);
    else if(sEffect == "str")     AlcApplyTimed(oPC, EffectAbilityIncrease(ABILITY_STRENGTH, nPower), nDuration);
    else if(sEffect == "cleanse")
    {
        effect eEff = GetFirstEffect(oPC);
        while(GetIsEffectValid(eEff))
        {
            int nType = GetEffectType(eEff);
            if(nType == EFFECT_TYPE_POISON || nType == EFFECT_TYPE_DISEASE)
                RemoveEffect(oPC, eEff);
            eEff = GetNextEffect(oPC);
        }
    }

    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_HEAD_HOLY), oPC);
    FloatingTextStringOnCreature(sFlavor, oPC, FALSE);
    DestroyObject(oFlask);

    AlcSetToxicity(oPC, AlcGetToxicity(oPC) + nTox);
    AlcPenalizeToxicity(oPC);

    int nToken = NuiFindWindow(oPC, ALC_WINDOW);
    if(nToken) AlcFeedState(oPC, nToken);
}

json AlcBuildLayout(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, 30.0);

    json jTitle = NuiLabel(JsonString("Kocioł Alchemika"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiStyleForegroundColor(jTitle, GetNuiColorNwnGold());
    json jClose = NuiId(NuiButton(JsonString("X")), ALC_BTN_CLOSE);
    jClose = NuiHeight(NuiWidth(jClose, GetNuiScaleDimension(oPC, 30.0)), fBtnH);
    json jTop = JsonArrayInsert(JsonArrayInsert(JsonArray(), jTitle), jClose);

    // left column: stock
    json jInvBtn = NuiId(NuiButton(NuiBind(ALC_BIND_INV_LABEL)), ALC_BTN_INV_ROW);
    json jInvTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jInvBtn, 0.0, TRUE));
    json jInvList = NuiList(jInvTmpl, NuiBind(ALC_BIND_INV_COUNT), GetNuiScaleDimension(oPC, 28.0), TRUE, NUI_SCROLLBARS_Y);
    json jLeft = JsonArray();
    jLeft = JsonArrayInsert(jLeft, NuiLabel(JsonString("Zapasy w plecaku"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)));
    jLeft = JsonArrayInsert(jLeft, jInvList);
    json jLeftCol = NuiWidth(NuiCol(jLeft), GetNuiScaleDimension(oPC, 250.0));

    // right column: cauldron
    json jRight = JsonArray();
    jRight = JsonArrayInsert(jRight, NuiLabel(JsonString("W kotle (klik wyjmuje)"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)));
    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        json jSlot = NuiId(NuiButton(NuiBind(AlcSlotBind(i))), AlcSlotButton(i));
        jRight = JsonArrayInsert(jRight, NuiHeight(jSlot, fBtnH));
    }
    json jSum = NuiLabel(NuiBind(ALC_BIND_SUM), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jRight = JsonArrayInsert(jRight, NuiStyleForegroundColor(jSum, GetNuiColorNwnGold()));
    jRight = JsonArrayInsert(jRight, NuiLabel(NuiBind(ALC_BIND_HEAT_LBL), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)));
    json jSlider = NuiSlider(NuiBind(ALC_BIND_HEAT), JsonInt(0), JsonInt(100), JsonInt(5));
    jRight = JsonArrayInsert(jRight, jSlider);
    jRight = JsonArrayInsert(jRight, NuiHeight(NuiLabel(NuiBind(ALC_BIND_PREVIEW), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_TOP)), GetNuiScaleDimension(oPC, 50.0)));
    jRight = JsonArrayInsert(jRight, NuiProgress(NuiBind(ALC_BIND_TOX)));
    jRight = JsonArrayInsert(jRight, NuiLabel(NuiBind(ALC_BIND_TOX_LBL), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)));

    json jBrew = NuiEnabled(NuiId(NuiButton(JsonString("Warz")), ALC_BTN_BREW), NuiBind(ALC_BIND_BREW_ENA));
    json jClear = NuiId(NuiButton(JsonString("Opróżnij")), ALC_BTN_CLEAR);
    json jBtnRow = JsonArrayInsert(JsonArrayInsert(JsonArray(), jBrew), jClear);
    jRight = JsonArrayInsert(jRight, NuiHeight(NuiRow(jBtnRow), fBtnH));
    json jRightCol = NuiCol(jRight);

    json jMain = JsonArrayInsert(JsonArrayInsert(JsonArray(), jLeftCol), jRightCol);

    // recipe book
    json jRbLbl = NuiLabel(NuiBind(ALC_BIND_RB_LABEL), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    json jRbTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jRbLbl, 0.0, TRUE));
    json jRbList = NuiList(jRbTmpl, NuiBind(ALC_BIND_RB_COUNT), GetNuiScaleDimension(oPC, 24.0), TRUE, NUI_SCROLLBARS_Y);
    jRbList = NuiHeight(jRbList, GetNuiScaleDimension(oPC, 150.0));

    json jRoot = JsonArray();
    jRoot = JsonArrayInsert(jRoot, NuiRow(jTop));
    jRoot = JsonArrayInsert(jRoot, NuiHeight(NuiRow(jMain), GetNuiScaleDimension(oPC, 360.0)));
    jRoot = JsonArrayInsert(jRoot, NuiLabel(JsonString("Księga receptur"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)));
    jRoot = JsonArrayInsert(jRoot, jRbList);
    return NuiCol(jRoot);
}

void AlcOpenWindow(object oPC)
{
    AlcCreateCharTables(oPC);

    int nOld = NuiFindWindow(oPC, ALC_WINDOW);
    if(nOld)
    {
        NuiDestroy(oPC, nOld);
    }

    json jWin = NuiWindow(AlcBuildLayout(oPC),
        JsonString("Alchemia"),
        NuiBind(ALC_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE));

    int nToken = NuiCreate(oPC, jWin, ALC_WINDOW, ALC_EV_SCRIPT);
    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH)) - GetNuiScaleDimension(oPC, ALC_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - GetNuiScaleDimension(oPC, ALC_H)) / 2.0;
    NuiSetBind(oPC, nToken, ALC_WIN_GEOM, NuiRect(fCX, fCY, GetNuiScaleDimension(oPC, ALC_W), GetNuiScaleDimension(oPC, ALC_H)));
    NuiSetBind(oPC, nToken, ALC_BIND_HEAT, JsonInt(40));
    NuiSetBindWatch(oPC, nToken, ALC_BIND_HEAT, TRUE);

    SetLocalJson(oPC, ALC_LVAR_SLOTS, JsonArray());
    AlcRefreshAll(oPC, nToken);
}

#include "lib_alc_def"

// ----------------------------------------------------------------
// Toxicity
// ----------------------------------------------------------------

int AlcGetTox(object oPC)
{
    return AlcGetStat(oPC, ALC_STAT_TOX);
}

void AlcRemoveTagged(object oPC, string sTag)
{
    effect e = GetFirstEffect(oPC);
    while(GetIsEffectValid(e))
    {
        if(GetEffectTag(e) == sTag) RemoveEffect(oPC, e);
        e = GetNextEffect(oPC);
    }
}

// Duration is short on purpose: a stale debuff expires on its own if the tick loop dies.
void AlcApplyToxPenalties(object oPC)
{
    AlcRemoveTagged(oPC, ALC_TAG_TOX);
    int nTox = AlcGetTox(oPC);
    if(nTox < ALC_TOX_TIER1) return;

    effect eFx = EffectAbilityDecrease(ABILITY_DEXTERITY, 1);
    if(nTox >= ALC_TOX_TIER2)
    {
        eFx = EffectLinkEffects(eFx, EffectAbilityDecrease(ABILITY_DEXTERITY, 1));
        eFx = EffectLinkEffects(eFx, EffectAbilityDecrease(ABILITY_CONSTITUTION, 2));
    }
    if(nTox >= ALC_TOX_TIER3)
    {
        eFx = EffectLinkEffects(eFx, EffectAbilityDecrease(ABILITY_DEXTERITY, 1));
        eFx = EffectLinkEffects(eFx, EffectMovementSpeedDecrease(25));
    }
    eFx = TagEffect(SupernaturalEffect(eFx), ALC_TAG_TOX);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eFx, oPC, ALC_TOX_TICK * 2.0);
}

void AlcAddTox(object oPC, int nDelta)
{
    int nOld = AlcGetTox(oPC);
    int nNew = nOld + nDelta;
    if(nNew < 0) nNew = 0;
    if(nNew > ALC_TOX_MAX) nNew = ALC_TOX_MAX;
    AlcSetStat(oPC, ALC_STAT_TOX, nNew);

    if(nNew >= ALC_TOX_TIER3 && nOld < ALC_TOX_TIER3)
        SendMessageToPC(oPC, "[Alchemia] Zyly czernieja, a swiat wiruje. Twoje cialo odmawia posluszenstwa!");
    else if(nNew >= ALC_TOX_TIER2 && nOld < ALC_TOX_TIER2)
        SendMessageToPC(oPC, "[Alchemia] Dlonie drza ci jak w goraczce. Trucizny zbyt dlugo krazyly w krwi.");
    else if(nNew >= ALC_TOX_TIER1 && nOld < ALC_TOX_TIER1)
        SendMessageToPC(oPC, "[Alchemia] Zoladek podchodzi ci do gardla. Eliksiry zaczynaja cie truc.");
    else if(nNew < ALC_TOX_TIER1 && nOld >= ALC_TOX_TIER1)
        SendMessageToPC(oPC, "[Alchemia] Mdlosci ustepuja. Krew znow plynie czysto.");

    AlcApplyToxPenalties(oPC);

    int nToken = NuiFindWindow(oPC, ALC_WINDOW);
    if(nToken != 0) AlcRefreshCauldron(oPC, nToken);
}

void AlcToxTick(object oPC, int nGen)
{
    if(!GetIsObjectValid(oPC) || GetLocalInt(oPC, ALC_LVAR_TICKING) != nGen) return;

    int nTox = AlcGetTox(oPC);
    if(nTox > 0)
    {
        if(nTox >= ALC_TOX_TIER3 && !GetIsDead(oPC))
        {
            SendMessageToPC(oPC, "[Alchemia] Trucizna wypala ci zyly od srodka.");
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(d6(), DAMAGE_TYPE_ACID), oPC);
        }
        AlcAddTox(oPC, -1);
    }
    DelayCommand(ALC_TOX_TICK, AlcToxTick(oPC, nGen));
}

void AlcStartTick(object oPC)
{
    int nGen = GetLocalInt(oPC, ALC_LVAR_TICKING) + 1;
    SetLocalInt(oPC, ALC_LVAR_TICKING, nGen);
    DelayCommand(ALC_TOX_TICK, AlcToxTick(oPC, nGen));
    AlcApplyToxPenalties(oPC);
}

// ----------------------------------------------------------------
// Progression
// ----------------------------------------------------------------

void AlcAddXp(object oPC, int nXp)
{
    int nOldLvl = AlcGetLevel(oPC);
    AlcSetStat(oPC, ALC_STAT_XP, AlcGetStat(oPC, ALC_STAT_XP) + nXp);
    int nNewLvl = AlcGetLevel(oPC);
    if(nNewLvl > nOldLvl)
        SendMessageToPC(oPC, "[Alchemia] Twoja wprawa rosnie. Poziom alchemika: " + IntToString(nNewLvl) + ".");
}

// ----------------------------------------------------------------
// Cauldron state
// ----------------------------------------------------------------

int AlcCountInSlots(json jSlots, int nId)
{
    int nCount = 0;
    int i;
    for(i = 0; i < JsonGetLength(jSlots); i++)
        if(JsonGetInt(JsonArrayGet(jSlots, i)) == nId) nCount++;
    return nCount;
}

json AlcGetSums(json jSlots)
{
    int nV; int nI; int nM; int nU;
    int i;
    for(i = 0; i < JsonGetLength(jSlots); i++)
    {
        json jR = AlcGetReagent(JsonGetInt(JsonArrayGet(jSlots, i)));
        if(JsonGetType(jR) == JSON_TYPE_NULL) continue;
        nV += JsonGetInt(JsonObjectGet(jR, "v"));
        nI += JsonGetInt(JsonObjectGet(jR, "i"));
        nM += JsonGetInt(JsonObjectGet(jR, "m"));
        nU += JsonGetInt(JsonObjectGet(jR, "u"));
    }
    json jSums = JsonArray();
    jSums = JsonArrayInsert(jSums, JsonInt(nV));
    jSums = JsonArrayInsert(jSums, JsonInt(nI));
    jSums = JsonArrayInsert(jSums, JsonInt(nM));
    jSums = JsonArrayInsert(jSums, JsonInt(nU));
    return jSums;
}

json AlcMatchSlots(json jSlots)
{
    json jS = AlcGetSums(jSlots);
    return AlcFindRecipe(JsonGetInt(JsonArrayGet(jS, 0)), JsonGetInt(JsonArrayGet(jS, 1)),
                         JsonGetInt(JsonArrayGet(jS, 2)), JsonGetInt(JsonArrayGet(jS, 3)), ALC_MAX_DIST);
}

int AlcIsBrewing(object oPC)
{
    return GetLocalInt(oPC, ALC_LVAR_SESSION) != 0;
}

void AlcReturnSlots(object oPC)
{
    DeleteLocalInt(oPC, ALC_LVAR_SESSION);
    SetLocalJson(oPC, ALC_LVAR_SLOTS, JsonArray());
}

// ----------------------------------------------------------------
// Effects of drinking
// ----------------------------------------------------------------

void AlcApplyRecipeEffect(object oPC, string sEffect, int nQuality)
{
    float fDur = 120.0 * nQuality;
    effect eFx;
    string sMsg;

    if(sEffect == "REGEN")
    {
        eFx = EffectRegenerate(nQuality + 1, 6.0);
        sMsg = "Cieplo rozlewa sie po ranach. Cialo samo zasklepia pekniecia.";
    }
    else if(sEffect == "ACSKIN")
    {
        eFx = EffectACIncrease(1 + nQuality, AC_NATURAL_BONUS);
        sMsg = "Skora sztywnieje i szarzeje jak kamien.";
    }
    else if(sEffect == "BERSERK")
    {
        eFx = EffectAbilityIncrease(ABILITY_STRENGTH, nQuality + 1);
        eFx = EffectLinkEffects(eFx, EffectDamageIncrease(nQuality, DAMAGE_TYPE_FIRE));
        eFx = EffectLinkEffects(eFx, EffectACDecrease(2, AC_DODGE_BONUS));
        sMsg = "Krew wrze. Chcesz tylko ciac i rwac.";
    }
    else if(sEffect == "SHADOW")
    {
        eFx = EffectSkillIncrease(SKILL_HIDE, 4 * nQuality);
        eFx = EffectLinkEffects(eFx, EffectSkillIncrease(SKILL_MOVE_SILENTLY, 4 * nQuality));
        sMsg = "Mrok przylega do ciebie jak druga skora.";
    }
    else if(sEffect == "VAMPIRE")
    {
        eFx = EffectTemporaryHitpoints(10 * nQuality);
        eFx = EffectLinkEffects(eFx, EffectAbilityDecrease(ABILITY_CHARISMA, 2));
        sMsg = "Cos obcego budzi sie w twoich zylach. Glod... i sila.";
    }
    else if(sEffect == "VIGIL")
    {
        eFx = EffectSeeInvisible();
        eFx = EffectLinkEffects(eFx, EffectUltravision());
        eFx = EffectLinkEffects(eFx, EffectSkillIncrease(SKILL_SPOT, 3 * nQuality));
        eFx = EffectLinkEffects(eFx, EffectSkillIncrease(SKILL_LISTEN, 3 * nQuality));
        sMsg = "Ciemnosc blednie, a w cieniach dostrzegasz ruch.";
    }
    else if(sEffect == "ANTIDOTE")
    {
        effect e = GetFirstEffect(oPC);
        while(GetIsEffectValid(e))
        {
            int nType = GetEffectType(e);
            if(nType == EFFECT_TYPE_POISON || nType == EFFECT_TYPE_DISEASE) RemoveEffect(oPC, e);
            e = GetNextEffect(oPC);
        }
        AlcAddTox(oPC, -(15 + 10 * nQuality));
        SendMessageToPC(oPC, "[Alchemia] Gorycz wypala trucizne. Oddech staje sie lzejszy.");
        return;
    }
    else return;

    string sTag = "ALC_BUFF_" + sEffect;
    AlcRemoveTagged(oPC, sTag);
    eFx = TagEffect(SupernaturalEffect(eFx), sTag);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eFx, oPC, fDur);
    SendMessageToPC(oPC, "[Alchemia] " + sMsg);
}

void AlcDrink(object oPC, int nRecipe, int nQuality)
{
    json jRec = AlcGetRecipe(nRecipe);
    if(JsonGetType(jRec) == JSON_TYPE_NULL) return;
    if(GetIsDead(oPC)) return;
    if(!AlcTakeFlask(oPC, nRecipe, nQuality)) return;

    AssignCommand(oPC, ActionPlayAnimation(ANIMATION_FIREFORGET_DRINK_POTION, 1.0));
    SendMessageToPC(oPC, "[Alchemia] Wypijasz: " + JsonGetString(JsonObjectGet(jRec, "name")) + " (" + AlcQualityName(nQuality) + ").");
    AlcApplyRecipeEffect(oPC, JsonGetString(JsonObjectGet(jRec, "effect")), nQuality);
    AlcAddTox(oPC, JsonGetInt(JsonObjectGet(jRec, "tox")));
}

// ----------------------------------------------------------------
// Foraging
// ----------------------------------------------------------------

void AlcForage(object oPC, object oSpot)
{
    string sSource = GetLocalString(oSpot, "ALC_SOURCE");
    if(sSource == "") return;

    string sKey = "forage_" + GetTag(oSpot);
    int nNow = AlcNow();
    if(nNow - AlcGetStat(oPC, sKey) < ALC_FORAGE_CD)
    {
        SendMessageToPC(oPC, "[Alchemia] Ktos juz tu grzebal. Poczekaj, az ziemia znow cos wypusci.");
        return;
    }
    AlcSetStat(oPC, sKey, nNow);

    AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0, 3.0));

    int nFinds = 1;
    if(d100() <= 20 + 10 * AlcGetLevel(oPC) + GetSkillRank(SKILL_LORE, oPC) / 2) nFinds++;

    int i;
    for(i = 0; i < nFinds; i++)
    {
        int nId = AlcRandomReagentFromSource(sSource);
        if(nId == 0) continue;
        AlcAddReagent(oPC, nId, 1);
        json jR = AlcGetReagent(nId);
        SendMessageToPC(oPC, "[Alchemia] Znajdujesz: " + JsonGetString(JsonObjectGet(jR, "name")) + ". " + JsonGetString(JsonObjectGet(jR, "flavor")));
    }

    int nToken = NuiFindWindow(oPC, ALC_WINDOW);
    if(nToken != 0) AlcFeedAll(oPC, nToken);
}

// ----------------------------------------------------------------
// Brewing
// ----------------------------------------------------------------

void AlcBackfire(object oPC, int nDamage, string sMsg)
{
    SendMessageToPC(oPC, sMsg);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(nDamage, DAMAGE_TYPE_FIRE), oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_FLAME_S), oPC);
}

void AlcFinishBrew(object oPC)
{
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    AlcReturnSlots(oPC);

    int i;
    for(i = 0; i < JsonGetLength(jSlots); i++)
    {
        int nId = JsonGetInt(JsonArrayGet(jSlots, i));
        if(AlcGetReagentQty(oPC, nId) < AlcCountInSlots(jSlots, nId))
        {
            SendMessageToPC(oPC, "[Alchemia] Brakuje skladnikow - mikstura nie powstala.");
            int nT = NuiFindWindow(oPC, ALC_WINDOW);
            if(nT != 0) AlcFeedAll(oPC, nT);
            return;
        }
    }
    for(i = 0; i < JsonGetLength(jSlots); i++)
        AlcTakeReagent(oPC, JsonGetInt(JsonArrayGet(jSlots, i)), 1);

    int nLvl = AlcGetLevel(oPC);
    int nLore = GetSkillRank(SKILL_LORE, oPC);
    json jRec = AlcMatchSlots(jSlots);

    if(JsonGetType(jRec) == JSON_TYPE_NULL)
    {
        AlcBackfire(oPC, d4(), "[Alchemia] Mieszanina syczy, pieni sie i pryska ci w twarz. Gorzki, bezuzyteczny szlam.");
        AlcAddTox(oPC, 8);
        AlcAddXp(oPC, 3);
    }
    else
    {
        int nRecId  = JsonGetInt(JsonObjectGet(jRec, "id"));
        string sName = JsonGetString(JsonObjectGet(jRec, "name"));
        int nDist   = JsonGetInt(JsonObjectGet(jRec, "dist"));
        int nFail   = 30 - 5 * nLvl - nLore / 4;
        if(nFail < 3) nFail = 3;
        if(nFail > 40) nFail = 40;

        if(nLvl < JsonGetInt(JsonObjectGet(jRec, "min_level")))
        {
            AlcBackfire(oPC, d6(), "[Alchemia] Receptura przerasta twoja wprawe - kociol kipi i wybucha ci w dlonie!");
            AlcAddTox(oPC, 5);
            AlcAddXp(oPC, 3);
        }
        else if(d100() <= nFail)
        {
            SendMessageToPC(oPC, "[Alchemia] Wywar zwarzyl sie w najgorszym momencie. Skladniki przepadly.");
            AlcAddXp(oPC, 3);
        }
        else
        {
            int nQuality;
            if(nDist == 0)
                nQuality = (nLvl >= 3 && d100() <= 30 + nLore) ? 3 : 2;
            else
                nQuality = (d100() <= nLvl * 10) ? 2 : 1;

            int bNew = !AlcIsKnown(oPC, nRecId);
            AlcAddFlask(oPC, nRecId, nQuality);
            AlcMarkKnown(oPC, nRecId);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_HEAD_NATURE), oPC);

            if(bNew)
            {
                SendMessageToPC(oPC, "[Alchemia] Odkrywasz nowa recepture: " + sName + "!");
                AlcAddXp(oPC, 40);
            }
            else
                AlcAddXp(oPC, 8 + 4 * nQuality);

            SendMessageToPC(oPC, "[Alchemia] Powstaje flakon: " + sName + " (" + AlcQualityName(nQuality) + "). " + JsonGetString(JsonObjectGet(jRec, "flavor")));
        }
    }

    int nToken = NuiFindWindow(oPC, ALC_WINDOW);
    if(nToken != 0)
    {
        NuiSetBind(oPC, nToken, ALC_BIND_PROGRESS, JsonFloat(0.0));
        NuiSetBind(oPC, nToken, ALC_BIND_STATUS, JsonString("Kociol stygnie. Mozesz warzyc ponownie."));
        AlcFeedAll(oPC, nToken);
    }
}

void AlcBrewStep(object oPC, int nSession, int nStep)
{
    if(!GetIsObjectValid(oPC) || GetLocalInt(oPC, ALC_LVAR_SESSION) != nSession) return;

    int nToken = NuiFindWindow(oPC, ALC_WINDOW);
    if(nToken == 0)
    {
        AlcReturnSlots(oPC);
        return;
    }

    if(nStep >= ALC_BREW_SECONDS)
    {
        AlcFinishBrew(oPC);
        return;
    }

    string sLine;
    switch(nStep % 4)
    {
        case 0: sLine = "Wywar bulgocze leniwie..."; break;
        case 1: sLine = "Geste opary unosza sie nad kotlem..."; break;
        case 2: sLine = "Ciecz zmienia barwe, jakby zyla wlasnym zyciem..."; break;
        case 3: sLine = "Kociol syczy zlowrogo."; break;
    }
    NuiSetBind(oPC, nToken, ALC_BIND_STATUS, JsonString(sLine));
    NuiSetBind(oPC, nToken, ALC_BIND_PROGRESS, JsonFloat(IntToFloat(nStep + 1) / IntToFloat(ALC_BREW_SECONDS)));
    DelayCommand(1.0, AlcBrewStep(oPC, nSession, nStep + 1));
}

void AlcStartBrew(object oPC, int nToken)
{
    if(AlcIsBrewing(oPC)) return;
    if(GetIsInCombat(oPC))
    {
        SendMessageToPC(oPC, "[Alchemia] Nie czas na warzenie w ferworze walki.");
        return;
    }
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    if(JsonGetLength(jSlots) < ALC_MIN_SLOTS)
    {
        SendMessageToPC(oPC, "[Alchemia] Do kotla trzeba wrzucic co najmniej dwa skladniki.");
        return;
    }

    int nSession = GetLocalInt(oPC, ALC_LVAR_COUNTER) + 1;
    SetLocalInt(oPC, ALC_LVAR_COUNTER, nSession);
    SetLocalInt(oPC, ALC_LVAR_SESSION, nSession);

    NuiSetBind(oPC, nToken, ALC_BIND_PROGRESS, JsonFloat(0.0));
    NuiSetBind(oPC, nToken, ALC_BIND_EDIT_ENA, JsonBool(FALSE));
    NuiSetBind(oPC, nToken, ALC_BIND_BREW_ENA, JsonBool(FALSE));
    AssignCommand(oPC, ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0, IntToFloat(ALC_BREW_SECONDS)));
    AlcBrewStep(oPC, nSession, 0);
}

// ----------------------------------------------------------------
// UI feeding
// ----------------------------------------------------------------

string AlcDominantEssence(json jRec)
{
    int nV = JsonGetInt(JsonObjectGet(jRec, "v"));
    int nI = JsonGetInt(JsonObjectGet(jRec, "i"));
    int nM = JsonGetInt(JsonObjectGet(jRec, "m"));
    int nU = JsonGetInt(JsonObjectGet(jRec, "u"));
    string sName = "Vita";
    int nMax = nV;
    if(nI > nMax) { nMax = nI; sName = "Ignis"; }
    if(nM > nMax) { nMax = nM; sName = "Mors"; }
    if(nU > nMax) { nMax = nU; sName = "Umbra"; }
    return sName;
}

void AlcRefreshCauldron(object oPC, int nToken)
{
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    int nCount = JsonGetLength(jSlots);
    int bBusy = AlcIsBrewing(oPC);

    int i;
    for(i = 0; i < ALC_MAX_SLOTS; i++)
    {
        string sLbl = "- pusto -";
        if(i < nCount)
            sLbl = JsonGetString(JsonObjectGet(AlcGetReagent(JsonGetInt(JsonArrayGet(jSlots, i))), "name"));
        NuiSetBind(oPC, nToken, ALC_BIND_SLOT + IntToString(i), JsonString(sLbl));
    }

    json jS = AlcGetSums(jSlots);
    NuiSetBind(oPC, nToken, ALC_BIND_SUMS, JsonString(AlcEssenceText(JsonGetInt(JsonArrayGet(jS, 0)),
        JsonGetInt(JsonArrayGet(jS, 1)), JsonGetInt(JsonArrayGet(jS, 2)), JsonGetInt(JsonArrayGet(jS, 3)))));

    string sHint = "Kociol jest pusty. Dodaj skladniki z sakwy.";
    if(nCount == 1)
        sHint = "Jeden skladnik to jeszcze nie mikstura.";
    else if(nCount >= ALC_MIN_SLOTS)
    {
        json jRec = AlcMatchSlots(jSlots);
        if(JsonGetType(jRec) == JSON_TYPE_NULL)
            sHint = "Mieszanina jest bezksztaltna i martwa. Nic dobrego z niej nie wyjdzie.";
        else if(AlcIsKnown(oPC, JsonGetInt(JsonObjectGet(jRec, "id"))))
            sHint = "Rozpoznajesz recepture: " + JsonGetString(JsonObjectGet(jRec, "name")) + ".";
        else
            sHint = "Mieszanina drga dziwnym rytmem, jakby miala cel. Nie znasz jej jeszcze.";
    }
    NuiSetBind(oPC, nToken, ALC_BIND_HINT, JsonString(sHint));
    NuiSetBind(oPC, nToken, ALC_BIND_EDIT_ENA, JsonBool(!bBusy));
    NuiSetBind(oPC, nToken, ALC_BIND_BREW_ENA, JsonBool(!bBusy && nCount >= ALC_MIN_SLOTS));

    int nTox = AlcGetTox(oPC);
    NuiSetBind(oPC, nToken, ALC_BIND_TOX_BAR, JsonFloat(IntToFloat(nTox) / IntToFloat(ALC_TOX_MAX)));
    string sTier = "czysta krew";
    json jCol = NuiColor(120, 200, 120);
    if(nTox >= ALC_TOX_TIER3)      { sTier = "ZATRUCIE"; jCol = NuiColor(220, 60, 60); }
    else if(nTox >= ALC_TOX_TIER2) { sTier = "drzaczka"; jCol = NuiColor(230, 140, 60); }
    else if(nTox >= ALC_TOX_TIER1) { sTier = "mdlosci"; jCol = NuiColor(220, 200, 80); }
    NuiSetBind(oPC, nToken, ALC_BIND_TOX_LBL, JsonString("Toksyny: " + IntToString(nTox) + "/" + IntToString(ALC_TOX_MAX) + " (" + sTier + ")"));
    NuiSetBind(oPC, nToken, ALC_BIND_TOX_COL, jCol);
}

void AlcFeedPouch(object oPC, int nToken)
{
    json jPouch = AlcGetPouch(oPC);
    SetLocalJson(oPC, ALC_LVAR_POUCH, jPouch);
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);

    json jText = JsonArray();
    int i;
    for(i = 0; i < JsonGetLength(jPouch); i++)
    {
        json jR = JsonArrayGet(jPouch, i);
        int nFree = JsonGetInt(JsonObjectGet(jR, "qty")) - AlcCountInSlots(jSlots, JsonGetInt(JsonObjectGet(jR, "id")));
        string sLine = JsonGetString(JsonObjectGet(jR, "name")) + " x" + IntToString(nFree) + "  ["
            + IntToString(JsonGetInt(JsonObjectGet(jR, "v"))) + "/" + IntToString(JsonGetInt(JsonObjectGet(jR, "i"))) + "/"
            + IntToString(JsonGetInt(JsonObjectGet(jR, "m"))) + "/" + IntToString(JsonGetInt(JsonObjectGet(jR, "u"))) + "]";
        jText = JsonArrayInsert(jText, JsonString(sLine));
    }
    NuiSetBind(oPC, nToken, ALC_BIND_P_TEXT, jText);
    NuiSetBind(oPC, nToken, ALC_BIND_P_CNT, JsonInt(JsonGetLength(jPouch)));
}

void AlcFeedFlasks(object oPC, int nToken)
{
    json jFlasks = AlcGetFlasks(oPC);
    SetLocalJson(oPC, ALC_LVAR_FLASKS, jFlasks);

    json jText = JsonArray();
    int i;
    for(i = 0; i < JsonGetLength(jFlasks); i++)
    {
        json jF = JsonArrayGet(jFlasks, i);
        string sName = JsonGetString(JsonObjectGet(AlcGetRecipe(JsonGetInt(JsonObjectGet(jF, "recipe_id"))), "name"));
        jText = JsonArrayInsert(jText, JsonString(sName + " - " + AlcQualityName(JsonGetInt(JsonObjectGet(jF, "quality")))
            + " x" + IntToString(JsonGetInt(JsonObjectGet(jF, "qty")))));
    }
    NuiSetBind(oPC, nToken, ALC_BIND_F_TEXT, jText);
    NuiSetBind(oPC, nToken, ALC_BIND_F_CNT, JsonInt(JsonGetLength(jFlasks)));
}

void AlcFeedRecipes(object oPC, int nToken)
{
    json jAll = AlcGetAllRecipes();
    int nLvl = AlcGetLevel(oPC);

    json jText = JsonArray();
    json jCol = JsonArray();
    int i;
    for(i = 0; i < JsonGetLength(jAll); i++)
    {
        json jRec = JsonArrayGet(jAll, i);
        int nMin = JsonGetInt(JsonObjectGet(jRec, "min_level"));
        string sLine;
        json jC;
        if(AlcIsKnown(oPC, JsonGetInt(JsonObjectGet(jRec, "id"))))
        {
            sLine = JsonGetString(JsonObjectGet(jRec, "name")) + " (" + IntToString(nMin) + ") "
                + AlcEssenceText(JsonGetInt(JsonObjectGet(jRec, "v")), JsonGetInt(JsonObjectGet(jRec, "i")),
                                 JsonGetInt(JsonObjectGet(jRec, "m")), JsonGetInt(JsonObjectGet(jRec, "u")));
            jC = GetNuiColorNwnGold();
        }
        else if(nLvl >= nMin)
        {
            sLine = "??? - przewaza " + AlcDominantEssence(jRec) + " (poz. " + IntToString(nMin) + ")";
            jC = NuiColor(170, 170, 170);
        }
        else
        {
            sLine = "??? - wymaga poziomu " + IntToString(nMin);
            jC = NuiColor(100, 100, 100);
        }
        jText = JsonArrayInsert(jText, JsonString(sLine));
        jCol = JsonArrayInsert(jCol, jC);
    }
    NuiSetBind(oPC, nToken, ALC_BIND_R_TEXT, jText);
    NuiSetBind(oPC, nToken, ALC_BIND_R_COLOR, jCol);
    NuiSetBind(oPC, nToken, ALC_BIND_R_CNT, JsonInt(JsonGetLength(jAll)));
}

void AlcFeedAll(object oPC, int nToken)
{
    AlcFeedPouch(oPC, nToken);
    AlcFeedFlasks(oPC, nToken);
    AlcFeedRecipes(oPC, nToken);
    AlcRefreshCauldron(oPC, nToken);
    NuiSetBind(oPC, nToken, ALC_BIND_LEVEL, JsonString("Poziom alchemika: " + IntToString(AlcGetLevel(oPC))
        + "  (dosw. " + IntToString(AlcGetStat(oPC, ALC_STAT_XP)) + ")"));
}

// ----------------------------------------------------------------
// UI layout
// ----------------------------------------------------------------

json AlcLabel(string sText, float fH)
{
    return NuiHeight(NuiLabel(JsonString(sText), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)), fH);
}

json AlcBuildPouchColumn(object oPC)
{
    json jBtn = NuiButton(NuiBind(ALC_BIND_P_TEXT));
    jBtn = NuiId(jBtn, ALC_BTN_ADD);
    jBtn = NuiEnabled(jBtn, NuiBind(ALC_BIND_EDIT_ENA));
    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jBtn, 0.0, TRUE));

    json jList = NuiList(jTmpl, NuiBind(ALC_BIND_P_CNT), GetNuiScaleDimension(oPC, 28.0));
    jList = NuiHeight(jList, GetNuiScaleDimension(oPC, 390.0));

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, AlcLabel("Sakwa zielarza  [V/I/M/U]", GetNuiScaleDimension(oPC, 24.0)));
    jCol = JsonArrayInsert(jCol, jList);
    return NuiWidth(NuiGroup(NuiCol(jCol), TRUE, NUI_SCROLLBARS_NONE), GetNuiScaleDimension(oPC, 250.0));
}

json AlcBuildCauldronColumn(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, 32.0);
    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, AlcLabel("Kociol", GetNuiScaleDimension(oPC, 24.0)));

    int i;
    for(i = 0; i < ALC_MAX_SLOTS; i++)
    {
        json jSlot = NuiButton(NuiBind(ALC_BIND_SLOT + IntToString(i)));
        jSlot = NuiId(jSlot, ALC_BTN_SLOT + IntToString(i));
        jSlot = NuiEnabled(jSlot, NuiBind(ALC_BIND_EDIT_ENA));
        jSlot = NuiTooltip(jSlot, JsonString("Kliknij, aby wyjac skladnik z kotla."));
        jCol = JsonArrayInsert(jCol, NuiHeight(jSlot, fBtnH));
    }

    json jSums = NuiLabel(NuiBind(ALC_BIND_SUMS), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jCol = JsonArrayInsert(jCol, NuiHeight(jSums, GetNuiScaleDimension(oPC, 28.0)));

    json jHint = NuiHeight(NuiText(NuiBind(ALC_BIND_HINT), FALSE, NUI_SCROLLBARS_NONE), GetNuiScaleDimension(oPC, 70.0));
    jCol = JsonArrayInsert(jCol, jHint);

    jCol = JsonArrayInsert(jCol, NuiHeight(NuiProgress(NuiBind(ALC_BIND_PROGRESS)), GetNuiScaleDimension(oPC, 18.0)));
    json jStatus = NuiLabel(NuiBind(ALC_BIND_STATUS), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jCol = JsonArrayInsert(jCol, NuiHeight(jStatus, GetNuiScaleDimension(oPC, 28.0)));

    json jBrew = NuiButton(JsonString("Warz"));
    jBrew = NuiId(jBrew, ALC_BTN_BREW);
    jBrew = NuiEnabled(jBrew, NuiBind(ALC_BIND_BREW_ENA));
    json jClear = NuiButton(JsonString("Oproznij"));
    jClear = NuiId(jClear, ALC_BTN_CLEAR);
    jClear = NuiEnabled(jClear, NuiBind(ALC_BIND_EDIT_ENA));
    json jBtnRow = JsonArrayInsert(JsonArray(), NuiHeight(jBrew, fBtnH));
    jBtnRow = JsonArrayInsert(jBtnRow, NuiHeight(jClear, fBtnH));
    jCol = JsonArrayInsert(jCol, NuiRow(jBtnRow));

    return NuiWidth(NuiGroup(NuiCol(jCol), TRUE, NUI_SCROLLBARS_NONE), GetNuiScaleDimension(oPC, 240.0));
}

json AlcBuildRightColumn(object oPC)
{
    json jTox = NuiLabel(NuiBind(ALC_BIND_TOX_LBL), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTox = NuiStyleForegroundColor(jTox, NuiBind(ALC_BIND_TOX_COL));

    json jDrink = NuiButton(JsonString("Wypij"));
    jDrink = NuiId(jDrink, ALC_BTN_DRINK);
    json jFCell = JsonArrayInsert(JsonArray(), NuiListTemplateCell(
        NuiLabel(NuiBind(ALC_BIND_F_TEXT), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)), 0.0, TRUE));
    jFCell = JsonArrayInsert(jFCell, NuiListTemplateCell(jDrink, GetNuiScaleDimension(oPC, 64.0), FALSE));
    json jFList = NuiList(jFCell, NuiBind(ALC_BIND_F_CNT), GetNuiScaleDimension(oPC, 28.0));
    jFList = NuiHeight(jFList, GetNuiScaleDimension(oPC, 150.0));

    json jRLbl = NuiLabel(NuiBind(ALC_BIND_R_TEXT), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jRLbl = NuiStyleForegroundColor(jRLbl, NuiBind(ALC_BIND_R_COLOR));
    json jRCell = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jRLbl, 0.0, TRUE));
    json jRList = NuiList(jRCell, NuiBind(ALC_BIND_R_CNT), GetNuiScaleDimension(oPC, 24.0));
    jRList = NuiHeight(jRList, GetNuiScaleDimension(oPC, 150.0));

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiHeight(jTox, GetNuiScaleDimension(oPC, 24.0)));
    jCol = JsonArrayInsert(jCol, NuiHeight(NuiProgress(NuiBind(ALC_BIND_TOX_BAR)), GetNuiScaleDimension(oPC, 14.0)));
    jCol = JsonArrayInsert(jCol, AlcLabel("Flakony", GetNuiScaleDimension(oPC, 24.0)));
    jCol = JsonArrayInsert(jCol, jFList);
    jCol = JsonArrayInsert(jCol, AlcLabel("Ksiega receptur", GetNuiScaleDimension(oPC, 24.0)));
    jCol = JsonArrayInsert(jCol, jRList);
    return NuiGroup(NuiCol(jCol), TRUE, NUI_SCROLLBARS_NONE);
}

void CreateAlchemyWindow(object oPC)
{
    int nOpen = NuiFindWindow(oPC, ALC_WINDOW);
    if(nOpen != 0)
    {
        AlcFeedAll(oPC, nOpen);
        return;
    }

    AlcCreateCharTables(oPC);
    SetLocalJson(oPC, ALC_LVAR_SLOTS, JsonArray());
    DeleteLocalInt(oPC, ALC_LVAR_SESSION);

    float fW = GetNuiScaleDimension(oPC, ALC_W);
    float fH = GetNuiScaleDimension(oPC, ALC_H);
    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - fW) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - fH) / 2.0;
    json jGeom = NuiRect(fCX, fCY, fW, fH);

    json jLevel = NuiLabel(NuiBind(ALC_BIND_LEVEL), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    json jHeader = NuiRow(JsonArrayInsert(JsonArray(), NuiHeight(jLevel, GetNuiScaleDimension(oPC, 26.0))));

    json jBody = JsonArray();
    jBody = JsonArrayInsert(jBody, AlcBuildPouchColumn(oPC));
    jBody = JsonArrayInsert(jBody, AlcBuildCauldronColumn(oPC));
    jBody = JsonArrayInsert(jBody, AlcBuildRightColumn(oPC));

    json jRoot = JsonArray();
    jRoot = JsonArrayInsert(jRoot, jHeader);
    jRoot = JsonArrayInsert(jRoot, NuiRow(jBody));

    json jWin = NuiWindow(NuiCol(jRoot),
        JsonString("Pracownia Alchemika"),
        NuiBind(ALC_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE),
        JsonBool(TRUE));

    int nToken = NuiCreate(oPC, jWin, ALC_WINDOW, ALC_EV_SCRIPT);
    NuiSetBind(oPC, nToken, ALC_WIN_GEOM, jGeom);
    NuiSetBind(oPC, nToken, ALC_BIND_PROGRESS, JsonFloat(0.0));
    NuiSetBind(oPC, nToken, ALC_BIND_STATUS, JsonString("Kociol czeka na skladniki."));
    AlcFeedAll(oPC, nToken);
}

void AlcOnClientEnter(object oPC)
{
    AlcCreateCharTables(oPC);
    AlcReturnSlots(oPC);
    AlcStartTick(oPC);
}

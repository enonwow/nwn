#include "lib_alc_def"
#include "sql_alc"

void CreateAlcWindow(object oPC, object oCauldron);
void FeedAlcWindow(object oPC, int nToken);
void FeedAlcGrimoire(object oPC, int nToken);
void FeedAlcDetail(object oPC, int nToken, int nRecipe);

// ----------------------------------------------------------------
// Reagents: code string = digits of Vitae, Mortis, Ignis, Umbra
// ----------------------------------------------------------------

string AlcReagentCode(string sTag)
{
    if(sTag == "ALC_R_BLOODWORT") return "3000";
    if(sTag == "ALC_R_MANDRAKE")  return "2111";
    if(sTag == "ALC_R_GRAVEMOSS") return "0300";
    if(sTag == "ALC_R_BONEDUST")  return "0201";
    if(sTag == "ALC_R_BRIMSTONE") return "0030";
    if(sTag == "ALC_R_EMBERSCALE")return "1020";
    if(sTag == "ALC_R_BATWING")   return "0003";
    if(sTag == "ALC_R_NIGHTIVY")  return "0102";
    return "";
}

string AlcReagentName(string sTag)
{
    if(sTag == "ALC_R_BLOODWORT") return "Krwawnik";
    if(sTag == "ALC_R_MANDRAKE")  return "Korzen mandragory";
    if(sTag == "ALC_R_GRAVEMOSS") return "Trupi mech";
    if(sTag == "ALC_R_BONEDUST")  return "Proch kosci";
    if(sTag == "ALC_R_BRIMSTONE") return "Siarka piekielna";
    if(sTag == "ALC_R_EMBERSCALE")return "Luska zarnika";
    if(sTag == "ALC_R_BATWING")   return "Skrzydlo nietoperza";
    if(sTag == "ALC_R_NIGHTIVY")  return "Czarny bluszcz";
    return "";
}

int AlcReagentEssence(string sTag, int nEss)
{
    string sCode = AlcReagentCode(sTag);
    if(sCode == "") return 0;
    return StringToInt(GetSubString(sCode, nEss, 1));
}

object AlcCreateReagent(object oPC, string sTag, int nCount = 1)
{
    object oItem = CreateItemOnObject("nw_it_gem001", oPC, nCount);
    SetTag(oItem, sTag);
    SetName(oItem, AlcReagentName(sTag));
    SetIdentified(oItem, TRUE);
    SetDescription(oItem, "Skladnik alchemiczny. Pachnie ziemia, rdza i czyms, czego wolisz nie nazywac.");
    return oItem;
}

// ----------------------------------------------------------------
// Recipes (ids 1..6). Match order puts compound recipes first.
// ----------------------------------------------------------------

const int ALC_RECIPE_COUNT = 6;

int AlcMatchOrder(int nPos)
{
    switch(nPos)
    {
        case 0: return 5;
        case 1: return 6;
        case 2: return 1;
        case 3: return 2;
        case 4: return 3;
        case 5: return 4;
    }
    return 0;
}

string AlcRecipeName(int nRecipe)
{
    switch(nRecipe)
    {
        case 1: return "Wywar Zywej Krwi";
        case 2: return "Plynny Ogien";
        case 3: return "Szept Cienia";
        case 4: return "Esencja Grobu";
        case 5: return "Krew Zelaza";
        case 6: return "Lza Zapomnienia";
    }
    return "";
}

int AlcRecipeMin(int nRecipe, int nEss)
{
    switch(nRecipe)
    {
        case 1: return nEss == ALC_ESS_VITAE ? 5 : 0;
        case 2: return nEss == ALC_ESS_IGNIS ? 5 : 0;
        case 3: return nEss == ALC_ESS_UMBRA ? 5 : 0;
        case 4: return nEss == ALC_ESS_MORTIS ? 5 : 0;
        case 5: return (nEss == ALC_ESS_VITAE || nEss == ALC_ESS_IGNIS) ? 3 : 0;
        case 6: return (nEss == ALC_ESS_MORTIS || nEss == ALC_ESS_UMBRA) ? 3 : 0;
    }
    return 0;
}

int AlcRecipeTempLo(int nRecipe)
{
    switch(nRecipe)
    {
        case 1: return 40;
        case 2: return 70;
        case 3: return 20;
        case 4: return 50;
        case 5: return 60;
        case 6: return 30;
    }
    return 0;
}

int AlcRecipeTempHi(int nRecipe)
{
    switch(nRecipe)
    {
        case 1: return 60;
        case 2: return 80;
        case 3: return 40;
        case 4: return 70;
        case 5: return 80;
        case 6: return 50;
    }
    return 0;
}

string AlcRecipeHint(int nRecipe)
{
    switch(nRecipe)
    {
        case 1: return "Stare zielarki szepcza o wywarze, ktory zamyka rany. Ma pachniec zelazem i zywa krwia, a ogien pod nim ma ledwie tlic sie w pol sily.";
        case 2: return "Kowale z Dolnego Miasta opowiadaja o plynie, ktory plonie na wodzie. Wymaga siarki i ognia buzujacego niemal na granicy wybuchu.";
        case 3: return "Zlodzieje przysiegaja na mikstura, ktora zamienia czlowieka w plotke. Warzy sie ja chlodno, w ciemnosci i ciszy.";
        case 4: return "Kaplani cmentarni nacieraja nia kosci, by spoczywaly w spokoju. Potrzeba sporo grobowej wilgoci i umiarkowanego zaru.";
        case 5: return "Najemnicy pija ja przed szturmem. Zyciodajna ziemia i ogien musza tu sie zmieszac, a kociol ma byc goracy, lecz nie szalony.";
        case 6: return "Mowia, ze kto ja wypije, zapomni nawet o chorobie. Smierc i cien, mieszane w chlodzie.";
    }
    return "";
}

int AlcRank(object oPC)
{
    int nRank = 1 + AlcGetMeta(oPC, "brews") / 4;
    return nRank > 5 ? 5 : nRank;
}

string AlcRankName(int nRank)
{
    switch(nRank)
    {
        case 1: return "Uczen";
        case 2: return "Czeladnik";
        case 3: return "Adept";
        case 4: return "Mistrz";
    }
    return "Arcymistrz";
}

string AlcRecipeNeedText(int nRecipe)
{
    string sOut = "";
    int i;
    for(i = 0; i < 4; i++)
    {
        int nMin = AlcRecipeMin(nRecipe, i);
        if(nMin <= 0) continue;
        string sLbl = i == 0 ? "Vitae" : i == 1 ? "Mortis" : i == 2 ? "Ignis" : "Umbra";
        sOut += (sOut == "" ? "" : ", ") + sLbl + " >= " + IntToString(nMin);
    }
    return sOut;
}

// ----------------------------------------------------------------
// Brewing state
// ----------------------------------------------------------------

json AlcGetSlots(object oPC)
{
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    if(JsonGetType(jSlots) != JSON_TYPE_ARRAY || JsonGetLength(jSlots) != ALC_SLOT_COUNT)
    {
        jSlots = JsonArray();
        int i;
        for(i = 0; i < ALC_SLOT_COUNT; i++)
            jSlots = JsonArrayInsert(jSlots, JsonString(""));
        SetLocalJson(oPC, ALC_LVAR_SLOTS, jSlots);
    }
    return jSlots;
}

int AlcProfile(object oPC, int nEss)
{
    json jSlots = AlcGetSlots(oPC);
    int nSum = 0;
    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        object oItem = GetObjectByUUID(JsonGetString(JsonArrayGet(jSlots, i)));
        if(GetIsObjectValid(oItem) && GetItemPossessor(oItem) == oPC)
            nSum += AlcReagentEssence(GetTag(oItem), nEss);
    }
    return nSum;
}

int AlcLoadedCount(object oPC)
{
    json jSlots = AlcGetSlots(oPC);
    int nCount = 0;
    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        object oItem = GetObjectByUUID(JsonGetString(JsonArrayGet(jSlots, i)));
        if(GetIsObjectValid(oItem) && GetItemPossessor(oItem) == oPC)
            nCount++;
    }
    return nCount;
}

int AlcSlotUses(object oPC, string sUuid)
{
    json jSlots = AlcGetSlots(oPC);
    int nUses = 0;
    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
        if(JsonGetString(JsonArrayGet(jSlots, i)) == sUuid) nUses++;
    return nUses;
}

void AlcConsumeReagents(object oPC)
{
    json jSlots = AlcGetSlots(oPC);
    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        object oItem = GetObjectByUUID(JsonGetString(JsonArrayGet(jSlots, i)));
        if(!GetIsObjectValid(oItem) || GetItemPossessor(oItem) != oPC) continue;
        if(GetItemStackSize(oItem) > 1)
            SetItemStackSize(oItem, GetItemStackSize(oItem) - 1);
        else
            DestroyObject(oItem);
    }
    DeleteLocalJson(oPC, ALC_LVAR_SLOTS);
}

string AlcTempState(int nTemp)
{
    if(nTemp < 20) return "Kociol stygnie... ledwie czuc cieplo.";
    if(nTemp < 45) return "Wywar ledwie drzy pod powierzchnia.";
    if(nTemp < 70) return "Powierzchnia faluje i leniwie bulgocze.";
    if(nTemp < ALC_BLAST_TEMP) return "Para syczy, kociol dygocze na trojnogu!";
    return "Plomienie liza krawedzie. ZA GORACO!";
}

// ----------------------------------------------------------------
// Result of a brew
// ----------------------------------------------------------------

object AlcCreatePotion(object oPC, int nRecipe, int nQuality)
{
    object oPotion = CreateItemOnObject("nw_it_mpotion001", oPC);
    itemproperty ip = GetFirstItemProperty(oPotion);
    while(GetIsItemPropertyValid(ip))
    {
        RemoveItemProperty(oPotion, ip);
        ip = GetFirstItemProperty(oPotion);
    }
    string sGrade = nQuality >= 80 ? "Doskonaly" : nQuality >= 55 ? "Czysty" : "Metny";
    SetTag(oPotion, ALC_TAG_POTION);
    SetName(oPotion, AlcRecipeName(nRecipe) + " (" + sGrade + ")");
    SetIdentified(oPotion, TRUE);
    SetDescription(oPotion, "Flakonik cieplego szkla; zawartosc obraca sie leniwie, jakby zyla wlasnym zyciem. Jakosc: " + IntToString(nQuality) + "/100.");
    SetLocalInt(oPotion, ALC_LVAR_POTION, nRecipe);
    SetLocalInt(oPotion, ALC_LVAR_QUALITY, nQuality);
    AddItemProperty(DURATION_TYPE_PERMANENT,
        ItemPropertyCastSpell(IP_CONST_CASTSPELL_UNIQUE_POWER_SELF_ONLY, IP_CONST_CASTSPELL_NUMUSES_SINGLE_USE), oPotion);
    return oPotion;
}

object AlcCreateSludge(object oPC)
{
    object oItem = CreateItemOnObject("nw_it_mpotion001", oPC);
    itemproperty ip = GetFirstItemProperty(oItem);
    while(GetIsItemPropertyValid(ip))
    {
        RemoveItemProperty(oItem, ip);
        ip = GetFirstItemProperty(oItem);
    }
    SetTag(oItem, ALC_TAG_SLUDGE);
    SetName(oItem, "Cuchnaca breja");
    SetIdentified(oItem, TRUE);
    SetDescription(oItem, "Szara, tluszczowa maz, ktora kiedys miala byc czyms wiecej. Nadaje sie najwyzej do smarowania osi.");
    return oItem;
}

void AlcBlast(object oPC, string sMsg)
{
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_FIREBALL), oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(d6(2) + 2, DAMAGE_TYPE_FIRE), oPC);
    SendMessageToPC(oPC, sMsg);
}

int AlcFindRecipe(object oPC)
{
    int nPos;
    for(nPos = 0; nPos < ALC_RECIPE_COUNT; nPos++)
    {
        int nRecipe = AlcMatchOrder(nPos);
        int bOk = TRUE;
        int nEss;
        for(nEss = 0; nEss < 4; nEss++)
            if(AlcProfile(oPC, nEss) < AlcRecipeMin(nRecipe, nEss)) bOk = FALSE;
        if(bOk) return nRecipe;
    }
    return 0;
}

int AlcQuality(object oPC, int nRecipe, int nTemp)
{
    int nSurplus = 0;
    int nEss;
    for(nEss = 0; nEss < 4; nEss++)
        if(AlcRecipeMin(nRecipe, nEss) > 0)
            nSurplus += AlcProfile(oPC, nEss) - AlcRecipeMin(nRecipe, nEss);

    int nMid = (AlcRecipeTempLo(nRecipe) + AlcRecipeTempHi(nRecipe)) / 2;
    int nSpan = (AlcRecipeTempHi(nRecipe) - AlcRecipeTempLo(nRecipe)) / 2;
    int nOff = abs(nTemp - nMid);
    int nTempScore = 20 - (nOff * 20) / (nSpan > 0 ? nSpan : 1);

    int nQ = 40 + (nSurplus * 6 > 30 ? 30 : nSurplus * 6) + nTempScore + AlcRank(oPC) * 3;
    return nQ > 100 ? 100 : nQ;
}

void AlcBrew(object oPC)
{
    int nLoaded = AlcLoadedCount(oPC);
    if(nLoaded < 2)
    {
        SendMessageToPC(oPC, "Do kotla trzeba wrzucic przynajmniej dwa skladniki.");
        return;
    }

    int nTemp = GetLocalInt(oPC, ALC_LVAR_TEMP);
    int nRecipe = AlcFindRecipe(oPC);
    int bUnstable = AlcProfile(oPC, ALC_ESS_VITAE) >= 3 && AlcProfile(oPC, ALC_ESS_MORTIS) >= 3;
    int bBlast = (nTemp >= ALC_BLAST_TEMP && AlcProfile(oPC, ALC_ESS_IGNIS) >= 3)
              || (bUnstable && d2() == 1);

    int nQuality = nRecipe > 0 ? AlcQuality(oPC, nRecipe, nTemp) : 0;

    AlcConsumeReagents(oPC);
    AssignCommand(oPC, PlayAnimation(ANIMATION_LOOPING_GET_LOW, 1.0, 2.0));

    if(bBlast)
    {
        AlcBlast(oPC, "Kociol pekl z hukiem! Gorace odlamki szkla i para rania ci twarz.");
        return;
    }

    if(nRecipe == 0)
    {
        AlcCreateSludge(oPC);
        SendMessageToPC(oPC, "Mikstura zwarzyla sie w szara breje. Skladniki nie chca ze soba wspolgrac.");
        return;
    }

    if(nTemp < AlcRecipeTempLo(nRecipe) || nTemp > AlcRecipeTempHi(nRecipe))
    {
        AlcCreateSludge(oPC);
        SendMessageToPC(oPC, nTemp < AlcRecipeTempLo(nRecipe)
            ? "Wywar zbyt zimny - esencje nie chca sie zwiazac. Zostala breja."
            : "Wywar przypalil sie na dnie. Czuc swad, lecz nie moc.");
        return;
    }

    AlcCreatePotion(oPC, nRecipe, nQuality);
    int bNew = AlcRecordBrew(oPC, nRecipe, nQuality);
    AlcSetMeta(oPC, "brews", AlcGetMeta(oPC, "brews") + 1);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_HEAD_MIND), oPC);

    if(bNew)
        SendMessageToPC(oPC, "Odkrywasz recepture: " + AlcRecipeName(nRecipe) + "! Wpisujesz ja do grimuaru.");
    else
        SendMessageToPC(oPC, "Flakonik nabiera barwy i gestosci - " + AlcRecipeName(nRecipe) + ".");

    int nRank = AlcRank(oPC);
    if(nRank > AlcGetMeta(oPC, "rank_seen"))
    {
        AlcSetMeta(oPC, "rank_seen", nRank);
        FloatingTextStringOnCreature("Ranga alchemika: " + AlcRankName(nRank), oPC, FALSE);
    }
}

// ----------------------------------------------------------------
// Potion effects
// ----------------------------------------------------------------

void AlcHandleActivation(object oPC, object oItem)
{
    if(GetTag(oItem) != ALC_TAG_POTION) return;

    int nRecipe = GetLocalInt(oItem, ALC_LVAR_POTION);
    int nQ = GetLocalInt(oItem, ALC_LVAR_QUALITY);
    float fDur = 120.0 * (1.0 + IntToFloat(nQ) / 50.0);
    effect eEff;

    switch(nRecipe)
    {
        case 1:
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectHeal(10 + nQ / 3), oPC);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_HEALING_M), oPC);
            break;
        case 2:
            eEff = EffectDamageIncrease(nQ >= 80 ? DAMAGE_BONUS_2d6 : DAMAGE_BONUS_1d6, DAMAGE_TYPE_FIRE);
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEff, oPC, fDur);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_FLAME_S), oPC);
            break;
        case 3:
            eEff = EffectLinkEffects(EffectSkillIncrease(SKILL_HIDE, 4 + nQ / 20),
                                     EffectSkillIncrease(SKILL_MOVE_SILENTLY, 4 + nQ / 20));
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEff, oPC, fDur);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_HEAD_EVIL), oPC);
            break;
        case 4:
            eEff = EffectDamageImmunityIncrease(DAMAGE_TYPE_NEGATIVE, 25 + nQ / 4);
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEff, oPC, fDur);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DEATH), oPC);
            break;
        case 5:
            eEff = EffectLinkEffects(EffectAbilityIncrease(ABILITY_STRENGTH, 2 + nQ / 50),
                                     EffectTemporaryHitpoints(nQ / 5));
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eEff, oPC, fDur);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_IMPROVE_ABILITY_SCORE), oPC);
            break;
        case 6:
            eEff = GetFirstEffect(oPC);
            while(GetIsEffectValid(eEff))
            {
                int nType = GetEffectType(eEff);
                if(nType == EFFECT_TYPE_POISON || nType == EFFECT_TYPE_DISEASE || nType == EFFECT_TYPE_CURSE)
                    RemoveEffect(oPC, eEff);
                eEff = GetNextEffect(oPC);
            }
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_REMOVE_CONDITION), oPC);
            break;
        default:
            return;
    }
    SendMessageToPC(oPC, "Wypijasz " + AlcRecipeName(nRecipe) + ". Smak zostaje na jezyku jak popiol.");
}

// ----------------------------------------------------------------
// Targeting
// ----------------------------------------------------------------

void AlcOnPlayerTarget(object oPC)
{
    int nToken = NuiFindWindow(oPC, ALC_WINDOW);
    if(nToken == 0) return;

    int nSlot = GetLocalInt(oPC, ALC_LVAR_TARGET);
    DeleteLocalInt(oPC, ALC_LVAR_TARGET);

    object oItem = GetTargetingModeSelectedObject();
    if(!GetIsObjectValid(oItem) || GetItemPossessor(oItem) != oPC
       || GetStringLeft(GetTag(oItem), GetStringLength(ALC_REAGENT_PREFIX)) != ALC_REAGENT_PREFIX
       || AlcReagentCode(GetTag(oItem)) == "")
    {
        SendMessageToPC(oPC, "To nie jest skladnik alchemiczny - kociol go nie przyjmie.");
        return;
    }

    string sUuid = GetObjectUUID(oItem);
    if(AlcSlotUses(oPC, sUuid) >= GetItemStackSize(oItem))
    {
        SendMessageToPC(oPC, "Nie masz juz wiecej tego skladnika.");
        return;
    }

    json jSlots = AlcGetSlots(oPC);
    jSlots = JsonArraySet(jSlots, nSlot, JsonString(sUuid));
    SetLocalJson(oPC, ALC_LVAR_SLOTS, jSlots);
    FeedAlcWindow(oPC, nToken);
}

// ----------------------------------------------------------------
// UI
// ----------------------------------------------------------------

json BuildAlcLeft(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, 32.0);

    json jState = NuiLabel(NuiBind(ALC_BIND_STATE_LBL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jState = NuiHeight(jState, GetNuiScaleDimension(oPC, 36.0));

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jState);

    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        json jSlot = NuiButton(NuiBind(ALC_BIND_SLOT_LBL + IntToString(i)));
        jSlot = NuiId(jSlot, ALC_BTN_SLOT + IntToString(i));
        jSlot = NuiHeight(jSlot, fBtnH);
        jCol = JsonArrayInsert(jCol, jSlot);
    }

    json jEss = NuiLabel(NuiBind(ALC_BIND_ESS_LBL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jEss = NuiHeight(jEss, GetNuiScaleDimension(oPC, 26.0));
    jCol = JsonArrayInsert(jCol, jEss);

    json jTempLbl = NuiLabel(NuiBind(ALC_BIND_TEMP_LBL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jTempLbl = NuiHeight(jTempLbl, GetNuiScaleDimension(oPC, 22.0));
    jCol = JsonArrayInsert(jCol, jTempLbl);

    json jBar = NuiProgress(NuiBind(ALC_BIND_TEMP));
    jBar = NuiHeight(jBar, GetNuiScaleDimension(oPC, 20.0));
    jCol = JsonArrayInsert(jCol, jBar);

    json jDamp = NuiId(NuiButton(JsonString("Przygas ogien")), ALC_BTN_DAMP);
    jDamp = NuiHeight(jDamp, fBtnH);
    json jFeed = NuiId(NuiButton(JsonString("Dorzuc drew")), ALC_BTN_FEED);
    jFeed = NuiHeight(jFeed, fBtnH);
    json jFireRow = JsonArray();
    jFireRow = JsonArrayInsert(jFireRow, jDamp);
    jFireRow = JsonArrayInsert(jFireRow, jFeed);
    jCol = JsonArrayInsert(jCol, NuiRow(jFireRow));

    json jBrew = NuiId(NuiButton(JsonString("Warz")), ALC_BTN_BREW);
    jBrew = NuiEnabled(jBrew, NuiBind(ALC_BIND_BREW_ENA));
    jBrew = NuiHeight(jBrew, GetNuiScaleDimension(oPC, 40.0));
    json jEmpty = NuiId(NuiButton(JsonString("Oproznij kociol")), ALC_BTN_EMPTY);
    jEmpty = NuiHeight(jEmpty, fBtnH);
    jCol = JsonArrayInsert(jCol, jBrew);
    jCol = JsonArrayInsert(jCol, jEmpty);

    json jRank = NuiLabel(NuiBind(ALC_BIND_RANK_LBL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jCol = JsonArrayInsert(jCol, jRank);
    return NuiCol(jCol);
}

json BuildAlcRight(object oPC)
{
    json jTitle = NuiLabel(JsonString("Grimuar alchemika"), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiHeight(jTitle, GetNuiScaleDimension(oPC, 26.0));

    json jNameLbl = NuiLabel(NuiBind(ALC_BIND_ROW_NAME), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jNameLbl = NuiStyleForegroundColor(jNameLbl, NuiBind(ALC_BIND_ROW_COLOR));

    json jCell = NuiGroup(NuiRow(JsonArrayInsert(JsonArray(), jNameLbl)), TRUE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, ALC_BTN_ROW);
    jCell = NuiEncouraged(jCell, NuiBind(ALC_BIND_ROW_ENC));

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind(ALC_BIND_ROW_COUNT), GetNuiScaleDimension(oPC, 28.0));
    jList = NuiHeight(jList, GetNuiScaleDimension(oPC, 190.0));

    json jDetail = NuiGroup(NuiText(NuiBind(ALC_BIND_DETAIL), FALSE), TRUE, NUI_SCROLLBARS_NONE);
    jDetail = NuiHeight(jDetail, GetNuiScaleDimension(oPC, 220.0));

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jTitle);
    jCol = JsonArrayInsert(jCol, jList);
    jCol = JsonArrayInsert(jCol, jDetail);
    return NuiCol(jCol);
}

void FeedAlcGrimoire(object oPC, int nToken)
{
    int nSel = GetLocalInt(oPC, ALC_LVAR_SEL);
    json jNames = JsonArray();
    json jColors = JsonArray();
    json jEncs = JsonArray();
    int nRecipe;
    for(nRecipe = 1; nRecipe <= ALC_RECIPE_COUNT; nRecipe++)
    {
        int bKnown = AlcIsKnown(oPC, nRecipe);
        jNames = JsonArrayInsert(jNames, JsonString(bKnown ? AlcRecipeName(nRecipe) : "??? (nieodkryta)"));
        jColors = JsonArrayInsert(jColors, bKnown ? GetNuiColorNwnGold() : NuiColor(120, 120, 120));
        jEncs = JsonArrayInsert(jEncs, JsonBool(nRecipe == nSel));
    }
    NuiSetBind(oPC, nToken, ALC_BIND_ROW_NAME, jNames);
    NuiSetBind(oPC, nToken, ALC_BIND_ROW_COLOR, jColors);
    NuiSetBind(oPC, nToken, ALC_BIND_ROW_ENC, jEncs);
    NuiSetBind(oPC, nToken, ALC_BIND_ROW_COUNT, JsonInt(ALC_RECIPE_COUNT));
}

void FeedAlcDetail(object oPC, int nToken, int nRecipe)
{
    string sText;
    if(nRecipe < 1 || nRecipe > ALC_RECIPE_COUNT)
        sText = "Wybierz wpis, by przeczytac notatki poprzednich alchemikow.";
    else if(!AlcIsKnown(oPC, nRecipe))
        sText = AlcRecipeHint(nRecipe);
    else
        sText = AlcRecipeName(nRecipe) + "\n\nEsencje: " + AlcRecipeNeedText(nRecipe)
              + "\nOgien: " + IntToString(AlcRecipeTempLo(nRecipe)) + " - " + IntToString(AlcRecipeTempHi(nRecipe))
              + "\n\nUwarzono: " + IntToString(AlcGetBrewed(oPC, nRecipe)) + " razy"
              + "\nNajlepsza jakosc: " + IntToString(AlcGetBestQuality(oPC, nRecipe)) + "/100";
    NuiSetBind(oPC, nToken, ALC_BIND_DETAIL, JsonString(sText));
}

void FeedAlcWindow(object oPC, int nToken)
{
    json jSlots = AlcGetSlots(oPC);
    int i;
    for(i = 0; i < ALC_SLOT_COUNT; i++)
    {
        object oItem = GetObjectByUUID(JsonGetString(JsonArrayGet(jSlots, i)));
        string sLbl = "[ pusty - kliknij, by wybrac skladnik ]";
        if(GetIsObjectValid(oItem) && GetItemPossessor(oItem) == oPC)
            sLbl = GetName(oItem) + "  (kliknij, by wyjac)";
        NuiSetBind(oPC, nToken, ALC_BIND_SLOT_LBL + IntToString(i), JsonString(sLbl));
    }

    int nTemp = GetLocalInt(oPC, ALC_LVAR_TEMP);
    int nRank = AlcRank(oPC);
    string sEss = "Esencje: nieznane (od rangi Czeladnika)";
    if(nRank >= 2)
        sEss = "V:" + IntToString(AlcProfile(oPC, ALC_ESS_VITAE)) + "  M:" + IntToString(AlcProfile(oPC, ALC_ESS_MORTIS))
             + "  I:" + IntToString(AlcProfile(oPC, ALC_ESS_IGNIS)) + "  U:" + IntToString(AlcProfile(oPC, ALC_ESS_UMBRA));

    NuiSetBind(oPC, nToken, ALC_BIND_ESS_LBL, JsonString(sEss));
    NuiSetBind(oPC, nToken, ALC_BIND_TEMP, JsonFloat(IntToFloat(nTemp) / IntToFloat(ALC_TEMP_MAX)));
    NuiSetBind(oPC, nToken, ALC_BIND_TEMP_LBL, JsonString("Ogien: " + IntToString(nTemp) + "%"));
    NuiSetBind(oPC, nToken, ALC_BIND_STATE_LBL, JsonString(AlcTempState(nTemp)));
    NuiSetBind(oPC, nToken, ALC_BIND_BREW_ENA, JsonBool(AlcLoadedCount(oPC) >= 2));
    NuiSetBind(oPC, nToken, ALC_BIND_RANK_LBL, JsonString("Ranga: " + AlcRankName(nRank)
        + "  (uwarzone: " + IntToString(AlcGetMeta(oPC, "brews")) + ")"));
    FeedAlcGrimoire(oPC, nToken);
}

void CreateAlcWindow(object oPC, object oCauldron)
{
    AlcCreateTables(oPC);
    if(NuiFindWindow(oPC, ALC_WINDOW) != 0) return;

    SetLocalObject(oPC, ALC_LVAR_CAULDRON, oCauldron);
    SetLocalInt(oPC, ALC_LVAR_TEMP, ALC_TEMP_START);
    SetLocalInt(oPC, ALC_LVAR_SEL, 0);
    DeleteLocalJson(oPC, ALC_LVAR_SLOTS);

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH)) - GetNuiScaleDimension(oPC, ALC_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - GetNuiScaleDimension(oPC, ALC_H)) / 2.0;
    json jGeom = NuiRect(fCX, fCY, GetNuiScaleDimension(oPC, ALC_W), GetNuiScaleDimension(oPC, ALC_H));

    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, BuildAlcLeft(oPC));
    jRow = JsonArrayInsert(jRow, BuildAlcRight(oPC));

    json jWin = NuiWindow(NuiRow(jRow),
        JsonString("Kociol alchemika"),
        NuiBind(ALC_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE),
        JsonBool(TRUE));

    int nToken = NuiCreate(oPC, jWin, ALC_WINDOW, ALC_EV_SCRIPT);
    NuiSetBind(oPC, nToken, ALC_WIN_GEOM, jGeom);
    FeedAlcWindow(oPC, nToken);
    FeedAlcDetail(oPC, nToken, 0);
}

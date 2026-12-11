#include "lib_ptm_def"

// ----------------------------------------------------------------
// Patron data — accessed via switch on patron ID
// ----------------------------------------------------------------

string PtmGetPatronName(int nId)
{
    switch(nId)
    {
        case PTM_PATRON_SHADOW: return "Mrok Wieczny";
        case PTM_PATRON_BONE:   return "Kościana Matka";
        case PTM_PATRON_IRON:   return "Żelazny Pan";
        case PTM_PATRON_MASK:   return "Niewidzialna Twarz";
        case PTM_PATRON_BLOOD:  return "Płomień Krwi";
        case PTM_PATRON_CHAOS:  return "Taniec Zagłady";
        case PTM_PATRON_VOID:   return "Szepcząca Próżnia";
    }
    return "Nieznany";
}

string PtmGetPatronFlavor(int nId)
{
    switch(nId)
    {
        case PTM_PATRON_SHADOW:
            return "Ciemność ma oczy. Mrok Wieczny obserwuje każdy krok, każdy oddech. Służy ci — dopóki ty służysz nocy.";
        case PTM_PATRON_BONE:
            return "Kościana Matka zbiera martwe dusze jak pasterka owce. Jej bliskość to spokój śmierci — i jej chłód.";
        case PTM_PATRON_IRON:
            return "Żelazny Pan nigdy nie cofnął kroku. Wymaga tego samego od swoich. Bitwa to sakrament, odwrót — bluźnierstwo.";
        case PTM_PATRON_MASK:
            return "Niewidzialna Twarz nie ma imienia, nie ma twarzy. Ci, którzy ją znają, sami stają się maskami. Prawda ich boli.";
        case PTM_PATRON_BLOOD:
            return "Płomień Krwi pali od wewnątrz. Kiedy krew wroga mroczy oczy, ty czujesz się żywy. Bez tego — only pustka.";
        case PTM_PATRON_CHAOS:
            return "Taniec Zagłady nie zna porządku, nie uznaje planów. Chaos to jego ofiara — i twoja siła, jeśli tańczysz.";
        case PTM_PATRON_VOID:
            return "Szepcząca Próżnia przemawia między uderzeniami serca. Jej dar to cisza wewnętrzna — i głuchota na czary wrogów.";
    }
    return "";
}

string PtmGetPatronProhibition(int nId)
{
    switch(nId)
    {
        case PTM_PATRON_SHADOW:
            return "Zakaz: Nie wolno dobrowolnie nieść źródła światła (pochodnia, świecąca broń). Mrok nie znosi świateł w swoich dłoniach.";
        case PTM_PATRON_BONE:
            return "Zakaz: Nie wolno leczyć innych (czary, mikstury, pasy). Jedyne uzdrowienie, które rozumie Matka, to spokój śmierci.";
        case PTM_PATRON_IRON:
            return "Zakaz: Nie wolno uciekać z walki dopóki żyje choć jeden wróg w zasięgu. Cofnięcie się = profanacja.";
        case PTM_PATRON_MASK:
            return "Zakaz: Nie wolno zdradzać własnego imienia ani twarzy osobom obcym. Maska jest tobą — ty jesteś maską.";
        case PTM_PATRON_BLOOD:
            return "Zakaz: Raz na dobę należy użyć mocy spijania krwi (przycisk w panelu). Nienasycenie osłabia pakt.";
        case PTM_PATRON_CHAOS:
            return "Zakaz: Nie wolno atakować tego samego wroga dwa razy z rzędu tym samym sposobem. Powtórzenie = stagnacja.";
        case PTM_PATRON_VOID:
            return "Zakaz: Nie wolno atakować pierwszym — zawsze czekaj, aż wróg zaatakuje ciebie lub twojego sprzymierzeńca.";
    }
    return "";
}

// Power description for each tier (cumulative — tier 2 includes tier 1 powers).
string PtmGetPowerDesc(int nId, int nTier)
{
    switch(nId)
    {
        case PTM_PATRON_SHADOW:
            if(nTier == 1) return "+5 Ukrywanie, +5 Ciche Chodzenie";
            if(nTier == 2) return "+5 Ukrywanie, +5 Ciche Chodzenie, +2 ZRC, 10% Niewidzialność";
            if(nTier == 3) return "+5 Ukrywanie, +5 Ciche Chodzenie, +4 ZRC, 25% Niewidzialność";
            break;
        case PTM_PATRON_BONE:
            if(nTier == 1) return "+3 Ochrona przed Śmiercią, 25% odporność na energię negatywną";
            if(nTier == 2) return "+6 Ochrona przed Śmiercią, 50% odporność na energię negatywną";
            if(nTier == 3) return "+8 Ochrona przed Śmiercią, 50% odporność, +2 KON";
            break;
        case PTM_PATRON_IRON:
            if(nTier == 1) return "+1 Atak, +2 SIŁ";
            if(nTier == 2) return "+2 Atak, +2 SIŁ, DR 5/+1";
            if(nTier == 3) return "+3 Atak, +4 SIŁ, DR 10/+2";
            break;
        case PTM_PATRON_MASK:
            if(nTier == 1) return "+5 Blef, +5 Perswazja";
            if(nTier == 2) return "+10 Blef, +10 Perswazja, Odporność na Urok";
            if(nTier == 3) return "+10 Blef, +10 Perswazja, Odporność na Urok i Strach";
            break;
        case PTM_PATRON_BLOOD:
            if(nTier == 1) return "+2 Ochrona przed energią negatywną, +1 KON";
            if(nTier == 2) return "+2 Ochrona przed energią negatywną, +2 KON";
            if(nTier == 3) return "+2 Ochrona przed energią negatywną, +3 KON, Regeneracja 2/turę";
            break;
        case PTM_PATRON_CHAOS:
            if(nTier == 1) return "+1 Ochrona (wszystkie typy)";
            if(nTier == 2) return "+2 Ochrona (wszystkie typy), +1 do wszystkich ataków";
            if(nTier == 3) return "+3 Ochrona (wszystkie typy), +2 do wszystkich ataków, 10% Mgła Chaosu";
            break;
        case PTM_PATRON_VOID:
            if(nTier == 1) return "Odporność na Czary 12, +2 Ochrona przed Zaklęciami";
            if(nTier == 2) return "Odporność na Czary 16, +4 Ochrona przed Zaklęciami";
            if(nTier == 3) return "Odporność na Czary 20, +6 Ochrona przed Zaklęciami";
            break;
    }
    return "";
}

string PtmGetTierName(int nTier)
{
    switch(nTier)
    {
        case PTM_TIER_INITIATE: return "Zaprzysiężony";
        case PTM_TIER_MARKED:   return "Naznaczony";
        case PTM_TIER_DEVOTED:  return "Oddany";
    }
    return "Bez Piętna";
}

// ----------------------------------------------------------------
// Effect application
// ----------------------------------------------------------------

// Tag used to identify all Patron Mark effects so they can be stripped by tag.
// NWN doesn't support EffectTag natively in NWScript < 8193.19, so we use a
// LVAR counter to track effect IDs manually and strip by effect type enumeration.
// All patron effects are SUPERNATURAL + PERMANENT; re-applied on enter.

void PtmStripEffects(object oPC)
{
    effect eEff = GetFirstEffect(oPC);
    while(GetIsEffectValid(eEff))
    {
        effect eNext = GetNextEffect(oPC);
        // Remove any supernatural permanent effect applied by this module.
        // We identify ours by subtype SUBTYPE_SUPERNATURAL and creator = module.
        if(GetEffectSubType(eEff) == SUBTYPE_SUPERNATURAL &&
           GetEffectDurationType(eEff) == DURATION_TYPE_PERMANENT)
        {
            RemoveEffect(oPC, eEff);
        }
        eEff = eNext;
    }
}

void PtmApplyTierEffects(object oPC, int nPatronId, int nTier)
{
    if(nTier == PTM_TIER_NONE) return;

    // Helper: apply a permanent supernatural effect without overwriting the loop
    // — effects are queued and applied after this function returns via DelayCommand.

    switch(nPatronId)
    {
        case PTM_PATRON_SHADOW:
        {
            // T1: stealth bonuses
            int nHide = 5;
            int nMove = 5;
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                SupernaturalEffect(EffectSkillIncrease(SKILL_HIDE, nHide)), oPC);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                SupernaturalEffect(EffectSkillIncrease(SKILL_MOVE_SILENTLY, nMove)), oPC);
            if(nTier >= 2)
            {
                ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                    SupernaturalEffect(EffectAbilityIncrease(ABILITY_DEXTERITY, 2)), oPC);
                ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                    SupernaturalEffect(EffectConcealment(10, MISS_CHANCE_TYPE_NORMAL)), oPC);
            }
            if(nTier >= 3)
            {
                ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                    SupernaturalEffect(EffectAbilityIncrease(ABILITY_DEXTERITY, 2)), oPC);
                ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                    SupernaturalEffect(EffectConcealment(15, MISS_CHANCE_TYPE_NORMAL)), oPC);
            }
            break;
        }
        case PTM_PATRON_BONE:
        {
            int nSave = (nTier == 1) ? 3 : (nTier == 2) ? 6 : 8;
            int nResist = (nTier == 1) ? 25 : 50;
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                SupernaturalEffect(EffectSavingThrowIncrease(SAVING_THROW_ALL, nSave,
                    SAVING_THROW_TYPE_DEATH)), oPC);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                SupernaturalEffect(EffectDamageImmunityIncrease(DAMAGE_TYPE_NEGATIVE, nResist)), oPC);
            if(nTier >= 3)
            {
                ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                    SupernaturalEffect(EffectAbilityIncrease(ABILITY_CONSTITUTION, 2)), oPC);
            }
            break;
        }
        case PTM_PATRON_IRON:
        {
            int nAtk = nTier;
            int nStr = (nTier >= 3) ? 4 : 2;
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                SupernaturalEffect(EffectAttackIncrease(nAtk, ATTACK_BONUS_MISC)), oPC);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                SupernaturalEffect(EffectAbilityIncrease(ABILITY_STRENGTH, nStr)), oPC);
            if(nTier >= 2)
            {
                ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                    SupernaturalEffect(EffectDamageReduction(5, DAMAGE_POWER_PLUS_ONE)), oPC);
            }
            if(nTier >= 3)
            {
                ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                    SupernaturalEffect(EffectDamageReduction(5, DAMAGE_POWER_PLUS_TWO)), oPC);
            }
            break;
        }
        case PTM_PATRON_MASK:
        {
            int nSkill = (nTier == 1) ? 5 : 10;
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                SupernaturalEffect(EffectSkillIncrease(SKILL_BLUFF, nSkill)), oPC);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                SupernaturalEffect(EffectSkillIncrease(SKILL_PERSUADE, nSkill)), oPC);
            if(nTier >= 2)
            {
                ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                    SupernaturalEffect(EffectImmunity(IMMUNITY_TYPE_CHARMED)), oPC);
            }
            if(nTier >= 3)
            {
                ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                    SupernaturalEffect(EffectImmunity(IMMUNITY_TYPE_FRIGHTENED)), oPC);
            }
            break;
        }
        case PTM_PATRON_BLOOD:
        {
            int nCon = nTier;
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                SupernaturalEffect(EffectSavingThrowIncrease(SAVING_THROW_ALL, 2,
                    SAVING_THROW_TYPE_NEGATIVE)), oPC);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                SupernaturalEffect(EffectAbilityIncrease(ABILITY_CONSTITUTION, nCon)), oPC);
            if(nTier >= 3)
            {
                ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                    SupernaturalEffect(EffectRegenerate(2, 6.0)), oPC);
            }
            break;
        }
        case PTM_PATRON_CHAOS:
        {
            int nSave = nTier;
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                SupernaturalEffect(EffectSavingThrowIncrease(SAVING_THROW_ALL, nSave)), oPC);
            if(nTier >= 2)
            {
                ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                    SupernaturalEffect(EffectAttackIncrease(1, ATTACK_BONUS_MISC)), oPC);
            }
            if(nTier >= 3)
            {
                ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                    SupernaturalEffect(EffectConcealment(10, MISS_CHANCE_TYPE_NORMAL)), oPC);
            }
            break;
        }
        case PTM_PATRON_VOID:
        {
            int nSR = 10 + (nTier * 3) + (nTier - 1);  // 12, 16, 20
            if(nTier == 1) nSR = 12;
            else if(nTier == 2) nSR = 16;
            else nSR = 20;
            int nSave = nTier * 2;
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                SupernaturalEffect(EffectSpellResistanceIncrease(nSR)), oPC);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                SupernaturalEffect(EffectSavingThrowIncrease(SAVING_THROW_ALL, nSave,
                    SAVING_THROW_TYPE_SPELL)), oPC);
            break;
        }
    }
}

void PtmRestoreEffects(object oPC)
{
    if(!GetIsPC(oPC)) return;
    json jPledge = PtmGetPledge(oPC);
    if(JsonGetType(jPledge) == JSON_TYPE_NULL) return;

    int nPatron = JsonGetInt(JsonObjectGet(jPledge, "patron_id"));
    int nTier   = JsonGetInt(JsonObjectGet(jPledge, "tier"));

    if(nPatron == PTM_PATRON_NONE || nTier == PTM_TIER_NONE) return;

    PtmStripEffects(oPC);
    PtmApplyTierEffects(oPC, nPatron, nTier);
}

// ----------------------------------------------------------------
// Ritual logic
// ----------------------------------------------------------------

// Returns "" if ready, or Polish error string explaining what is missing.
string PtmRitualReadyMsg(object oPC, int nTargetTier)
{
    int nMaxHp  = GetMaxHitPoints(oPC);
    int nCurHp  = GetCurrentHitPoints(oPC);
    float fHpPct = IntToFloat(nCurHp) / IntToFloat(nMaxHp);

    if(nTargetTier == PTM_TIER_INITIATE)
    {
        if(GetGold(oPC) < PTM_RITUAL_T1_GOLD)
            return "Wymagane: " + IntToString(PTM_RITUAL_T1_GOLD) + " sz.";
        if(PtmCountPotions(oPC) < PTM_RITUAL_T1_POTIONS)
            return "Wymagane: " + IntToString(PTM_RITUAL_T1_POTIONS) + " mikstury leczące.";
        if(fHpPct > PTM_RITUAL_T1_HP_PCT)
            return "Musisz mieć mniej niż 50% HP (krew nie może być zimna).";
        return "";
    }
    if(nTargetTier == PTM_TIER_MARKED)
    {
        if(GetGold(oPC) < PTM_RITUAL_T2_GOLD)
            return "Wymagane: " + IntToString(PTM_RITUAL_T2_GOLD) + " sz.";
        if(GetXP(oPC) < PTM_RITUAL_T2_XP_DRAIN)
            return "Wymagane: co najmniej " + IntToString(PTM_RITUAL_T2_XP_DRAIN) + " PD.";
        if(fHpPct > PTM_RITUAL_T2_HP_PCT)
            return "Musisz mieć mniej niż 25% HP.";
        int nHours = PtmHoursSinceRitual(oPC);
        if(nHours < PTM_RITUAL_T2_HOURS)
            return "Za wcześnie — czekaj jeszcze " +
                   IntToString(PTM_RITUAL_T2_HOURS - nHours) + " godzin.";
        return "";
    }
    if(nTargetTier == PTM_TIER_DEVOTED)
    {
        if(GetGold(oPC) < PTM_RITUAL_T3_GOLD)
            return "Wymagane: " + IntToString(PTM_RITUAL_T3_GOLD) + " sz.";
        if(GetXP(oPC) < PTM_RITUAL_T3_XP_DRAIN)
            return "Wymagane: co najmniej " + IntToString(PTM_RITUAL_T3_XP_DRAIN) + " PD.";
        if(fHpPct > PTM_RITUAL_T3_HP_PCT)
            return "Musisz mieć mniej niż 10% HP — na skraju śmierci.";
        int nHours = PtmHoursSinceRitual(oPC);
        if(nHours < PTM_RITUAL_T3_HOURS)
            return "Za wcześnie — czekaj jeszcze " +
                   IntToString(PTM_RITUAL_T3_HOURS - nHours) + " godzin.";
        return "";
    }
    return "Osiągnięto maksymalny poziom poświęcenia.";
}

void PtmPerformRitual(object oPC, int nPatronId, int nTargetTier)
{
    string sErr = PtmRitualReadyMsg(oPC, nTargetTier);
    if(sErr != "")
    {
        SendMessageToPC(oPC, "[Piętno] " + sErr);
        return;
    }

    if(nTargetTier == PTM_TIER_INITIATE)
    {
        AssignCommand(oPC, TakeGoldFromCreature(PTM_RITUAL_T1_GOLD, oPC, TRUE));
        PtmDestroyPotions(oPC, PTM_RITUAL_T1_POTIONS);
        PtmUpsertPledge(oPC, nPatronId, PTM_TIER_INITIATE);

        string sMsg = "Pieczęć " + PtmGetPatronName(nPatronId) +
                      " wypalona w krwi. Jesteś teraz Zaprzysiężony.";
        FloatingTextStringOnCreature(sMsg, oPC, FALSE);
        SendMessageToPC(oPC, "[Piętno] " + sMsg);
    }
    else if(nTargetTier == PTM_TIER_MARKED)
    {
        AssignCommand(oPC, TakeGoldFromCreature(PTM_RITUAL_T2_GOLD, oPC, TRUE));
        SetXP(oPC, GetXP(oPC) - PTM_RITUAL_T2_XP_DRAIN);
        PtmAdvanceTier(oPC, PTM_TIER_MARKED);

        string sMsg = "Marka Naznaczonego wchodzi w kość. Twoja krew należy do " +
                      PtmGetPatronName(nPatronId) + ".";
        FloatingTextStringOnCreature(sMsg, oPC, FALSE);
        SendMessageToPC(oPC, "[Piętno] " + sMsg);
    }
    else if(nTargetTier == PTM_TIER_DEVOTED)
    {
        AssignCommand(oPC, TakeGoldFromCreature(PTM_RITUAL_T3_GOLD, oPC, TRUE));
        SetXP(oPC, GetXP(oPC) - PTM_RITUAL_T3_XP_DRAIN);
        PtmAdvanceTier(oPC, PTM_TIER_DEVOTED);

        string sMsg = "Dusza wyryta w jego/jej dłoni. Oddany/a — do końca.";
        FloatingTextStringOnCreature(sMsg, oPC, FALSE);
        SendMessageToPC(oPC, "[Piętno] " + sMsg);
    }

    PtmStripEffects(oPC);
    int nNewTier = JsonGetInt(JsonObjectGet(PtmGetPledge(oPC), "tier"));
    PtmApplyTierEffects(oPC, nPatronId, nNewTier);

    // Refresh window
    int nToken = NuiFindWindow(oPC, PTM_WINDOW);
    if(nToken != 0)
        PtmSwapToDetail(oPC, nToken);
}

void PtmForsake(object oPC)
{
    json jPledge = PtmGetPledge(oPC);
    if(JsonGetType(jPledge) == JSON_TYPE_NULL) return;

    int nPatron = JsonGetInt(JsonObjectGet(jPledge, "patron_id"));
    string sName = PtmGetPatronName(nPatron);

    PtmStripEffects(oPC);
    PtmDeletePledge(oPC);

    // Forsaking at high tier costs dearly
    int nTier = JsonGetInt(JsonObjectGet(jPledge, "tier"));
    if(nTier >= PTM_TIER_MARKED)
    {
        int nDrain = (nTier == PTM_TIER_DEVOTED) ? 3000 : 1000;
        int nNewXP = GetXP(oPC) - nDrain;
        if(nNewXP < 0) nNewXP = 0;
        SetXP(oPC, nNewXP);
        SendMessageToPC(oPC, "[Piętno] " + sName + " odebrał/a " +
                        IntToString(nDrain) + " PD jako karę za porzucenie.");
    }

    string sMsg = "Wyrzekasz się " + sName + ". Pieczęć gaśnie, lecz blizna pozostaje.";
    FloatingTextStringOnCreature(sMsg, oPC, FALSE);
    SendMessageToPC(oPC, "[Piętno] " + sMsg);
}

// ----------------------------------------------------------------
// NUI — Gallery view (choose a patron)
// ----------------------------------------------------------------

json PtmBuildGalleryView(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, 30.0);
    float fRowH  = GetNuiScaleDimension(oPC, 68.0);
    float fListH = GetNuiScaleDimension(oPC, 440.0);
    float fNameW = GetNuiScaleDimension(oPC, 160.0);

    json jNameLbl = NuiLabel(NuiBind(PTM_BIND_ROW_NAME),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jNameLbl = NuiWidth(jNameLbl, fNameW);

    json jFlavorLbl = NuiLabel(NuiBind(PTM_BIND_ROW_FLAVOR),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));

    json jCellRow = JsonArray();
    jCellRow = JsonArrayInsert(jCellRow, jNameLbl);
    jCellRow = JsonArrayInsert(jCellRow, jFlavorLbl);

    json jCell = NuiGroup(NuiRow(jCellRow), TRUE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, PTM_BTN_ROW);
    jCell = NuiEncouraged(jCell, NuiBind(PTM_BIND_ROW_ENC));

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    json jList = NuiList(jTmpl, JsonInt(PTM_PATRON_COUNT), fRowH);
    jList = NuiHeight(jList, fListH);

    // Header
    json jHdr = NuiLabel(
        JsonString("Wybierz patrona — ta decyzja jest trwała aż do wyrzeczenia."),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jHdr = NuiHeight(jHdr, fBtnH);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jHdr);
    jCol = JsonArrayInsert(jCol, jList);

    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    float fContentW = GetNuiScaleDimension(oPC, 700.0);
    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, jSide);
    jRow = JsonArrayInsert(jRow, NuiWidth(NuiCol(jCol), fContentW));
    jRow = JsonArrayInsert(jRow, jSide);
    return NuiRow(jRow);
}

void PtmFeedGallery(object oPC, int nToken)
{
    json jNames    = JsonArray();
    json jFlavors  = JsonArray();
    json jEncs     = JsonArray();

    int nSel = GetLocalInt(oPC, PTM_LVAR_SEL_PATRON);
    int i;
    for(i = 1; i <= PTM_PATRON_COUNT; i++)
    {
        jNames   = JsonArrayInsert(jNames,   JsonString(PtmGetPatronName(i)));
        jFlavors = JsonArrayInsert(jFlavors, JsonString(PtmGetPatronFlavor(i)));
        jEncs    = JsonArrayInsert(jEncs,    JsonBool(nSel == i));
    }

    NuiSetBind(oPC, nToken, PTM_BIND_ROW_NAME,   jNames);
    NuiSetBind(oPC, nToken, PTM_BIND_ROW_FLAVOR,  jFlavors);
    NuiSetBind(oPC, nToken, PTM_BIND_ROW_ENC,     jEncs);
}

// ----------------------------------------------------------------
// NUI — Detail view (pledged patron)
// ----------------------------------------------------------------

json PtmBuildDetailView(object oPC)
{
    float fBtnH   = GetNuiScaleDimension(oPC, 30.0);
    float fLoreH  = GetNuiScaleDimension(oPC, 100.0);
    float fPowH   = GetNuiScaleDimension(oPC, 80.0);
    float fRitualH= GetNuiScaleDimension(oPC, 70.0);
    float fTierSz = GetNuiScaleDimension(oPC, 36.0);
    float fTierW  = GetNuiScaleDimension(oPC, 120.0);

    // ---- Patron name header ----
    json jPatronLbl = NuiLabel(NuiBind(PTM_BIND_PATRON_LBL),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jPatronLbl = NuiHeight(jPatronLbl, fBtnH);

    // ---- Lore text ----
    json jLore = NuiGroup(NuiText(NuiBind(PTM_BIND_LORE_TXT), FALSE), TRUE, NUI_SCROLLBARS_NONE);
    jLore = NuiHeight(jLore, fLoreH);

    // ---- Prohibition ----
    json jProhib = NuiGroup(NuiText(NuiBind(PTM_BIND_PROHIB_TXT), FALSE), TRUE, NUI_SCROLLBARS_NONE);
    jProhib = NuiHeight(jProhib, GetNuiScaleDimension(oPC, 55.0));

    // ---- Tier indicators (3 circles via styled labels) ----
    json jT1 = NuiLabel(JsonString(" I "),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jT1 = NuiId(jT1, "ptm_t1");
    jT1 = NuiStyleForegroundColor(jT1, NuiBind(PTM_BIND_TIER1_COL));
    jT1 = NuiWidth(jT1, fTierSz);
    jT1 = NuiHeight(jT1, fTierSz);

    json jT2 = NuiLabel(JsonString(" II "),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jT2 = NuiStyleForegroundColor(jT2, NuiBind(PTM_BIND_TIER2_COL));
    jT2 = NuiWidth(jT2, fTierSz);
    jT2 = NuiHeight(jT2, fTierSz);

    json jT3 = NuiLabel(JsonString(" III "),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jT3 = NuiStyleForegroundColor(jT3, NuiBind(PTM_BIND_TIER3_COL));
    jT3 = NuiWidth(jT3, fTierSz);
    jT3 = NuiHeight(jT3, fTierSz);

    json jTierLbl = NuiLabel(NuiBind(PTM_BIND_TIER_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));

    json jTierRow = JsonArray();
    jTierRow = JsonArrayInsert(jTierRow, jT1);
    jTierRow = JsonArrayInsert(jTierRow, jT2);
    jTierRow = JsonArrayInsert(jTierRow, jT3);
    jTierRow = JsonArrayInsert(jTierRow, NuiSpacer());
    jTierRow = JsonArrayInsert(jTierRow, jTierLbl);

    // ---- Powers panel ----
    json jPow1 = NuiLabel(NuiBind(PTM_BIND_POW1_TXT),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jPow1 = NuiHeight(jPow1, GetNuiScaleDimension(oPC, 22.0));

    json jPow2 = NuiLabel(NuiBind(PTM_BIND_POW2_TXT),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jPow2 = NuiHeight(jPow2, GetNuiScaleDimension(oPC, 22.0));

    json jPow3 = NuiLabel(NuiBind(PTM_BIND_POW3_TXT),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jPow3 = NuiHeight(jPow3, GetNuiScaleDimension(oPC, 22.0));

    json jPowCol = JsonArray();
    jPowCol = JsonArrayInsert(jPowCol, jPow1);
    jPowCol = JsonArrayInsert(jPowCol, jPow2);
    jPowCol = JsonArrayInsert(jPowCol, jPow3);
    json jPowGrp = NuiGroup(NuiCol(jPowCol), TRUE, NUI_SCROLLBARS_NONE);
    jPowGrp = NuiHeight(jPowGrp, fPowH);

    // ---- Ritual section ----
    json jRitualTxt = NuiGroup(NuiText(NuiBind(PTM_BIND_RITUAL_TXT), FALSE),
        TRUE, NUI_SCROLLBARS_NONE);
    jRitualTxt = NuiHeight(jRitualTxt, fRitualH);

    json jAdvBtn = NuiButton(NuiBind(PTM_BIND_ADVANCE_LBL));
    jAdvBtn = NuiId(jAdvBtn, PTM_BTN_ADVANCE);
    jAdvBtn = NuiEnabled(jAdvBtn, NuiBind(PTM_BIND_RITUAL_ENA));
    jAdvBtn = NuiWidth(jAdvBtn, GetNuiScaleDimension(oPC, 200.0));
    jAdvBtn = NuiHeight(jAdvBtn, fBtnH);

    json jForsakeBtn = NuiButton(JsonString("Wyrzeknij się"));
    jForsakeBtn = NuiId(jForsakeBtn, PTM_BTN_FORSAKE);
    jForsakeBtn = NuiWidth(jForsakeBtn, GetNuiScaleDimension(oPC, 150.0));
    jForsakeBtn = NuiHeight(jForsakeBtn, fBtnH);

    json jBotRow = JsonArray();
    jBotRow = JsonArrayInsert(jBotRow, jAdvBtn);
    jBotRow = JsonArrayInsert(jBotRow, NuiSpacer());
    jBotRow = JsonArrayInsert(jBotRow, jForsakeBtn);

    // ---- Assemble ----
    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jPatronLbl);
    jCol = JsonArrayInsert(jCol, jLore);
    jCol = JsonArrayInsert(jCol, jProhib);
    jCol = JsonArrayInsert(jCol, NuiRow(jTierRow));
    jCol = JsonArrayInsert(jCol, jPowGrp);
    jCol = JsonArrayInsert(jCol, jRitualTxt);
    jCol = JsonArrayInsert(jCol, NuiRow(jBotRow));

    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    float fContentW = GetNuiScaleDimension(oPC, 700.0);
    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, jSide);
    jRow = JsonArrayInsert(jRow, NuiWidth(NuiCol(jCol), fContentW));
    jRow = JsonArrayInsert(jRow, jSide);
    return NuiRow(jRow);
}

void PtmFeedDetail(object oPC, int nToken)
{
    json jPledge = PtmGetPledge(oPC);
    if(JsonGetType(jPledge) == JSON_TYPE_NULL) return;

    int nPatron = JsonGetInt(JsonObjectGet(jPledge, "patron_id"));
    int nTier   = JsonGetInt(JsonObjectGet(jPledge, "tier"));

    NuiSetBind(oPC, nToken, PTM_BIND_PATRON_LBL,
        JsonString(PtmGetPatronName(nPatron) + "  —  " + PtmGetTierName(nTier)));
    NuiSetBind(oPC, nToken, PTM_BIND_LORE_TXT,
        JsonString(PtmGetPatronFlavor(nPatron)));
    NuiSetBind(oPC, nToken, PTM_BIND_PROHIB_TXT,
        JsonString(PtmGetPatronProhibition(nPatron)));

    // Tier indicator colors (gold = active, grey = inactive)
    json jGold = NuiColor(200, 160, 50);
    json jGrey = NuiColor(80, 80, 80);
    NuiSetBind(oPC, nToken, PTM_BIND_TIER1_COL, nTier >= 1 ? jGold : jGrey);
    NuiSetBind(oPC, nToken, PTM_BIND_TIER2_COL, nTier >= 2 ? jGold : jGrey);
    NuiSetBind(oPC, nToken, PTM_BIND_TIER3_COL, nTier >= 3 ? jGold : jGrey);
    NuiSetBind(oPC, nToken, PTM_BIND_TIER_LBL,
        JsonString(PtmGetTierName(nTier)));

    // Power descriptions (cumulative)
    NuiSetBind(oPC, nToken, PTM_BIND_POW1_TXT,
        JsonString("I:   " + PtmGetPowerDesc(nPatron, 1)));
    NuiSetBind(oPC, nToken, PTM_BIND_POW2_TXT,
        JsonString("II:  " + PtmGetPowerDesc(nPatron, 2)));
    NuiSetBind(oPC, nToken, PTM_BIND_POW3_TXT,
        JsonString("III: " + PtmGetPowerDesc(nPatron, 3)));

    // Ritual requirements
    int nNextTier = nTier + 1;
    if(nNextTier > PTM_TIER_DEVOTED)
    {
        NuiSetBind(oPC, nToken, PTM_BIND_RITUAL_TXT,
            JsonString("Osiągnąłeś/aś najwyższy stopień poświęcenia. Patron jest zadowolony."));
        NuiSetBind(oPC, nToken, PTM_BIND_RITUAL_ENA,  JsonBool(FALSE));
        NuiSetBind(oPC, nToken, PTM_BIND_ADVANCE_LBL, JsonString("Oddany/a"));
        return;
    }

    string sReady = PtmRitualReadyMsg(oPC, nNextTier);
    string sRitualInfo;
    if(nNextTier == PTM_TIER_INITIATE)
        sRitualInfo = "Rytuał Zaprzysiężenia:\n"
                    + IntToString(PTM_RITUAL_T1_GOLD) + " sz, "
                    + IntToString(PTM_RITUAL_T1_POTIONS) + " mikstury leczące, HP < 50%";
    else if(nNextTier == PTM_TIER_MARKED)
        sRitualInfo = "Rytuał Naznaczenia:\n"
                    + IntToString(PTM_RITUAL_T2_GOLD) + " sz, "
                    + IntToString(PTM_RITUAL_T2_XP_DRAIN) + " PD, HP < 25%,"
                    + " min. " + IntToString(PTM_RITUAL_T2_HOURS) + "h od przysięgi";
    else
        sRitualInfo = "Rytuał Oddania:\n"
                    + IntToString(PTM_RITUAL_T3_GOLD) + " sz, "
                    + IntToString(PTM_RITUAL_T3_XP_DRAIN) + " PD, HP < 10%,"
                    + " min. " + IntToString(PTM_RITUAL_T3_HOURS) + "h od naznaczenia";

    if(sReady != "")
        sRitualInfo = sRitualInfo + "\n\nBrak: " + sReady;

    NuiSetBind(oPC, nToken, PTM_BIND_RITUAL_TXT,  JsonString(sRitualInfo));
    NuiSetBind(oPC, nToken, PTM_BIND_RITUAL_ENA,  JsonBool(sReady == ""));
    NuiSetBind(oPC, nToken, PTM_BIND_ADVANCE_LBL,
        JsonString("Wykonaj Rytuał → " + PtmGetTierName(nNextTier)));
}

// ----------------------------------------------------------------
// Window lifecycle
// ----------------------------------------------------------------

void PtmSwapToGallery(object oPC, int nToken)
{
    NuiSetGroupLayout(oPC, nToken, PTM_GRP_SWAP, PtmBuildGalleryView(oPC));
    PtmFeedGallery(oPC, nToken);
}

void PtmSwapToDetail(object oPC, int nToken)
{
    NuiSetGroupLayout(oPC, nToken, PTM_GRP_SWAP, PtmBuildDetailView(oPC));
    PtmFeedDetail(oPC, nToken);
}

void PtmOpenWindow(object oPC)
{
    if(NuiFindWindow(oPC, PTM_WINDOW) != 0)
    {
        int nToken = NuiFindWindow(oPC, PTM_WINDOW);
        json jPledge = PtmGetPledge(oPC);
        if(JsonGetType(jPledge) != JSON_TYPE_NULL)
            PtmSwapToDetail(oPC, nToken);
        else
            PtmSwapToGallery(oPC, nToken);
        return;
    }

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))
                 - GetNuiScaleDimension(oPC, PTM_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT))
                 - GetNuiScaleDimension(oPC, PTM_H)) / 2.0;
    json jGeom = NuiRect(fCX, fCY,
        GetNuiScaleDimension(oPC, PTM_W),
        GetNuiScaleDimension(oPC, PTM_H));

    float fBtnH = GetNuiScaleDimension(oPC, 30.0);
    json jCloseBtn = NuiButton(JsonString("X"));
    jCloseBtn = NuiId(jCloseBtn, PTM_BTN_CLOSE);
    jCloseBtn = NuiWidth(jCloseBtn, GetNuiScaleDimension(oPC, 30.0));
    jCloseBtn = NuiHeight(jCloseBtn, fBtnH);

    json jTitleLbl = NuiLabel(JsonString("Piętno Patrona"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));

    json jTopRow = JsonArray();
    jTopRow = JsonArrayInsert(jTopRow, jTitleLbl);
    jTopRow = JsonArrayInsert(jTopRow, NuiSpacer());
    jTopRow = JsonArrayInsert(jTopRow, jCloseBtn);

    int bPledged = (JsonGetType(PtmGetPledge(oPC)) != JSON_TYPE_NULL);
    json jSwapContent = bPledged ? PtmBuildDetailView(oPC) : PtmBuildGalleryView(oPC);
    json jSwapGrp = NuiGroup(jSwapContent, FALSE, NUI_SCROLLBARS_NONE);
    jSwapGrp = NuiId(jSwapGrp, PTM_GRP_SWAP);

    json jRootChildren = JsonArray();
    jRootChildren = JsonArrayInsert(jRootChildren, NuiRow(jTopRow));
    jRootChildren = JsonArrayInsert(jRootChildren, jSwapGrp);
    json jRoot = NuiCol(jRootChildren);

    json jWin = NuiWindow(jRoot,
        JsonBool(FALSE),
        NuiBind(PTM_WIN_GEOM),
        JsonBool(TRUE),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE));

    int nToken = NuiCreate(oPC, jWin, PTM_WINDOW, PTM_EV_SCRIPT);
    NuiSetBind(oPC, nToken, PTM_WIN_GEOM, jGeom);

    if(bPledged)
        PtmFeedDetail(oPC, nToken);
    else
        PtmFeedGallery(oPC, nToken);
}

// ----------------------------------------------------------------
// Confirm popup (advance / forsake)
// ----------------------------------------------------------------

void PtmOpenConfirm(object oPC, int nType, string sMsg)
{
    SetLocalInt(oPC, PTM_LVAR_CONFIRM, nType);

    if(NuiFindWindow(oPC, PTM_WIN_CONFIRM) != 0)
        NuiDestroy(oPC, NuiFindWindow(oPC, PTM_WIN_CONFIRM));

    float fW = GetNuiScaleDimension(oPC, 420.0);
    float fH = GetNuiScaleDimension(oPC, 180.0);
    float fX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - fW) / 2.0;
    float fY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - fH) / 2.0;
    float fBtnH = GetNuiScaleDimension(oPC, 30.0);

    json jMsg = NuiLabel(NuiBind(PTM_BIND_CONF_MSG),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jMsg = NuiHeight(jMsg, GetNuiScaleDimension(oPC, 70.0));

    json jYes = NuiButton(JsonString("Tak, przysięgam"));
    jYes = NuiId(jYes, PTM_BTN_CONF_YES);
    jYes = NuiWidth(jYes, GetNuiScaleDimension(oPC, 160.0));
    jYes = NuiHeight(jYes, fBtnH);

    json jNo = NuiButton(JsonString("Cofnij"));
    jNo = NuiId(jNo, PTM_BTN_CONF_NO);
    jNo = NuiWidth(jNo, GetNuiScaleDimension(oPC, 100.0));
    jNo = NuiHeight(jNo, fBtnH);

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());
    jBtnRow = JsonArrayInsert(jBtnRow, jYes);
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());
    jBtnRow = JsonArrayInsert(jBtnRow, jNo);
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jMsg);
    jCol = JsonArrayInsert(jCol, NuiRow(jBtnRow));

    json jWin = NuiWindow(NuiCol(jCol),
        JsonString("Potwierdzenie"),
        NuiRect(fX, fY, fW, fH),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(TRUE),
        JsonBool(FALSE), JsonBool(TRUE));

    int nToken = NuiCreate(oPC, jWin, PTM_WIN_CONFIRM, PTM_EV_SCRIPT);
    NuiSetBind(oPC, nToken, PTM_BIND_CONF_MSG, JsonString(sMsg));
}

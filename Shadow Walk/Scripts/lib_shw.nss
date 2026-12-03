// lib_shw.nss — NUI layout, core logic, and effect management for Shadow Walk

#include "lib_shw_def"

// ================================================================
// Internal helpers
// ================================================================

string ShwGetStatusText(int nCor)
{
    if (nCor >= SHW_COR_CONSUMED) return "Pochłonięty przez Mrok";
    if (nCor >= SHW_COR_MARKED)   return "Naznaczony Mrokiem";
    if (nCor >= SHW_COR_TOUCHED)  return "Dotknięty Cieniem";
    return "Nieskalany";
}

json ShwGetStatusColor(int nCor)
{
    if (nCor >= SHW_COR_CONSUMED) return NuiColor(200,  40,  40);  // deep red
    if (nCor >= SHW_COR_MARKED)   return NuiColor(170,  80, 220);  // purple
    if (nCor >= SHW_COR_TOUCHED)  return NuiColor(140, 140, 220);  // pale blue
    return NuiColor(200, 200, 200);                                  // grey-white
}

string ShwGetStepTip(int nCharges, int nCor)
{
    if (nCharges <= 0)
        return "Ładunki wyczerpane — cień zbiera się powoli.";
    if (nCor >= SHW_COR_MAX)
        return "Mrok jest zbyt głęboki — oczyść się najpierw.";
    return "Krok przez Cień: wybierz cel w zasięgu " + IntToString(SHW_STEP_RANGE) + " m.";
}

// ================================================================
// NUI layout
// ================================================================

json ShwBuildPanel(object oPC)
{
    float fW     = GetNuiScaleDimension(oPC, 240.0);
    float fBtnH  = GetNuiScaleDimension(oPC, 28.0);
    float fLblH  = GetNuiScaleDimension(oPC, 20.0);
    float fBarH  = GetNuiScaleDimension(oPC, 18.0);

    // -- Title row --
    json jTitle = NuiLabel(JsonString("Umbra — Krok przez Mrok"),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiHeight(jTitle, fLblH);

    json jClose = NuiButton(JsonString("X"));
    jClose = NuiId(jClose, SHW_BTN_CLOSE);
    jClose = NuiWidth(jClose, GetNuiScaleDimension(oPC, 26.0));
    jClose = NuiHeight(jClose, fLblH);

    json jTitleRow = JsonArray();
    jTitleRow = JsonArrayInsert(jTitleRow, jTitle);
    jTitleRow = JsonArrayInsert(jTitleRow, jClose);

    // -- Charges row --
    json jChargeLbl = NuiLabel(JsonString("Ładunki:"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jChargeLbl = NuiWidth(jChargeLbl, GetNuiScaleDimension(oPC, 70.0));
    jChargeLbl = NuiHeight(jChargeLbl, fLblH);

    json jChargeVal = NuiLabel(NuiBind(SHW_BIND_CHARGES),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jChargeVal = NuiHeight(jChargeVal, fLblH);

    json jChargeRow = JsonArray();
    jChargeRow = JsonArrayInsert(jChargeRow, jChargeLbl);
    jChargeRow = JsonArrayInsert(jChargeRow, jChargeVal);

    // -- Corruption bar row --
    json jCorLbl = NuiLabel(NuiBind(SHW_BIND_COR_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jCorLbl = NuiHeight(jCorLbl, fLblH);

    json jBar = NuiProgress(NuiBind(SHW_BIND_COR_VAL), NuiBind(SHW_BIND_COR_MAX));
    jBar = NuiHeight(jBar, fBarH);

    // -- Status row --
    json jStatusLbl = NuiLabel(NuiBind(SHW_BIND_STATUS),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jStatusLbl = NuiStyleForegroundColor(jStatusLbl, NuiBind(SHW_BIND_STATUS_COL));
    jStatusLbl = NuiHeight(jStatusLbl, fLblH);

    // -- Shadow Step button --
    json jStepBtn = NuiButton(JsonString("Krok przez Cień"));
    jStepBtn = NuiId(jStepBtn, SHW_BTN_STEP);
    jStepBtn = NuiEnabled(jStepBtn, NuiBind(SHW_BIND_STEP_ENA));
    jStepBtn = NuiTooltip(jStepBtn, NuiBind(SHW_BIND_STEP_TIP));
    jStepBtn = NuiHeight(jStepBtn, fBtnH);

    // -- Cleanse button (only shown near shrine) --
    json jClnsLbl = NuiLabel(
        JsonString("Oczyszczenie — " + IntToString(SHW_CLEANSE_HP) + " HP + " + IntToString(SHW_CLEANSE_GOLD) + " sz"),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jClnsLbl = NuiHeight(jClnsLbl, fLblH);

    json jClnsBtn = NuiButton(JsonString("Oczyść się"));
    jClnsBtn = NuiId(jClnsBtn, SHW_BTN_CLEANSE);
    jClnsBtn = NuiEnabled(jClnsBtn, NuiBind(SHW_BIND_CLNS_ENA));
    jClnsBtn = NuiHeight(jClnsBtn, fBtnH);

    json jClnsGroup = NuiGroup(
        NuiCol(JsonArrayInsert(JsonArrayInsert(JsonArray(), jClnsLbl), jClnsBtn)),
        FALSE, NUI_SCROLLBARS_NONE);
    jClnsGroup = NuiVisible(jClnsGroup, NuiBind(SHW_BIND_CLNS_VIS));

    // -- Assemble column --
    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiRow(jTitleRow));
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 4.0));
    jCol = JsonArrayInsert(jCol, NuiRow(jChargeRow));
    jCol = JsonArrayInsert(jCol, jCorLbl);
    jCol = JsonArrayInsert(jCol, jBar);
    jCol = JsonArrayInsert(jCol, jStatusLbl);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 4.0));
    jCol = JsonArrayInsert(jCol, jStepBtn);
    jCol = JsonArrayInsert(jCol, jClnsGroup);

    return NuiCol(jCol);
}

// ================================================================
// Window lifecycle
// ================================================================

void ShwOpenPanel(object oPC)
{
    int nToken = NuiFindWindow(oPC, SHW_WINDOW);
    if (nToken != 0)
    {
        ShwUpdatePanel(oPC);
        return;
    }

    float fW = GetNuiScaleDimension(oPC, 250.0);
    float fH = GetNuiScaleDimension(oPC, 240.0);
    float fX = IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - fW - 10.0;
    float fY = IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - fH - 80.0;

    json jWin = NuiWindow(
        ShwBuildPanel(oPC),
        JsonBool(FALSE),
        NuiBind(SHW_BIND_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE));

    nToken = NuiCreate(oPC, jWin, SHW_WINDOW, SHW_EV_SCRIPT);
    NuiSetBind(oPC, nToken, SHW_BIND_GEOM, NuiRect(fX, fY, fW, fH));

    ShwUpdatePanel(oPC);
}

void ShwUpdatePanel(object oPC)
{
    int nToken = NuiFindWindow(oPC, SHW_WINDOW);
    if (nToken == 0) return;

    int nCharges = GetLocalInt(oPC, SHW_LVAR_CHARGES);
    int nCor     = GetLocalInt(oPC, SHW_LVAR_CORRUPTION);
    int bNear    = ShwIsNearShrine(oPC);
    int bStepOk  = (nCharges > 0 && nCor < SHW_COR_MAX);

    NuiSetBind(oPC, nToken, SHW_BIND_CHARGES,
        JsonString(IntToString(nCharges) + " / " + IntToString(SHW_MAX_CHARGES)));
    NuiSetBind(oPC, nToken, SHW_BIND_COR_VAL,   JsonFloat(IntToFloat(nCor)));
    NuiSetBind(oPC, nToken, SHW_BIND_COR_MAX,   JsonFloat(IntToFloat(SHW_COR_MAX)));
    NuiSetBind(oPC, nToken, SHW_BIND_COR_LBL,
        JsonString("Mrok: " + IntToString(nCor) + " / " + IntToString(SHW_COR_MAX)));
    NuiSetBind(oPC, nToken, SHW_BIND_STATUS,     JsonString(ShwGetStatusText(nCor)));
    NuiSetBind(oPC, nToken, SHW_BIND_STATUS_COL, ShwGetStatusColor(nCor));
    NuiSetBind(oPC, nToken, SHW_BIND_STEP_ENA,   JsonBool(bStepOk));
    NuiSetBind(oPC, nToken, SHW_BIND_STEP_TIP,   JsonString(ShwGetStepTip(nCharges, nCor)));
    NuiSetBind(oPC, nToken, SHW_BIND_CLNS_VIS,   JsonBool(bNear));
    NuiSetBind(oPC, nToken, SHW_BIND_CLNS_ENA,   JsonBool(bNear && nCor > 0));
}

// ================================================================
// Shadow step
// ================================================================

void ShwDoStep(object oPC)
{
    int nCharges = GetLocalInt(oPC, SHW_LVAR_CHARGES);
    int nCor     = GetLocalInt(oPC, SHW_LVAR_CORRUPTION);

    if (nCharges <= 0)
    {
        SendMessageToPC(oPC, "[Umbra] Ładunki wyczerpane — poczekaj, aż cień się zbierze.");
        return;
    }
    if (nCor >= SHW_COR_MAX)
    {
        SendMessageToPC(oPC, "[Umbra] Mrok jest zbyt głęboki — oczyść się przy sanktuarium.");
        return;
    }

    SetLocalInt(oPC, SHW_LVAR_TARGETING, 1);
    EnterTargetingMode(oPC, OBJECT_TYPE_ALL);
    SendMessageToPC(oPC, "[Umbra] Wybierz cel skoku cienia...");
}

void ShwExecuteStep(object oPC, location lTarget)
{
    location lHere  = GetLocation(oPC);
    float    fDist  = GetDistanceBetweenLocations(lHere, lTarget);

    if (fDist > IntToFloat(SHW_STEP_RANGE))
    {
        SendMessageToPC(oPC, "[Umbra] Za daleko — cień nie sięga tak daleko.");
        return;
    }
    if (fDist < 0.5)
    {
        SendMessageToPC(oPC, "[Umbra] Za blisko — wybierz odleglejszy cel.");
        return;
    }

    int nCharges = GetLocalInt(oPC, SHW_LVAR_CHARGES);
    int nCor     = GetLocalInt(oPC, SHW_LVAR_CORRUPTION);

    nCharges = (nCharges > 0) ? nCharges - 1 : 0;
    nCor     = (nCor + SHW_COR_PER_STEP < SHW_COR_MAX)
                   ? nCor + SHW_COR_PER_STEP
                   : SHW_COR_MAX;

    // Departure visual
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT,
        EffectVisualEffect(SHW_VFX_STEP_DEPART), lHere);

    JumpToLocation(oPC, lTarget);

    // Arrival visual (delayed to match teleport)
    DelayCommand(0.1, ApplyEffectAtLocation(DURATION_TYPE_INSTANT,
        EffectVisualEffect(SHW_VFX_STEP_ARRIVE), lTarget));

    SetLocalInt(oPC, SHW_LVAR_CHARGES,    nCharges);
    SetLocalInt(oPC, SHW_LVAR_CORRUPTION, nCor);
    ShwDbSaveState(oPC, nCor, nCharges);

    int nOldCor = (nCor - SHW_COR_PER_STEP > 0) ? nCor - SHW_COR_PER_STEP : 0;
    ShwApplyCorruptionEffects(oPC, nCor);

    if (nCor >= SHW_COR_TOUCHED && nOldCor < SHW_COR_TOUCHED)
        FloatingTextStringOnCreature("Cień przywarł do twojej duszy...", oPC, FALSE);
    else if (nCor >= SHW_COR_MARKED && nOldCor < SHW_COR_MARKED)
        FloatingTextStringOnCreature("Mrok naznaczył cię — czujesz chłód między żebrami.", oPC, FALSE);
    else if (nCor >= SHW_COR_CONSUMED && nOldCor < SHW_COR_CONSUMED)
        FloatingTextStringOnCreature("Zostałeś pochłonięty przez Mrok. Coś cię śledzi.", oPC, FALSE);

    ShwUpdatePanel(oPC);
}

// ================================================================
// Corruption effects
// ================================================================

void ShwRemoveCorruptionEffects(object oPC)
{
    // Restart-on-remove loop — safe against iterator invalidation
    int bFound = TRUE;
    while (bFound)
    {
        bFound = FALSE;
        effect eEff = GetFirstEffect(oPC);
        while (GetIsEffectValid(eEff))
        {
            if (GetEffectTag(eEff) == SHW_EFFECT_TAG)
            {
                RemoveEffect(oPC, eEff);
                bFound = TRUE;
                break;
            }
            eEff = GetNextEffect(oPC);
        }
    }
}

void ShwApplyCorruptionEffects(object oPC, int nCor)
{
    ShwRemoveCorruptionEffects(oPC);

    if (nCor < SHW_COR_TOUCHED) return;

    if (nCor >= SHW_COR_CONSUMED)
    {
        // Tier 3: concealment 20% + heavy shadow blur + speed penalty
        effect eConc  = TagEffect(EffectConcealment(20, MISS_CHANCE_TYPE_NORMAL), SHW_EFFECT_TAG);
        effect eBlur  = TagEffect(EffectVisualEffect(VFX_DUR_BLUR), SHW_EFFECT_TAG);
        effect eSpd   = TagEffect(EffectMovementSpeedDecrease(15), SHW_EFFECT_TAG);
        effect eHide  = TagEffect(EffectSkillIncrease(SKILL_HIDE, 4), SHW_EFFECT_TAG);
        effect eSneak = TagEffect(EffectSkillIncrease(SKILL_MOVE_SILENTLY, 4), SHW_EFFECT_TAG);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(eConc),  oPC);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(eBlur),  oPC);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(eSpd),   oPC);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(eHide),  oPC);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(eSneak), oPC);
    }
    else if (nCor >= SHW_COR_MARKED)
    {
        // Tier 2: concealment 10% + blur + bonus to stealth
        effect eConc  = TagEffect(EffectConcealment(10, MISS_CHANCE_TYPE_NORMAL), SHW_EFFECT_TAG);
        effect eBlur  = TagEffect(EffectVisualEffect(VFX_DUR_BLUR), SHW_EFFECT_TAG);
        effect eHide  = TagEffect(EffectSkillIncrease(SKILL_HIDE, 3), SHW_EFFECT_TAG);
        effect eSneak = TagEffect(EffectSkillIncrease(SKILL_MOVE_SILENTLY, 3), SHW_EFFECT_TAG);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(eConc),  oPC);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(eBlur),  oPC);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(eHide),  oPC);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(eSneak), oPC);
    }
    else
    {
        // Tier 1 (25–54): blur + minor stealth bonus
        effect eBlur  = TagEffect(EffectVisualEffect(VFX_DUR_BLUR), SHW_EFFECT_TAG);
        effect eHide  = TagEffect(EffectSkillIncrease(SKILL_HIDE, 2), SHW_EFFECT_TAG);
        effect eSneak = TagEffect(EffectSkillIncrease(SKILL_MOVE_SILENTLY, 2), SHW_EFFECT_TAG);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(eBlur),  oPC);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(eHide),  oPC);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(eSneak), oPC);
    }
}

// ================================================================
// Cleanse
// ================================================================

int ShwIsNearShrine(object oPC)
{
    object oShrine = GetNearestObjectByTag(SHW_SHRINE_TAG, oPC);
    if (!GetIsObjectValid(oShrine)) return FALSE;
    return (GetDistanceBetween(oPC, oShrine) <= 5.0);
}

void ShwDoCleanse(object oPC)
{
    if (!ShwIsNearShrine(oPC))
    {
        SendMessageToPC(oPC, "[Umbra] Musisz stać przy sanktuarium światła, by się oczyścić.");
        return;
    }

    int nCor = GetLocalInt(oPC, SHW_LVAR_CORRUPTION);
    if (nCor <= 0)
    {
        SendMessageToPC(oPC, "[Umbra] Twoja dusza jest nieskalana — oczyszczenie niepotrzebne.");
        return;
    }

    int nHP   = GetCurrentHitPoints(oPC);
    int nGold = GetGold(oPC);

    if (nHP <= SHW_CLEANSE_HP)
    {
        SendMessageToPC(oPC, "[Umbra] Za słaby — oczyszczenie kosztuje " + IntToString(SHW_CLEANSE_HP) + " HP.");
        return;
    }
    if (nGold < SHW_CLEANSE_GOLD)
    {
        SendMessageToPC(oPC, "[Umbra] Za mało złota — potrzebujesz " + IntToString(SHW_CLEANSE_GOLD) + " sztuk.");
        return;
    }

    // Pay the cost
    AssignCommand(oPC, TakeGoldFromCreature(SHW_CLEANSE_GOLD, oPC, TRUE));
    effect eDmg = EffectDamage(SHW_CLEANSE_HP, DAMAGE_TYPE_DIVINE);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eDmg, oPC);

    // Apply a brief purification flash (VFX_FNF_DISPEL is universally available)
    ApplyEffectToObject(DURATION_TYPE_INSTANT,
        EffectVisualEffect(VFX_FNF_DISPEL), oPC);

    SetLocalInt(oPC, SHW_LVAR_CORRUPTION, 0);
    ShwDbSaveState(oPC, 0, GetLocalInt(oPC, SHW_LVAR_CHARGES));
    ShwRemoveCorruptionEffects(oPC);

    FloatingTextStringOnCreature(
        "Światło wypala cień z twojej duszy — ból jest oczyszczający.", oPC, FALSE);
    SendMessageToPC(oPC, "[Umbra] Skażenie Mrokiem zostało usunięte.");

    ShwUpdatePanel(oPC);
}

// ================================================================
// Periodic heartbeat tick (called every ~60s per PC)
// ================================================================

void ShwTickDecay(object oPC)
{
    if (!GetIsObjectValid(oPC) || !GetIsPC(oPC)) return;

    int nCor     = GetLocalInt(oPC, SHW_LVAR_CORRUPTION);
    int nCharges = GetLocalInt(oPC, SHW_LVAR_CHARGES);

    // Decay corruption
    int nOldCor = nCor;
    nCor = (nCor - SHW_DECAY_PER_TICK > 0) ? nCor - SHW_DECAY_PER_TICK : 0;

    // Recharge one charge if below max
    if (nCharges < SHW_MAX_CHARGES)
        nCharges++;

    // Shadow haunt: chance to spawn hostile wisps at high corruption
    if (nOldCor >= SHW_COR_CONSUMED)
    {
        if (d6(1) == 1) // 1-in-6 each minute
        {
            object oShadow = CreateObject(OBJECT_TYPE_CREATURE, "shw_shadow", GetLocation(oPC), FALSE, "");
            if (GetIsObjectValid(oShadow))
            {
                FloatingTextStringOnCreature(
                    "Coś materializuje się z cienia za tobą...", oPC, FALSE);
                // Shadow targets the PC immediately
                AssignCommand(oShadow, ActionAttack(oPC));
            }
        }
    }

    // Re-apply effects if corruption tier changed
    int nOldTier = (nOldCor >= SHW_COR_CONSUMED) ? 3
                 : (nOldCor >= SHW_COR_MARKED)   ? 2
                 : (nOldCor >= SHW_COR_TOUCHED)  ? 1 : 0;
    int nNewTier = (nCor >= SHW_COR_CONSUMED) ? 3
                 : (nCor >= SHW_COR_MARKED)   ? 2
                 : (nCor >= SHW_COR_TOUCHED)  ? 1 : 0;
    if (nNewTier != nOldTier)
        ShwApplyCorruptionEffects(oPC, nCor);

    SetLocalInt(oPC, SHW_LVAR_CORRUPTION, nCor);
    SetLocalInt(oPC, SHW_LVAR_CHARGES,    nCharges);
    ShwDbSaveState(oPC, nCor, nCharges);

    ShwUpdatePanel(oPC);
}

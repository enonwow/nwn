// lib_lun.nss — Lunar Tides: core logic, effect application, NUI construction

#include "lib_lun_def"

void LunOpenAlmanac(object oPC);
void LunFeedCurrentPhase(object oPC, int nToken);
void LunFeedCalendar(object oPC, int nToken);
void LunHeartbeat();

// ----------------------------------------------------------------
// Moon advancement
// ----------------------------------------------------------------

// Called on module load, PC enter, or heartbeat timer.
// Advances moon_day by however many LUN_HOURS_PER_DAY have elapsed
// since last_advanced.  Returns TRUE if the phase changed.
int LunAdvanceMoon()
{
    int nLastAdv  = LunGetLastAdvanced();
    int nNow      = FloatToInt(IntToFloat(nLastAdv)); // just to have int var
    // Get current unix time via SQLite
    sqlquery qNow = SqlPrepareQueryCampaign("lun",
        "SELECT CAST(strftime('%s','now') AS INTEGER)");
    if(!SqlStep(qNow)) return FALSE;
    nNow = SqlGetInt(qNow, 0);

    int nSecondsPerDay = FloatToInt(LUN_HOURS_PER_DAY * 3600.0);
    int nElapsed = nNow - nLastAdv;
    if(nElapsed < nSecondsPerDay) return FALSE;

    int nDaysElapsed = nElapsed / nSecondsPerDay;
    if(nDaysElapsed <= 0) return FALSE;

    int nOldDay   = LunGetMoonDay();
    int nOldPhase = LunDayToPhase(nOldDay);

    int nNewDay = ((nOldDay - 1 + nDaysElapsed) % 28) + 1;
    LunSetMoonDay(nNewDay);

    int nNewPhase = LunDayToPhase(nNewDay);

    // Update campaign variable so other systems can poll
    SetCampaignInt("lun", LUN_CVAR_PHASE, nNewPhase);

    return (nNewPhase != nOldPhase);
}

// ----------------------------------------------------------------
// Effect application
// ----------------------------------------------------------------

// Applies a permanent effect and stores a tag so we can remove it later.
// Uses SignalEvent trick: we apply with DURATION_TYPE_PERMANENT from module.
void LunApplyTaggedEffect(object oPC, effect eEff)
{
    eEff = SupernaturalEffect(eEff);
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, eEff, oPC);
}

// Strips all effects bearing the LUN supnat tag off oPC.
// NWN:EE tracks effect creators, so we iterate and remove those whose
// creator is OBJECT_SELF (the module when called from module context).
void LunStripPhaseEffects(object oPC)
{
    effect eEff = GetFirstEffect(oPC);
    while(GetIsEffectValid(eEff))
    {
        effect eNext = GetNextEffect(oPC);
        if(GetEffectType(eEff) != EFFECT_TYPE_INVALIDEFFECT)
        {
            int nSubType = GetEffectSubType(eEff);
            // All our effects are supernatural (subtype 2)
            if(nSubType == SUBTYPE_SUPERNATURAL)
            {
                object oCreator = GetEffectCreator(eEff);
                // Module object is the creator when applied from sys scripts
                if(oCreator == GetModule())
                    RemoveEffect(oPC, eEff);
            }
        }
        eEff = eNext;
    }
}

// Determine if the PC has a primary/secondary class matching nClass.
int LunPCHasClass(object oPC, int nClass)
{
    return (GetLevelByClass(nClass, oPC) > 0);
}

int LunPCIsNatureCaster(object oPC)
{
    return (LunPCHasClass(oPC, CLASS_TYPE_DRUID) ||
            LunPCHasClass(oPC, CLASS_TYPE_RANGER));
}

int LunPCIsNecromancer(object oPC)
{
    // Treat wizard/sorcerer who have necro as first domain, or just any arcane caster
    // as a rough approximation; exact detection requires NWNX_Creature
    return (LunPCHasClass(oPC, CLASS_TYPE_WIZARD) ||
            LunPCHasClass(oPC, CLASS_TYPE_SORCERER));
}

int LunPCIsRogue(object oPC)
{
    return (LunPCHasClass(oPC, CLASS_TYPE_ROGUE) ||
            LunPCHasClass(oPC, CLASS_TYPE_ASSASSIN));
}

// Apply this phase's gameplay effects to a single PC.
// Idempotent: strips old effects first.
void LunApplyEffects(object oPC)
{
    if(!GetIsPC(oPC)) return;

    int nDay   = LunGetMoonDay();
    int nPhase = LunDayToPhase(nDay);

    // Skip if same phase is already applied
    if(LunGetPCAppliedPhase(oPC) == nPhase) return;

    LunStripPhaseEffects(oPC);

    switch(nPhase)
    {
        case LUN_PHASE_NEW:
        case LUN_PHASE_WANCRESCENT:
            // All PCs: basic darkness shroud
            LunApplyTaggedEffect(oPC, EffectSkillIncrease(SKILL_HIDE,          2));
            LunApplyTaggedEffect(oPC, EffectSkillIncrease(SKILL_MOVE_SILENTLY, 2));
            // Rogues and assassins get an extra edge in moonless nights
            if(LunPCIsRogue(oPC))
            {
                LunApplyTaggedEffect(oPC, EffectSkillIncrease(SKILL_HIDE,          1));
                LunApplyTaggedEffect(oPC, EffectSkillIncrease(SKILL_MOVE_SILENTLY, 1));
                LunApplyTaggedEffect(oPC, EffectSkillIncrease(SKILL_OPEN_LOCK,     3));
            }
            break;

        case LUN_PHASE_WAXCRESCENT:
            LunApplyTaggedEffect(oPC, EffectSkillIncrease(SKILL_SURVIVAL,      2));
            LunApplyTaggedEffect(oPC, EffectSkillIncrease(SKILL_SEARCH,        1));
            break;

        case LUN_PHASE_FIRSTQUARTER:
            if(LunPCIsNatureCaster(oPC))
            {
                LunApplyTaggedEffect(oPC, EffectSkillIncrease(SKILL_SURVIVAL,     2));
                LunApplyTaggedEffect(oPC, EffectSkillIncrease(SKILL_SPELLCRAFT,   1));
            }
            else
            {
                LunApplyTaggedEffect(oPC, EffectSkillIncrease(SKILL_SURVIVAL,     1));
            }
            break;

        case LUN_PHASE_WAXGIBBOUS:
            if(LunPCIsNatureCaster(oPC))
                LunApplyTaggedEffect(oPC, EffectSkillIncrease(SKILL_SPELLCRAFT,   2));
            LunApplyTaggedEffect(oPC, EffectAttackIncrease(1, ATTACK_BONUS_MISC));
            break;

        case LUN_PHASE_FULL:
            // All PCs: attack up, concentration down (moon madness)
            LunApplyTaggedEffect(oPC, EffectAttackIncrease(2, ATTACK_BONUS_MISC));
            LunApplyTaggedEffect(oPC, EffectDamageIncrease(2, DAMAGE_TYPE_BLUDGEONING));
            LunApplyTaggedEffect(oPC, EffectSkillDecrease(SKILL_CONCENTRATION,    2));
            // Wilkołak flag — other systems check the campaign var
            if(GetLocalInt(oPC, "LUN_IS_LYCANTHROPE"))
            {
                // Notify lycanthrope; actual transformation is their system's job
                SendMessageToPC(oPC, "[Pełnia] Coś w tobie ryczy. Kontrola zaciera się...");
                FloatingTextStringOnCreature(
                    "Pełnia. Bestia w tobie pragnie wolności.", oPC, FALSE);
            }
            break;

        case LUN_PHASE_WANGIBBOUS:
            LunApplyTaggedEffect(oPC, EffectAttackIncrease(1, ATTACK_BONUS_MISC));
            if(LunPCIsNecromancer(oPC))
                LunApplyTaggedEffect(oPC, EffectSkillIncrease(SKILL_SPELLCRAFT,   2));
            break;

        case LUN_PHASE_LASTQUARTER:
            if(LunPCIsNecromancer(oPC))
                LunApplyTaggedEffect(oPC, EffectSkillIncrease(SKILL_SPELLCRAFT,   2));
            LunApplyTaggedEffect(oPC, EffectAttackIncrease(1, ATTACK_BONUS_MISC));
            break;
    }

    LunSetPCAppliedPhase(oPC, nPhase);

    // Send brief notification on phase change (not on fresh log-in if same phase)
    string sMsg = "[Lunarny] Faza: " + LunPhaseName(nPhase) + ".";
    SendMessageToPC(oPC, sMsg);
}

// Applies effects to all online PCs.
void LunApplyEffectsAll()
{
    object oPC = GetFirstPC();
    while(GetIsObjectValid(oPC))
    {
        LunApplyEffects(oPC);
        oPC = GetNextPC();
    }
}

// Called on module heartbeat timer to advance moon and refresh effects.
void LunHeartbeat();
void LunHeartbeat()
{
    int bChanged = LunAdvanceMoon();
    if(bChanged)
    {
        int nDay   = LunGetMoonDay();
        int nPhase = LunDayToPhase(nDay);
        // Announce phase transition to all PCs
        object oPC = GetFirstPC();
        while(GetIsObjectValid(oPC))
        {
            // Clear applied phase so effects are re-applied
            LunSetPCAppliedPhase(oPC, -1);
            LunApplyEffects(oPC);
            oPC = GetNextPC();
        }
        // Broadcast to server
        string sAnn = "[Lunarny] Faza księżyca zmienia się: " + LunPhaseName(nPhase) + ".";
        SendMessageToAllDMs(sAnn);

        // Specific full/new moon broadcasts
        if(nPhase == LUN_PHASE_FULL)
            SendMessageToAllDMs("[Lunarny] UWAGA: Pełnia. Wilkołaki aktywne.");
        else if(nPhase == LUN_PHASE_NEW)
            SendMessageToAllDMs("[Lunarny] UWAGA: Nów. Nieumarli wzmocnieni.");
    }

    // Reschedule self — 60s poll; actual advance fires when enough time has passed
    DelayCommand(60.0, LunHeartbeat());
}

// ----------------------------------------------------------------
// Countdown helpers
// ----------------------------------------------------------------

int LunDaysToNextPhase(int nTargetPhase)
{
    int nCurrentDay = LunGetMoonDay();
    int nCurrentPhase = LunDayToPhase(nCurrentDay);

    // Find the first day > current where the phase matches
    int i;
    for(i = 1; i <= 28; i++)
    {
        int nCheckDay   = ((nCurrentDay - 1 + i) % 28) + 1;
        int nCheckPhase = LunDayToPhase(nCheckDay);
        if(nCheckPhase == nTargetPhase && nCheckDay != nCurrentDay)
            return i;
    }
    return 28; // shouldn't happen
}

// ----------------------------------------------------------------
// NUI — Current phase view
// ----------------------------------------------------------------

json LunBuildCurrentPhaseView(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, 32.0);
    float fIconSz= GetNuiScaleDimension(oPC, 100.0);
    float fDescH = GetNuiScaleDimension(oPC, 120.0);
    float fEffH  = GetNuiScaleDimension(oPC, 130.0);

    // Phase icon (large)
    json jIcon = NuiButtonImage(NuiBind(LUN_BIND_PHASE_ICON));
    jIcon = NuiWidth (jIcon, fIconSz);
    jIcon = NuiHeight(jIcon, fIconSz);
    jIcon = NuiTooltip(jIcon, NuiBind(LUN_BIND_PHASE_NAME));

    // Phase name + day label
    json jNameLbl = NuiLabel(NuiBind(LUN_BIND_PHASE_NAME),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jNameLbl = NuiHeight(jNameLbl, fBtnH);

    json jDayLbl = NuiLabel(NuiBind(LUN_BIND_PHASE_DAY),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jDayLbl = NuiHeight(jDayLbl, GetNuiScaleDimension(oPC, 22.0));

    // Description text box
    json jDescBox = NuiGroup(NuiText(NuiBind(LUN_BIND_PHASE_DESC), FALSE),
        TRUE, NUI_SCROLLBARS_NONE);
    jDescBox = NuiHeight(jDescBox, fDescH);

    // Separator label
    json jEffHdrLbl = NuiLabel(NuiBind(LUN_BIND_EFFECT_HDR),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jEffHdrLbl = NuiHeight(jEffHdrLbl, GetNuiScaleDimension(oPC, 22.0));

    // Effects text box
    json jEffBox = NuiGroup(NuiText(NuiBind(LUN_BIND_EFFECT_TXT), FALSE),
        TRUE, NUI_SCROLLBARS_NONE);
    jEffBox = NuiHeight(jEffBox, fEffH);

    // Countdown row
    json jNextFullLbl = NuiLabel(NuiBind(LUN_BIND_NEXT_FULL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    json jNextNewLbl  = NuiLabel(NuiBind(LUN_BIND_NEXT_NEW),
        JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));

    json jCountRow = JsonArray();
    jCountRow = JsonArrayInsert(jCountRow, jNextFullLbl);
    jCountRow = JsonArrayInsert(jCountRow, NuiSpacer());
    jCountRow = JsonArrayInsert(jCountRow, jNextNewLbl);

    // Icon centered row
    json jIconRow = JsonArray();
    jIconRow = JsonArrayInsert(jIconRow, NuiSpacer());
    jIconRow = JsonArrayInsert(jIconRow, jIcon);
    jIconRow = JsonArrayInsert(jIconRow, NuiSpacer());

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiRow(jIconRow));
    jCol = JsonArrayInsert(jCol, jNameLbl);
    jCol = JsonArrayInsert(jCol, jDayLbl);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 6.0));
    jCol = JsonArrayInsert(jCol, jDescBox);
    jCol = JsonArrayInsert(jCol, jEffHdrLbl);
    jCol = JsonArrayInsert(jCol, jEffBox);
    jCol = JsonArrayInsert(jCol, NuiRow(jCountRow));

    return NuiCol(jCol);
}

// ----------------------------------------------------------------
// NUI — Calendar view (28-day grid, 7 days per row = 4 rows)
// ----------------------------------------------------------------

json LunBuildCalendarView(object oPC)
{
    float fRowH   = GetNuiScaleDimension(oPC, 42.0);
    float fCellW  = GetNuiScaleDimension(oPC, 68.0);

    // Build a list with 28 items, each showing day number + phase glyph
    // Template: [ day_label | glyph ]
    json jDayLbl = NuiLabel(NuiBind(LUN_BIND_CAL_DAY),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jDayLbl = NuiStyleForegroundColor(jDayLbl, NuiBind(LUN_BIND_CAL_COLOR));
    jDayLbl = NuiWidth(jDayLbl, GetNuiScaleDimension(oPC, 26.0));

    json jGlyphLbl = NuiLabel(NuiBind(LUN_BIND_CAL_ICON),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jGlyphLbl = NuiStyleForegroundColor(jGlyphLbl, NuiBind(LUN_BIND_CAL_COLOR));

    json jCell = NuiGroup(
        NuiRow(JsonArrayInsert(JsonArrayInsert(JsonArray(), jDayLbl), jGlyphLbl)),
        TRUE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, "lun_cal_cell");
    jCell = NuiEncouraged(jCell, NuiBind(LUN_BIND_CAL_ENC));
    jCell = NuiWidth(jCell, fCellW);

    json jTmpl = JsonArrayInsert(JsonArray(),
        NuiListTemplateCell(jCell, fCellW, FALSE));

    json jList = NuiList(jTmpl, JsonInt(28), fRowH);
    jList = NuiHeight(jList, GetNuiScaleDimension(oPC, 390.0));
    jList = NuiTooltip(jList, JsonString("Kliknij dzień, aby zobaczyć jego fazę."));

    json jLegendLbl = NuiLabel(
        JsonString("( ) Nów  (/) Sierp  (|) Kwadra  (#) Wypukły  (O) Pełnia"),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jLegendLbl = NuiHeight(jLegendLbl, GetNuiScaleDimension(oPC, 22.0));

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jLegendLbl);
    jCol = JsonArrayInsert(jCol, jList);

    return NuiCol(jCol);
}

// ----------------------------------------------------------------
// NUI — Window creation
// ----------------------------------------------------------------

void LunOpenAlmanac(object oPC)
{
    if(NuiFindWindow(oPC, LUN_WINDOW) != 0)
    {
        NuiSetGroupLayout(oPC, NuiFindWindow(oPC, LUN_WINDOW),
            LUN_GRP_CONTENT, LunBuildCurrentPhaseView(oPC));
        LunFeedCurrentPhase(oPC, NuiFindWindow(oPC, LUN_WINDOW));
        SetLocalInt(oPC, LUN_LVAR_VIEW, 0);
        return;
    }

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))
              - GetNuiScaleDimension(oPC, LUN_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT))
              - GetNuiScaleDimension(oPC, LUN_H)) / 2.0;
    json jGeom = NuiRect(fCX, fCY, GetNuiScaleDimension(oPC, LUN_W),
                                   GetNuiScaleDimension(oPC, LUN_H));

    float fBtnH = GetNuiScaleDimension(oPC, 30.0);
    float fBtnW = GetNuiScaleDimension(oPC, 120.0);

    // Tab buttons
    json jTabNow = NuiButton(JsonString("Obecna faza"));
    jTabNow = NuiId(jTabNow, LUN_BTN_TAB_NOW);
    jTabNow = NuiWidth (jTabNow, fBtnW);
    jTabNow = NuiHeight(jTabNow, fBtnH);

    json jTabCal = NuiButton(JsonString("Almanach (28 dni)"));
    jTabCal = NuiId(jTabCal, LUN_BTN_TAB_CAL);
    jTabCal = NuiWidth (jTabCal, GetNuiScaleDimension(oPC, 150.0));
    jTabCal = NuiHeight(jTabCal, fBtnH);

    json jClose = NuiButton(JsonString("X"));
    jClose = NuiId(jClose, LUN_BTN_CLOSE);
    jClose = NuiWidth (jClose, GetNuiScaleDimension(oPC, 30.0));
    jClose = NuiHeight(jClose, fBtnH);

    json jTopRow = JsonArray();
    jTopRow = JsonArrayInsert(jTopRow, jTabNow);
    jTopRow = JsonArrayInsert(jTopRow, jTabCal);
    jTopRow = JsonArrayInsert(jTopRow, NuiSpacer());
    jTopRow = JsonArrayInsert(jTopRow, jClose);

    // Swappable content group
    json jContent = NuiGroup(LunBuildCurrentPhaseView(oPC), FALSE, NUI_SCROLLBARS_NONE);
    jContent = NuiId(jContent, LUN_GRP_CONTENT);

    json jRoot = NuiCol(JsonArrayInsert(
        JsonArrayInsert(JsonArray(), NuiRow(jTopRow)),
        jContent));

    json jWin = NuiWindow(jRoot,
        JsonString("Almanach Lunarny"),
        NuiBind(LUN_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE));

    int nToken = NuiCreate(oPC, jWin, LUN_WINDOW, LUN_EV_SCRIPT);
    NuiSetBind(oPC, nToken, LUN_WIN_GEOM, jGeom);

    SetLocalInt(oPC, LUN_LVAR_VIEW, 0);
    LunFeedCurrentPhase(oPC, nToken);
}

// ----------------------------------------------------------------
// NUI — Feed functions
// ----------------------------------------------------------------

void LunFeedCurrentPhase(object oPC, int nToken)
{
    int nDay   = LunGetMoonDay();
    int nPhase = LunDayToPhase(nDay);

    int nDaysToFull = LunDaysToNextPhase(LUN_PHASE_FULL);
    int nDaysToNew  = LunDaysToNextPhase(LUN_PHASE_NEW);

    NuiSetBind(oPC, nToken, LUN_BIND_PHASE_ICON, JsonString(LunPhaseIcon(nPhase)));
    NuiSetBind(oPC, nToken, LUN_BIND_PHASE_NAME, JsonString(LunPhaseName(nPhase)));
    NuiSetBind(oPC, nToken, LUN_BIND_PHASE_DAY,
        JsonString("Dzień cyklu: " + IntToString(nDay) + " / 28"));
    NuiSetBind(oPC, nToken, LUN_BIND_PHASE_DESC, JsonString(LunPhaseDesc(nPhase)));
    NuiSetBind(oPC, nToken, LUN_BIND_EFFECT_HDR,
        JsonString("— Efekty aktywne w tej fazie —"));
    NuiSetBind(oPC, nToken, LUN_BIND_EFFECT_TXT, JsonString(LunPhaseEffectText(nPhase)));

    string sNextFull = (nPhase == LUN_PHASE_FULL)
        ? "Pełnia: TERAZ"
        : "Do Pełni: " + IntToString(nDaysToFull) + " dni";
    string sNextNew  = (nPhase == LUN_PHASE_NEW)
        ? "Nów: TERAZ"
        : "Do Nówiu: " + IntToString(nDaysToNew) + " dni";

    NuiSetBind(oPC, nToken, LUN_BIND_NEXT_FULL, JsonString(sNextFull));
    NuiSetBind(oPC, nToken, LUN_BIND_NEXT_NEW,  JsonString(sNextNew));
}

void LunFeedCalendar(object oPC, int nToken)
{
    int nCurrentDay = LunGetMoonDay();

    json jDays   = JsonArray();
    json jIcons  = JsonArray();
    json jColors = JsonArray();
    json jEncs   = JsonArray();

    int i;
    for(i = 1; i <= 28; i++)
    {
        int nPhase = LunDayToPhase(i);
        string sDayLabel = IntToString(i);
        if(i < 10) sDayLabel = " " + sDayLabel;

        jDays   = JsonArrayInsert(jDays,   JsonString(sDayLabel));
        jIcons  = JsonArrayInsert(jIcons,  JsonString(LunPhaseGlyph(nPhase)));
        jColors = JsonArrayInsert(jColors, LunPhaseColor(nPhase));
        jEncs   = JsonArrayInsert(jEncs,   JsonBool(i == nCurrentDay));
    }

    NuiSetBind(oPC, nToken, LUN_BIND_CAL_DAY,   jDays);
    NuiSetBind(oPC, nToken, LUN_BIND_CAL_ICON,  jIcons);
    NuiSetBind(oPC, nToken, LUN_BIND_CAL_COLOR, jColors);
    NuiSetBind(oPC, nToken, LUN_BIND_CAL_ENC,   jEncs);
}

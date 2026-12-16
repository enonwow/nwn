#include "lib_bg_def"

string BG_GetTierFlavor(int nTier);

// ----------------------------------------------------------------
// Tier helpers
// ----------------------------------------------------------------

int BG_GetTier(int nDesecration)
{
    if(nDesecration >= BG_TIER5_MIN) return 5;
    if(nDesecration >= BG_TIER4_MIN) return 4;
    if(nDesecration >= BG_TIER3_MIN) return 3;
    if(nDesecration >= BG_TIER2_MIN) return 2;
    if(nDesecration >= BG_TIER1_MIN) return 1;
    return 0;
}

string BG_TierLabel(int nTier)
{
    switch(nTier)
    {
        case 1: return "[I] Mroczne Przeblyski";
        case 2: return "[II] Krecaca Zgroza";
        case 3: return "[III] Gleboka Profanacja";
        case 4: return "[IV] Pieklo Na Ziemi";
        case 5: return "[V] Przekleta Na Wieki";
    }
    return "[0] Nieskaz˙one";
}

json BG_TierColor(int nTier)
{
    switch(nTier)
    {
        case 1: return NuiColor(180, 180, 100);   // pale yellow
        case 2: return NuiColor(220, 150,  60);   // orange
        case 3: return NuiColor(220,  80,  80);   // red
        case 4: return NuiColor(180,  40, 180);   // purple
        case 5: return NuiColor(100,   0, 220);   // deep violet
    }
    return NuiColor(160, 220, 160);               // soft green: clean
}

// ----------------------------------------------------------------
// Public API: desecrate a location
// ----------------------------------------------------------------

void BG_DesecrateSite(object oArea, int nAmount, string sDesc)
{
    if(!GetIsObjectValid(oArea)) return;
    string sTag  = GetTag(oArea);
    string sName = GetName(oArea);
    int nBefore  = BG_GetDesecration(sTag);
    BG_UpsertSite(sTag, sName, nAmount, sDesc);
    int nAfter   = BG_GetDesecration(sTag);

    int nTBefore = BG_GetTier(nBefore);
    int nTAfter  = BG_GetTier(nAfter);

    // Notify all PCs in the area when tier increases
    if(nTAfter > nTBefore)
    {
        string sMsg = "[Spustoszenie] " + sName + " osiagnela " + BG_TierLabel(nTAfter) + ".";
        object oPC = GetFirstPC();
        while(GetIsObjectValid(oPC))
        {
            if(GetArea(oPC) == oArea)
                SendMessageToPC(oPC, sMsg);
            oPC = GetNextPC();
        }
    }
}

// ----------------------------------------------------------------
// Passive effects applied each heartbeat tick
// ----------------------------------------------------------------

// Toggleable effect helper: effect is tracked by tag on PC so we can remove it cleanly
effect BG_BuildTierEffect(int nTier)
{
    effect eResult = EffectLinkEffects(EffectVisualEffect(VFX_DUR_DARKNESS), EffectVisualEffect(VFX_DUR_DARKNESS));
    switch(nTier)
    {
        case 1:
            eResult = EffectSkillDecrease(SKILL_LISTEN, 1);
            eResult = EffectLinkEffects(eResult, EffectSkillDecrease(SKILL_SPOT, 1));
            break;
        case 2:
            eResult = EffectSavingThrowDecrease(SAVING_THROW_WILL, 2);
            eResult = EffectLinkEffects(eResult, EffectSkillDecrease(SKILL_LISTEN, 2));
            break;
        case 3:
            eResult = EffectSavingThrowDecrease(SAVING_THROW_ALL, 2);
            eResult = EffectLinkEffects(eResult, EffectSavingThrowDecrease(SAVING_THROW_WILL, 2));
            break;
        case 4:
            eResult = EffectSavingThrowDecrease(SAVING_THROW_ALL, 4);
            eResult = EffectLinkEffects(eResult, EffectAbilityDecrease(ABILITY_CONSTITUTION, 2));
            break;
        case 5:
            eResult = EffectSavingThrowDecrease(SAVING_THROW_ALL, 6);
            eResult = EffectLinkEffects(eResult, EffectAbilityDecrease(ABILITY_CONSTITUTION, 3));
            eResult = EffectLinkEffects(eResult, EffectAbilityDecrease(ABILITY_WISDOM, 2));
            break;
    }
    return TagEffect(eResult, "BG_TIER_EFFECT");
}

void BG_RemoveTierEffects(object oPC)
{
    effect e = GetFirstEffect(oPC);
    while(GetIsEffectValid(e))
    {
        if(GetEffectTag(e) == "BG_TIER_EFFECT")
            RemoveEffect(oPC, e);
        e = GetNextEffect(oPC);
    }
}

void BG_ApplyTierEffects(object oPC, int nTier)
{
    BG_RemoveTierEffects(oPC);
    if(nTier <= 0) return;

    // Undead and divine casters have inverted response
    int nRaceUndead = (GetRacialType(oPC) == RACIAL_TYPE_UNDEAD);
    if(nRaceUndead)
    {
        // Undead benefit from desecration
        effect eBonus = EffectAttackIncrease(nTier);
        eBonus = EffectLinkEffects(eBonus, EffectSavingThrowIncrease(SAVING_THROW_ALL, nTier));
        ApplyEffectToObject(DURATION_TYPE_TEMPORARY, TagEffect(eBonus, "BG_TIER_EFFECT"), oPC, BG_HB_INTERVAL + 1.0);
        return;
    }

    effect eTier = BG_BuildTierEffect(nTier);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eTier, oPC, BG_HB_INTERVAL + 1.0);

    // Tier 5: chance of Bestow Curse each tick
    if(nTier >= 5 && d100() <= 2)
    {
        ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
            EffectCurse(2, 2, 2, 2, 2, 2), oPC, 30.0);
        FloatingTextStringOnCreature(
            "Ziemia pochlynia twoja sile woli...", oPC, FALSE);
    }

    // Tier 4+: chance of blindness
    if(nTier >= 4 && d100() <= 5)
    {
        ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
            EffectBlindness(), oPC, 6.0);
        FloatingTextStringOnCreature(
            "Mrok wdziera sie w twoje oczy!", oPC, FALSE);
    }
}

// ----------------------------------------------------------------
// Heartbeat loop — runs on each PC while in a desecrated area
// ----------------------------------------------------------------

void BG_HeartbeatTick(object oPC, int nGen);

void BG_StartHeartbeat(object oPC)
{
    if(GetLocalInt(oPC, BG_LVAR_HB_ACTIVE)) return;
    SetLocalInt(oPC, BG_LVAR_HB_ACTIVE, 1);
    int nGen = GetLocalInt(oPC, BG_LVAR_HB_GEN) + 1;
    SetLocalInt(oPC, BG_LVAR_HB_GEN, nGen);
    DelayCommand(BG_HB_INTERVAL, BG_HeartbeatTick(oPC, nGen));
}

void BG_StopHeartbeat(object oPC)
{
    SetLocalInt(oPC, BG_LVAR_HB_ACTIVE, 0);
    BG_RemoveTierEffects(oPC);
}

void BG_HeartbeatTick(object oPC, int nGen)
{
    if(!GetIsObjectValid(oPC)) return;
    if(GetLocalInt(oPC, BG_LVAR_HB_GEN) != nGen) return;
    if(!GetLocalInt(oPC, BG_LVAR_HB_ACTIVE)) return;

    object oArea = GetArea(oPC);
    int nDesolation = BG_GetDesecration(GetTag(oArea));
    int nTier = BG_GetTier(nDesolation);

    if(nTier > 0)
        BG_ApplyTierEffects(oPC, nTier);
    else
        BG_RemoveTierEffects(oPC);

    DelayCommand(BG_HB_INTERVAL, BG_HeartbeatTick(oPC, nGen));
}

// ----------------------------------------------------------------
// Purification ritual
// ----------------------------------------------------------------

void BG_RitualTick(string sAreaTag, int nTicksLeft, object oLeader);

void BG_StartRitual(object oLeader, string sAreaTag)
{
    if(GetLocalInt(oLeader, BG_LVAR_IN_RITUAL)) return;
    int nDesolation = BG_GetDesecration(sAreaTag);
    if(BG_GetTier(nDesolation) <= 0)
    {
        SendMessageToPC(oLeader, "[Spustoszenie] To miejsce nie jest splamione.");
        return;
    }

    SetLocalInt   (oLeader, BG_LVAR_IN_RITUAL,  1);
    SetLocalString(oLeader, BG_LVAR_RITUAL_TAG, sAreaTag);
    int nGen = GetLocalInt(oLeader, BG_LVAR_RITUAL_GEN) + 1;
    SetLocalInt(oLeader, BG_LVAR_RITUAL_GEN, nGen);

    // Show ritual window
    int nToken = NuiFindWindow(oLeader, BG_WIN_RITUAL);
    if(nToken != 0) NuiDestroy(oLeader, nToken);

    float fW = GetNuiScaleDimension(oLeader, 420.0);
    float fH = GetNuiScaleDimension(oLeader, 240.0);
    float fX = (IntToFloat(GetPlayerDeviceProperty(oLeader, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - fW) / 2.0;
    float fY = (IntToFloat(GetPlayerDeviceProperty(oLeader, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - fH) / 2.0;

    float fBtnH = GetNuiScaleDimension(oLeader, 32.0);

    json jProgBar = NuiProgress(NuiBind(BG_BIND_RIT_PROG));
    jProgBar = NuiHeight(jProgBar, GetNuiScaleDimension(oLeader, 24.0));

    json jLabel = NuiLabel(NuiBind(BG_BIND_RIT_LBL),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jLabel = NuiHeight(jLabel, GetNuiScaleDimension(oLeader, 26.0));

    json jParti = NuiLabel(NuiBind(BG_BIND_RIT_PARTI),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jParti = NuiHeight(jParti, GetNuiScaleDimension(oLeader, 22.0));

    json jStopBtn = NuiButton(JsonString("Przerwij rytuał"));
    jStopBtn = NuiId(jStopBtn, BG_BTN_RITUAL_STOP);
    jStopBtn = NuiHeight(jStopBtn, fBtnH);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jProgBar);
    jCol = JsonArrayInsert(jCol, jLabel);
    jCol = JsonArrayInsert(jCol, jParti);
    jCol = JsonArrayInsert(jCol, NuiRow(JsonArrayInsert(JsonArrayInsert(JsonArray(), NuiSpacer()), jStopBtn)));

    json jWin = NuiWindow(NuiCol(jCol),
        JsonString("Rytuał Oczyszczenia"),
        NuiRect(fX, fY, fW, fH),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(FALSE),
        JsonBool(TRUE),  JsonBool(FALSE));

    nToken = NuiCreate(oLeader, jWin, BG_WIN_RITUAL, BG_EV_SCRIPT);
    NuiSetBind(oLeader, nToken, BG_BIND_RIT_PROG, JsonFloat(0.0));
    NuiSetBind(oLeader, nToken, BG_BIND_RIT_LBL,  JsonString("Odprawianie rytuału..."));
    NuiSetBind(oLeader, nToken, BG_BIND_RIT_PARTI, JsonString("Uczestnicy: 1"));

    string sMsg = "[Spustoszenie] " + GetName(oLeader) + " rozpoczął rytuał oczyszczenia!";
    object oPC = GetFirstPC();
    while(GetIsObjectValid(oPC))
    {
        if(GetArea(oPC) == GetArea(oLeader))
            SendMessageToPC(oPC, sMsg);
        oPC = GetNextPC();
    }

    DelayCommand(BG_RITUAL_TICK_T, BG_RitualTick(sAreaTag, BG_RITUAL_TICKS - 1, oLeader));
}

void BG_EndRitual(object oLeader, string sAreaTag, int bSuccess)
{
    SetLocalInt(oLeader, BG_LVAR_IN_RITUAL, 0);
    int nToken = NuiFindWindow(oLeader, BG_WIN_RITUAL);
    if(nToken != 0) NuiDestroy(oLeader, nToken);

    if(bSuccess)
    {
        int nDesolation = BG_GetDesecration(sAreaTag);
        int nRemoved    = nDesolation / 2;
        if(nRemoved < 10) nRemoved = 10;
        BG_ApplyPurification(sAreaTag, nRemoved);

        string sFlavor;
        int nAfter = BG_GetDesecration(sAreaTag);
        if(nAfter <= 0)
            sFlavor = "Swiatlo powraca. Ziemia jest oczyszczona.";
        else
            sFlavor = "Skaze poblednialy, lecz mroczne piatno nie zniklo calkowicie.";

        object oPC = GetFirstPC();
        while(GetIsObjectValid(oPC))
        {
            if(GetArea(oPC) == GetAreaByTag(sAreaTag))
            {
                SendMessageToPC(oPC, "[Spustoszenie] " + sFlavor);
                FloatingTextStringOnCreature(sFlavor, oPC, FALSE);
            }
            oPC = GetNextPC();
        }
    }
    else
    {
        SendMessageToPC(oLeader, "[Spustoszenie] Rytuał przerwany. Mrok pozostaje.");
    }
}

void BG_RitualTick(string sAreaTag, int nTicksLeft, object oLeader)
{
    if(!GetIsObjectValid(oLeader)) return;
    if(!GetLocalInt(oLeader, BG_LVAR_IN_RITUAL)) return;
    if(GetLocalString(oLeader, BG_LVAR_RITUAL_TAG) != sAreaTag) return;

    // Count participants (PCs in same area who are "joining" – simplified: any PC in area counts)
    int nParti = 0;
    object oPC = GetFirstPC();
    while(GetIsObjectValid(oPC))
    {
        if(GetArea(oPC) == GetArea(oLeader))
            nParti++;
        oPC = GetNextPC();
    }
    if(nParti < 1) nParti = 1;

    // Apply partial purification each tick (early ticks show progress)
    int nTickPurify = nParti * BG_PURIFY_PER_TICK;
    if(nTickPurify > BG_PURIFY_MAX_TICK) nTickPurify = BG_PURIFY_MAX_TICK;
    BG_ApplyPurification(sAreaTag, nTickPurify / BG_RITUAL_TICKS);

    // Update ritual UI
    int nToken = NuiFindWindow(oLeader, BG_WIN_RITUAL);
    int nTotal = BG_RITUAL_TICKS;
    int nDone  = nTotal - nTicksLeft;
    float fProg = IntToFloat(nDone) / IntToFloat(nTotal);

    if(nToken != 0)
    {
        NuiSetBind(oLeader, nToken, BG_BIND_RIT_PROG,  JsonFloat(fProg));
        NuiSetBind(oLeader, nToken, BG_BIND_RIT_PARTI, JsonString("Uczestnicy: " + IntToString(nParti)));
        string sTickLbl = "Odprawianie rytualu... (" + IntToString(nDone * 10) + "/" + IntToString(nTotal * 10) + "s)";
        NuiSetBind(oLeader, nToken, BG_BIND_RIT_LBL, JsonString(sTickLbl));
    }

    if(nTicksLeft <= 0)
    {
        BG_EndRitual(oLeader, sAreaTag, TRUE);
        return;
    }

    DelayCommand(BG_RITUAL_TICK_T, BG_RitualTick(sAreaTag, nTicksLeft - 1, oLeader));
}

// ----------------------------------------------------------------
// Atlas UI
// ----------------------------------------------------------------

json BG_BuildAtlasWindow(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, 30.0);
    float fRowH  = GetNuiScaleDimension(oPC, 26.0);
    float fListH = GetNuiScaleDimension(oPC, 240.0);
    float fInfoH = GetNuiScaleDimension(oPC, 150.0);

    // Site name column
    json jNameLbl = NuiLabel(NuiBind(BG_BIND_SITE_NAME),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jNameLbl = NuiStyleForegroundColor(jNameLbl, NuiBind(BG_BIND_SITE_COLOR));

    // Tier column
    json jTierLbl = NuiLabel(NuiBind(BG_BIND_SITE_TIER),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jTierLbl = NuiWidth(jTierLbl, GetNuiScaleDimension(oPC, 32.0));
    jTierLbl = NuiStyleForegroundColor(jTierLbl, NuiBind(BG_BIND_SITE_COLOR));

    // Level column
    json jLevelLbl = NuiLabel(NuiBind(BG_BIND_SITE_LEVEL),
        JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jLevelLbl = NuiWidth(jLevelLbl, GetNuiScaleDimension(oPC, 50.0));
    jLevelLbl = NuiStyleForegroundColor(jLevelLbl, NuiBind(BG_BIND_SITE_COLOR));

    json jCellRow = JsonArray();
    jCellRow = JsonArrayInsert(jCellRow, jNameLbl);
    jCellRow = JsonArrayInsert(jCellRow, jTierLbl);
    jCellRow = JsonArrayInsert(jCellRow, jLevelLbl);

    json jCell = NuiGroup(NuiRow(jCellRow), TRUE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, BG_BTN_ROW);
    jCell = NuiEncouraged(jCell, NuiBind(BG_BIND_SITE_ENC));

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind("bg_rowcount"), fRowH);
    jList = NuiHeight(jList, fListH);

    // Info panel
    json jInfoTxt = NuiGroup(NuiText(NuiBind(BG_BIND_INFO_TXT), FALSE), TRUE, NUI_SCROLLBARS_NONE);
    jInfoTxt = NuiHeight(jInfoTxt, fInfoH);

    // Status line
    json jStatusLbl = NuiLabel(NuiBind(BG_BIND_STATUS_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jStatusLbl = NuiHeight(jStatusLbl, GetNuiScaleDimension(oPC, 22.0));

    // Bottom bar: Purify + Close
    json jPurifyBtn = NuiButton(NuiBind(BG_BIND_PURIFY_LBL));
    jPurifyBtn = NuiId(jPurifyBtn, BG_BTN_PURIFY);
    jPurifyBtn = NuiEnabled(jPurifyBtn, NuiBind(BG_BIND_PURIFY_ENA));
    jPurifyBtn = NuiWidth(jPurifyBtn, GetNuiScaleDimension(oPC, 240.0));
    jPurifyBtn = NuiHeight(jPurifyBtn, fBtnH);

    json jCloseBtn = NuiButton(JsonString("Zamknij"));
    jCloseBtn = NuiId(jCloseBtn, BG_BTN_CLOSE);
    jCloseBtn = NuiWidth(jCloseBtn, GetNuiScaleDimension(oPC, 80.0));
    jCloseBtn = NuiHeight(jCloseBtn, fBtnH);

    json jBotRow = JsonArray();
    jBotRow = JsonArrayInsert(jBotRow, jPurifyBtn);
    jBotRow = JsonArrayInsert(jBotRow, NuiSpacer());
    jBotRow = JsonArrayInsert(jBotRow, jCloseBtn);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jList);
    jCol = JsonArrayInsert(jCol, jInfoTxt);
    jCol = JsonArrayInsert(jCol, jStatusLbl);
    jCol = JsonArrayInsert(jCol, NuiRow(jBotRow));

    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    float fContentW = GetNuiScaleDimension(oPC, 680.0);
    json jMainRow = JsonArray();
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    jMainRow = JsonArrayInsert(jMainRow, NuiWidth(NuiCol(jCol), fContentW));
    jMainRow = JsonArrayInsert(jMainRow, jSide);

    return NuiRow(jMainRow);
}

void BG_FeedAtlas(object oPC, int nToken)
{
    json jSites  = BG_GetAllSites();
    int  nCount  = JsonGetLength(jSites);

    json jNames   = JsonArray();
    json jTiers   = JsonArray();
    json jLevels  = JsonArray();
    json jColors  = JsonArray();
    json jEncs    = JsonArray();

    string sSelTag = GetLocalString(oPC, BG_LVAR_SEL_TAG);
    int i;
    for(i = 0; i < nCount; i++)
    {
        json jRow    = JsonArrayGet(jSites, i);
        string sTag  = JsonGetString(JsonObjectGet(jRow, "tag"));
        string sName = JsonGetString(JsonObjectGet(jRow, "name"));
        int nDes     = JsonGetInt   (JsonObjectGet(jRow, "desolation"));
        int nTier    = BG_GetTier(nDes);

        jNames  = JsonArrayInsert(jNames,  JsonString(sName));
        jTiers  = JsonArrayInsert(jTiers,  JsonString(IntToString(nTier)));
        jLevels = JsonArrayInsert(jLevels, JsonString(IntToString(nDes) + "%"));
        jColors = JsonArrayInsert(jColors, BG_TierColor(nTier));
        jEncs   = JsonArrayInsert(jEncs,   JsonBool(sTag == sSelTag));
    }

    NuiSetBind(oPC, nToken, BG_BIND_SITE_NAME,  jNames);
    NuiSetBind(oPC, nToken, BG_BIND_SITE_TIER,  jTiers);
    NuiSetBind(oPC, nToken, BG_BIND_SITE_LEVEL, jLevels);
    NuiSetBind(oPC, nToken, BG_BIND_SITE_COLOR, jColors);
    NuiSetBind(oPC, nToken, BG_BIND_SITE_ENC,   jEncs);
    NuiSetBind(oPC, nToken, "bg_rowcount",       JsonInt(nCount));

    // Current area status line
    object oArea   = GetArea(oPC);
    string sCurTag = GetTag(oArea);
    int nCurDes    = BG_GetDesecration(sCurTag);
    int nCurTier   = BG_GetTier(nCurDes);
    string sStatus = "Obecny obszar: " + GetName(oArea) + " — " + BG_TierLabel(nCurTier);
    NuiSetBind(oPC, nToken, BG_BIND_STATUS_LBL, JsonString(sStatus));

    // Can purify current area?
    int bCanPurify = (nCurTier > 0 && !GetLocalInt(oPC, BG_LVAR_IN_RITUAL));
    string sPurifyLbl = bCanPurify
        ? "Odpraw rytuał oczyszczenia (" + GetName(oArea) + ")"
        : (nCurTier <= 0 ? "Brak skazy w obecnym obszarze" : "Rytuał trwa...");
    NuiSetBind(oPC, nToken, BG_BIND_PURIFY_LBL, JsonString(sPurifyLbl));
    NuiSetBind(oPC, nToken, BG_BIND_PURIFY_ENA, JsonBool(bCanPurify));

    // Info for selected site
    if(sSelTag != "")
    {
        json jSite = BG_GetSite(sSelTag);
        if(JsonGetType(jSite) != JSON_TYPE_NULL)
        {
            int nDes      = JsonGetInt   (JsonObjectGet(jSite, "desolation"));
            int nTier     = BG_GetTier(nDes);
            string sName  = JsonGetString(JsonObjectGet(jSite, "name"));
            string sDesc  = JsonGetString(JsonObjectGet(jSite, "last_desc"));
            int nEvent    = JsonGetInt   (JsonObjectGet(jSite, "last_event"));
            int nPurified = JsonGetInt   (JsonObjectGet(jSite, "purified"));
            string sDate  = BG_FormatDate(nEvent);

            string sInfo =
                sName + "\n" +
                "Skaza: " + IntToString(nDes) + "% — " + BG_TierLabel(nTier) + "\n\n" +
                "Ostatnie zdarzenie: " + sDate + "\n" +
                sDesc + "\n\n" +
                "Rytualy oczyszczenia: " + IntToString(nPurified) + "\n\n" +
                BG_GetTierFlavor(nTier);
            NuiSetBind(oPC, nToken, BG_BIND_INFO_TXT, JsonString(sInfo));
        }
    }
    else
    {
        NuiSetBind(oPC, nToken, BG_BIND_INFO_TXT,
            JsonString("Wybierz lokacje z listy, aby zobaczyc szczegoly.\n\nKlasyfikacja tier:\n"
                "[ 0] 0-19%  Nieskaz˙one — brak efektow\n"
                "[ I] 20-39% Mroczne Przeblyski — kary do percepcji\n"
                "[ II] 40-59% Krecaca Zgroza — kary do woli\n"
                "[III] 60-79% Gleboka Profanacja — kary do wszystkich obronnosci\n"
                "[ IV] 80-99% Pieklo Na Ziemi — utrata Kondycji, slabosci\n"
                "[ V]  100%  Przekleta Na Wieki — szansa na klatwe per tick"));
    }
}

string BG_GetTierFlavor(int nTier)
{
    switch(nTier)
    {
        case 0: return "To miejsce jest czyste.";
        case 1: return "Pieczen krwi pulsuje slabiutko... Czujesz niepokojacy dotyk mroku.";
        case 2: return "Mrok wita cie jak stary przyjaciel. Twoje zmysly deformuja sie.";
        case 3: return "Ziemia szepcze imiona zmarlych. Kazdy krok pozostawia lady bolu.";
        case 4: return "Powietrze smakuje jad. Zywi nie nalezy do tego miejsca.";
        case 5: return "Ten grunt jest stracony. Przezycie to jedyne, co mozesz osiagnac.";
    }
    return "";
}

void BG_OpenAtlas(object oPC)
{
    int nToken = NuiFindWindow(oPC, BG_WINDOW_ATLAS);
    if(nToken != 0)
    {
        BG_FeedAtlas(oPC, nToken);
        return;
    }

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - GetNuiScaleDimension(oPC, BG_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - GetNuiScaleDimension(oPC, BG_H)) / 2.0;
    json jGeom = NuiRect(fCX, fCY, GetNuiScaleDimension(oPC, BG_W), GetNuiScaleDimension(oPC, BG_H));

    json jWin = NuiWindow(
        BG_BuildAtlasWindow(oPC),
        JsonString("Atlas Skaz"),
        NuiBind(BG_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE));

    nToken = NuiCreate(oPC, jWin, BG_WINDOW_ATLAS, BG_EV_SCRIPT);
    NuiSetBind(oPC, nToken, BG_WIN_GEOM, jGeom);

    DeleteLocalString(oPC, BG_LVAR_SEL_TAG);
    BG_FeedAtlas(oPC, nToken);
}

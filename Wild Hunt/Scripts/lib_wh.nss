// lib_wh.nss — Wild Hunt: core logic and NUI
#include "lib_wh_def"

// ----------------------------------------------------------------
// Phase helpers
// ----------------------------------------------------------------

int WHGetPhase()
{
    return GetCampaignInt(WH_CAMPAIGN, WH_CVAR_PHASE);
}

void WHSetPhase(int nPhase)
{
    SetCampaignInt(WH_CAMPAIGN, WH_CVAR_PHASE,   nPhase);
    SetCampaignInt(WH_CAMPAIGN, WH_CVAR_PHASE_T, GetCampaignInt(WH_CAMPAIGN, WH_CVAR_TICK));
}

int WHGetTick()
{
    return GetCampaignInt(WH_CAMPAIGN, WH_CVAR_TICK);
}

void WHIncrementTick()
{
    int n = GetCampaignInt(WH_CAMPAIGN, WH_CVAR_TICK);
    SetCampaignInt(WH_CAMPAIGN, WH_CVAR_TICK, n + 1);
}

// Returns seconds remaining in current phase, or 0 if dormant.
int WHGetPhaseRemainingTicks()
{
    int nPhase = WHGetPhase();
    if(nPhase == WH_PHASE_DORMANT) return 0;

    int nDuration;
    switch(nPhase)
    {
        case WH_PHASE_APPROACH: nDuration = WH_TICKS_APPROACH; break;
        case WH_PHASE_ACTIVE:   nDuration = WH_TICKS_ACTIVE;   break;
        case WH_PHASE_PEAK:     nDuration = WH_TICKS_PEAK;     break;
        case WH_PHASE_WANING:   nDuration = WH_TICKS_WANING;   break;
        default:                return 0;
    }
    int nElapsed = WHGetTick() - GetCampaignInt(WH_CAMPAIGN, WH_CVAR_PHASE_T);
    int nLeft    = nDuration - nElapsed;
    return (nLeft < 0 ? 0 : nLeft);
}

string WHPhaseName(int nPhase)
{
    switch(nPhase)
    {
        case WH_PHASE_DORMANT:  return "Spokój";
        case WH_PHASE_APPROACH: return "ZBLIŻAJĄCY SIĘ";
        case WH_PHASE_ACTIVE:   return "GON TRWA";
        case WH_PHASE_PEAK:     return "KULMINACJA";
        case WH_PHASE_WANING:   return "ODWRÓT";
    }
    return "Nieznany";
}

string WHPhaseFlavor(int nPhase)
{
    switch(nPhase)
    {
        case WH_PHASE_DORMANT:
            return "Las milczy. Lecz cisza przed burzą kłamie.";
        case WH_PHASE_APPROACH:
            return "Rytm kopyt rozbrzmiewa w głębi puszczy. Oni nadchodzą.";
        case WH_PHASE_ACTIVE:
            return "Widmowi Myśliwi przemierzają obszar. Skryj się lub biegnij.";
        case WH_PHASE_PEAK:
            return "Łowczy Mistrz prowadzi Gon. Żadna kryjówka nie jest bezpieczna.";
        case WH_PHASE_WANING:
            return "Rytm przycichł. Gon dobiega końca. Chwila oddechu.";
    }
    return "";
}

json WHPhaseColor(int nPhase)
{
    switch(nPhase)
    {
        case WH_PHASE_DORMANT:  return NuiColor(140, 200, 140);  // pale green
        case WH_PHASE_APPROACH: return NuiColor(220, 180,  60);  // amber
        case WH_PHASE_ACTIVE:   return NuiColor(220,  90,  40);  // orange
        case WH_PHASE_PEAK:     return NuiColor(210,  40,  40);  // deep red
        case WH_PHASE_WANING:   return NuiColor(170, 170, 230);  // pale violet
    }
    return NuiColor(200, 200, 200);
}

json WHScentColor(int nScent)
{
    if(nScent < WH_SCENT_WARN)   return NuiColor(140, 200, 140); // green
    if(nScent < WH_SCENT_CHASE)  return NuiColor(220, 190,  50); // yellow
    if(nScent < 90)               return NuiColor(220,  90,  40); // orange
    return NuiColor(210, 40, 40);                                  // red
}

// Convert remaining ticks to "MM:SS" string.
string WHFormatTicks(int nTicks)
{
    int nSec  = nTicks * 6;
    int nMins = nSec / 60;
    int nSecs = nSec % 60;
    string sMins = IntToString(nMins);
    string sSecs = IntToString(nSecs);
    if(GetStringLength(sSecs) < 2) sSecs = "0" + sSecs;
    return sMins + ":" + sSecs;
}

// ----------------------------------------------------------------
// Scent management
// ----------------------------------------------------------------

int WHGetScent(object oPC)
{
    return GetLocalInt(oPC, WH_LVAR_SCENT);
}

void WHSetScent(object oPC, int nScent)
{
    if(nScent < 0)             nScent = 0;
    if(nScent > WH_SCENT_MAX)  nScent = WH_SCENT_MAX;
    SetLocalInt(oPC, WH_LVAR_SCENT, nScent);
}

// Returns TRUE if oPC is within WH_SANCTUARY_RANGE of a sanctuary object.
int WHNearSanctuary(object oPC, string sTag)
{
    object oSanc = GetNearestObjectByTag(sTag, oPC, 1);
    if(!GetIsObjectValid(oSanc)) return FALSE;
    return (GetDistanceToObject(oSanc) <= WH_SANCTUARY_RANGE);
}

void WHTickScent(object oPC)
{
    if(!GetIsObjectValid(oPC)) return;

    int nScent = WHGetScent(oPC);
    int nDelta;

    if(WHNearSanctuary(oPC, WH_TAG_HOLY))
        nDelta = WH_SCENT_D_HOLY;
    else if(WHNearSanctuary(oPC, WH_TAG_WATER))
        nDelta = WH_SCENT_D_WATER;
    else if(GetIsInCombat(oPC))
        nDelta = WH_SCENT_D_COMBAT;
    else
        nDelta = WH_SCENT_D_IDLE;

    // Peak phase intensifies the hunt — scent accumulates faster.
    if(WHGetPhase() == WH_PHASE_PEAK && nDelta > 0)
        nDelta = nDelta * 2;

    WHSetScent(oPC, nScent + nDelta);
}

// Called externally from OnSpellCast to increase scent when a spell is cast.
void WHOnSpellCast(object oPC)
{
    if(!GetIsObjectValid(oPC)) return;
    int nPhase = WHGetPhase();
    if(nPhase == WH_PHASE_DORMANT || nPhase == WH_PHASE_WANING) return;
    WHSetScent(oPC, WHGetScent(oPC) + 6);
}

// ----------------------------------------------------------------
// Catch mechanics
// ----------------------------------------------------------------

void WHCatchPlayer(object oPC)
{
    if(!GetIsObjectValid(oPC)) return;
    if(GetLocalInt(oPC, WH_LVAR_MARKED)) return; // already caught this hunt

    SetLocalInt(oPC, WH_LVAR_MARKED, 1);
    WHSqlRecordCaught(oPC);

    // HP drain (not lethal)
    int nMaxHP = GetMaxHitPoints(oPC);
    int nDrain = nMaxHP * WH_CATCH_HP_PCT / 100;
    int nCurHP = GetCurrentHitPoints(oPC);
    if(nCurHP - nDrain < 1) nDrain = nCurHP - 1;
    if(nDrain > 0)
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(nDrain, DAMAGE_TYPE_MAGICAL), oPC);

    // Curse debuff
    effect eCurse = EffectCurse(
        WH_CATCH_CURSE_STR,  // STR
        WH_CATCH_CURSE_DEX,  // DEX
        0, 0, 0, 0);
    effect eVis = EffectVisualEffect(VFX_DUR_GHOST_TRANS);
    effect eLink = EffectLinkEffects(eCurse, eVis);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eLink, oPC, WH_CATCH_CURSE_DUR);

    // Displace the PC to a random Hunt waypoint if any exist
    object oWP = GetWaypointByTag(WH_TAG_WAYPOINT);
    if(GetIsObjectValid(oWP))
        AssignCommand(oPC, JumpToObject(oWP));

    // Atmospheric feedback
    FloatingTextStringOnCreature(
        "Dziki Gon porywa cię w mrok...",
        oPC, FALSE);
    SendMessageToPC(oPC,
        "[Dziki Gon] Myśliwi dopadli cię! Zostałeś schwytany przez Gon. "
        "Niesiesz teraz jego przekleństwo.");
}

// ----------------------------------------------------------------
// Hunt lifecycle
// ----------------------------------------------------------------

void WHBeginHunt()
{
    int nNum = GetCampaignInt(WH_CAMPAIGN, WH_CVAR_HUNT_N) + 1;
    SetCampaignInt(WH_CAMPAIGN, WH_CVAR_HUNT_N, nNum);

    WHSetPhase(WH_PHASE_APPROACH);

    // Reset scent for all online PCs
    object oPC = GetFirstPC();
    while(GetIsObjectValid(oPC))
    {
        WHSetScent(oPC, 0);
        DeleteLocalInt(oPC, WH_LVAR_MARKED);
        oPC = GetNextPC();
    }

    // Announce
    SendMessageToAllDMs("[Dziki Gon] Gon #" + IntToString(nNum) + " się zbliża.");
    oPC = GetFirstPC();
    while(GetIsObjectValid(oPC))
    {
        FloatingTextStringOnCreature(
            "Gdzieś w ciemności rozbrzmiewa ryk rogów. Dziki Gon się zbliża!",
            oPC, FALSE);
        SendMessageToPC(oPC,
            "[Dziki Gon] Uwaga! Dziki Gon nadciąga. Schowaj się w świętym miejscu "
            "lub przy bieżącej wodzie, nim Myśliwi znajdą twój ślad.");
        WHOpenWindow(oPC);
        oPC = GetNextPC();
    }
}

void WHEndHunt()
{
    // Award trophies to PCs who survived (online and not marked)
    object oPC = GetFirstPC();
    while(GetIsObjectValid(oPC))
    {
        if(!GetLocalInt(oPC, WH_LVAR_MARKED))
        {
            WHSqlAwardTrophy(oPC);
            SetLocalInt(oPC, WH_LVAR_TROPHY_C, WHSqlGetTrophies(oPC));
            SendMessageToPC(oPC,
                "[Dziki Gon] Przeżyłeś Gon! Otrzymujesz Trofeum Łowieckie. "
                "Łącznie: " + IntToString(GetLocalInt(oPC, WH_LVAR_TROPHY_C)) + ".");
            FloatingTextStringOnCreature(
                "Przeżyłeś Dziki Gon!", oPC, FALSE);
        }
        else
        {
            SendMessageToPC(oPC,
                "[Dziki Gon] Gon dobiegł końca. Zostałeś schwytany tym razem.");
        }

        WHSetScent(oPC, 0);
        DeleteLocalInt(oPC, WH_LVAR_MARKED);
        oPC = GetNextPC();
    }

    WHSetPhase(WH_PHASE_DORMANT);

    // Schedule next auto-trigger
    int nNextTick = WHGetTick() + WH_AUTO_TICKS;
    SetCampaignInt(WH_CAMPAIGN, WH_CVAR_NEXT_T, nNextTick);

    // Announce
    oPC = GetFirstPC();
    while(GetIsObjectValid(oPC))
    {
        FloatingTextStringOnCreature(
            "Dziki Gon odszedł w mrok...",
            oPC, FALSE);
        // Refresh UI to show dormant state
        int nToken = NuiFindWindow(oPC, WH_WINDOW);
        if(nToken != 0) WHFeedWindow(oPC, nToken);
        oPC = GetNextPC();
    }
}

// Called each module heartbeat. Returns TRUE if phase was advanced.
void WHAdvancePhaseIfDue()
{
    int nPhase = WHGetPhase();
    if(nPhase == WH_PHASE_DORMANT) return;

    int nRemaining = WHGetPhaseRemainingTicks();
    if(nRemaining > 0) return;

    // Time to advance
    switch(nPhase)
    {
        case WH_PHASE_APPROACH:
            WHSetPhase(WH_PHASE_ACTIVE);
            {
                object oPC = GetFirstPC();
                while(GetIsObjectValid(oPC))
                {
                    FloatingTextStringOnCreature(
                        "Dziki Gon jest tutaj! Myśliwi tropią ofiary!",
                        oPC, FALSE);
                    oPC = GetNextPC();
                }
            }
            break;

        case WH_PHASE_ACTIVE:
            WHSetPhase(WH_PHASE_PEAK);
            {
                object oPC = GetFirstPC();
                while(GetIsObjectValid(oPC))
                {
                    FloatingTextStringOnCreature(
                        "Łowczy Mistrz wkracza do boju!",
                        oPC, FALSE);
                    oPC = GetNextPC();
                }
            }
            break;

        case WH_PHASE_PEAK:
            WHSetPhase(WH_PHASE_WANING);
            {
                object oPC = GetFirstPC();
                while(GetIsObjectValid(oPC))
                {
                    FloatingTextStringOnCreature(
                        "Gon słabnie... Myśliwi się cofają.",
                        oPC, FALSE);
                    oPC = GetNextPC();
                }
            }
            break;

        case WH_PHASE_WANING:
            WHEndHunt();
            break;
    }
}

// Called every heartbeat for a single PC during an active hunt.
void WHTickPC(object oPC)
{
    if(!GetIsObjectValid(oPC)) return;
    if(GetLocalInt(oPC, WH_LVAR_MARKED)) return; // already caught, skip scent logic

    WHTickScent(oPC);

    int nScent = WHGetScent(oPC);
    int nPhase = WHGetPhase();

    // Warn on crossing WARN threshold
    if(nScent >= WH_SCENT_WARN && nScent < WH_SCENT_WARN + WH_SCENT_D_IDLE + WH_SCENT_D_COMBAT)
    {
        SendMessageToPC(oPC,
            "[Dziki Gon] Czujesz, że coś cię tropie. Szukaj schronienia!");
    }

    // Catch check when scent hits max (and hunt is not waning)
    if(nScent >= WH_SCENT_MAX && nPhase != WH_PHASE_WANING)
    {
        WHCatchPlayer(oPC);
    }
}

// Master heartbeat function — call this from your module's OnHeartbeat.
void WHTickHunt()
{
    WHIncrementTick();

    int nPhase = WHGetPhase();

    // Auto-trigger check
    if(nPhase == WH_PHASE_DORMANT)
    {
        int nNextT = GetCampaignInt(WH_CAMPAIGN, WH_CVAR_NEXT_T);
        int nTick  = WHGetTick();
        if(nNextT > 0 && nTick >= nNextT)
            WHBeginHunt();
        return;
    }

    WHAdvancePhaseIfDue();

    // Tick each online PC
    object oPC = GetFirstPC();
    while(GetIsObjectValid(oPC))
    {
        WHTickPC(oPC);
        oPC = GetNextPC();
    }

    // Refresh all open windows (every 5 ticks to avoid spam)
    if(WHGetTick() % 5 == 0)
    {
        oPC = GetFirstPC();
        while(GetIsObjectValid(oPC))
        {
            int nToken = NuiFindWindow(oPC, WH_WINDOW);
            if(nToken != 0) WHFeedWindow(oPC, nToken);
            oPC = GetNextPC();
        }
    }
}

// ----------------------------------------------------------------
// NUI — window builder
// ----------------------------------------------------------------

json WHBuildWindow(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, 28.0);
    float fLblH  = GetNuiScaleDimension(oPC, 24.0);
    float fBigH  = GetNuiScaleDimension(oPC, 32.0);
    float fLblW  = GetNuiScaleDimension(oPC, 110.0);

    // --- Phase header row ---
    json jPhaseLbl = NuiLabel(NuiBind(WH_BIND_PHASE_LBL),
                              JsonInt(NUI_HALIGN_CENTER),
                              JsonInt(NUI_VALIGN_MIDDLE));
    jPhaseLbl = NuiStyleForegroundColor(jPhaseLbl, NuiBind(WH_BIND_PHASE_CLR));
    jPhaseLbl = NuiHeight(jPhaseLbl, fBigH);

    json jHeaderRow = JsonArray();
    jHeaderRow = JsonArrayInsert(jHeaderRow, jPhaseLbl);

    // --- Flavor text ---
    json jFlavor = NuiLabel(NuiBind(WH_BIND_FLAVOR),
                            JsonInt(NUI_HALIGN_CENTER),
                            JsonInt(NUI_VALIGN_MIDDLE));
    jFlavor = NuiHeight(jFlavor, fLblH);

    // --- Scent row ---
    json jScentKey = NuiLabel(JsonString("Zapach:"),
                              JsonInt(NUI_HALIGN_RIGHT),
                              JsonInt(NUI_VALIGN_MIDDLE));
    jScentKey = NuiWidth(jScentKey, fLblW);
    jScentKey = NuiHeight(jScentKey, fLblH);

    json jScentVal = NuiLabel(NuiBind(WH_BIND_SCENT_LBL),
                              JsonInt(NUI_HALIGN_LEFT),
                              JsonInt(NUI_VALIGN_MIDDLE));
    jScentVal = NuiStyleForegroundColor(jScentVal, NuiBind(WH_BIND_SCENT_CLR));
    jScentVal = NuiHeight(jScentVal, fLblH);

    json jScentRow = JsonArray();
    jScentRow = JsonArrayInsert(jScentRow, jScentKey);
    jScentRow = JsonArrayInsert(jScentRow, jScentVal);

    // --- Timer row ---
    json jTimerKey = NuiLabel(JsonString("Czas fazy:"),
                              JsonInt(NUI_HALIGN_RIGHT),
                              JsonInt(NUI_VALIGN_MIDDLE));
    jTimerKey = NuiWidth(jTimerKey, fLblW);
    jTimerKey = NuiHeight(jTimerKey, fLblH);

    json jTimerVal = NuiLabel(NuiBind(WH_BIND_TIMER_LBL),
                              JsonInt(NUI_HALIGN_LEFT),
                              JsonInt(NUI_VALIGN_MIDDLE));
    jTimerVal = NuiHeight(jTimerVal, fLblH);

    json jTimerRow = JsonArray();
    jTimerRow = JsonArrayInsert(jTimerRow, jTimerKey);
    jTimerRow = JsonArrayInsert(jTimerRow, jTimerVal);

    // --- Refuge row ---
    json jRefugeKey = NuiLabel(JsonString("Schronienie:"),
                               JsonInt(NUI_HALIGN_RIGHT),
                               JsonInt(NUI_VALIGN_MIDDLE));
    jRefugeKey = NuiWidth(jRefugeKey, fLblW);
    jRefugeKey = NuiHeight(jRefugeKey, fLblH);

    json jRefugeVal = NuiLabel(NuiBind(WH_BIND_REFUGE),
                               JsonInt(NUI_HALIGN_LEFT),
                               JsonInt(NUI_VALIGN_MIDDLE));
    jRefugeVal = NuiHeight(jRefugeVal, fLblH);

    json jRefugeRow = JsonArray();
    jRefugeRow = JsonArrayInsert(jRefugeRow, jRefugeKey);
    jRefugeRow = JsonArrayInsert(jRefugeRow, jRefugeVal);

    // --- Trophy row ---
    json jTrophyKey = NuiLabel(JsonString("Trofea:"),
                               JsonInt(NUI_HALIGN_RIGHT),
                               JsonInt(NUI_VALIGN_MIDDLE));
    jTrophyKey = NuiWidth(jTrophyKey, fLblW);
    jTrophyKey = NuiHeight(jTrophyKey, fLblH);

    json jTrophyVal = NuiLabel(NuiBind(WH_BIND_TROPHY),
                               JsonInt(NUI_HALIGN_LEFT),
                               JsonInt(NUI_VALIGN_MIDDLE));
    jTrophyVal = NuiHeight(jTrophyVal, fLblH);

    json jTrophyRow = JsonArray();
    jTrophyRow = JsonArrayInsert(jTrophyRow, jTrophyKey);
    jTrophyRow = JsonArrayInsert(jTrophyRow, jTrophyVal);

    // --- Status row (marked/safe) ---
    json jStatusLbl = NuiLabel(NuiBind(WH_BIND_STATUS),
                               JsonInt(NUI_HALIGN_CENTER),
                               JsonInt(NUI_VALIGN_MIDDLE));
    jStatusLbl = NuiStyleForegroundColor(jStatusLbl, NuiBind(WH_BIND_STATUS_CLR));
    jStatusLbl = NuiHeight(jStatusLbl, fLblH);

    // --- Close button row ---
    json jClose = NuiButton(JsonString("Zamknij"));
    jClose = NuiId(jClose, WH_BTN_CLOSE);
    jClose = NuiWidth(jClose, GetNuiScaleDimension(oPC, 100.0));
    jClose = NuiHeight(jClose, fBtnH);

    json jBotRow = JsonArray();
    jBotRow = JsonArrayInsert(jBotRow, NuiSpacer());
    jBotRow = JsonArrayInsert(jBotRow, jClose);

    // --- Assemble column ---
    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiRow(jHeaderRow));
    jCol = JsonArrayInsert(jCol, jFlavor);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 8.0));
    jCol = JsonArrayInsert(jCol, NuiRow(jScentRow));
    jCol = JsonArrayInsert(jCol, NuiRow(jTimerRow));
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 8.0));
    jCol = JsonArrayInsert(jCol, NuiRow(jRefugeRow));
    jCol = JsonArrayInsert(jCol, NuiRow(jTrophyRow));
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 8.0));
    jCol = JsonArrayInsert(jCol, jStatusLbl);
    jCol = JsonArrayInsert(jCol, NuiRow(jBotRow));

    // Center with side spacers
    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    float fContentW = GetNuiScaleDimension(oPC, 390.0);
    json jMainRow = JsonArray();
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    jMainRow = JsonArrayInsert(jMainRow, NuiWidth(NuiCol(jCol), fContentW));
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    return NuiRow(jMainRow);
}

// ----------------------------------------------------------------
// NUI — data feed
// ----------------------------------------------------------------

void WHFeedWindow(object oPC, int nToken)
{
    int nPhase  = WHGetPhase();
    int nScent  = WHGetScent(oPC);
    int nMarked = GetLocalInt(oPC, WH_LVAR_MARKED);
    int nLeft   = WHGetPhaseRemainingTicks();

    // Phase label + color + flavor
    NuiSetBind(oPC, nToken, WH_BIND_PHASE_LBL, JsonString(WHPhaseName(nPhase)));
    NuiSetBind(oPC, nToken, WH_BIND_PHASE_CLR, WHPhaseColor(nPhase));
    NuiSetBind(oPC, nToken, WH_BIND_FLAVOR,    JsonString(WHPhaseFlavor(nPhase)));

    // Scent display
    string sScentTxt;
    if(nPhase == WH_PHASE_DORMANT)
        sScentTxt = "nieaktywny";
    else
        sScentTxt = IntToString(nScent) + " / " + IntToString(WH_SCENT_MAX);
    NuiSetBind(oPC, nToken, WH_BIND_SCENT_LBL, JsonString(sScentTxt));
    NuiSetBind(oPC, nToken, WH_BIND_SCENT_CLR,
               (nPhase == WH_PHASE_DORMANT) ? NuiColor(160,160,160) : WHScentColor(nScent));

    // Timer
    string sTimer;
    if(nPhase == WH_PHASE_DORMANT)
    {
        int nNextT = GetCampaignInt(WH_CAMPAIGN, WH_CVAR_NEXT_T);
        int nUntil = nNextT - WHGetTick();
        if(nUntil > 0)
            sTimer = "Nastepny gon za: " + WHFormatTicks(nUntil);
        else
            sTimer = "Spokój";
    }
    else
        sTimer = WHFormatTicks(nLeft);
    NuiSetBind(oPC, nToken, WH_BIND_TIMER_LBL, JsonString(sTimer));

    // Refuge hint
    string sRefuge = "Nieznane";
    object oHoly  = GetNearestObjectByTag(WH_TAG_HOLY,  oPC, 1);
    object oWater = GetNearestObjectByTag(WH_TAG_WATER, oPC, 1);
    if(GetIsObjectValid(oHoly))
    {
        float fD = GetDistanceToObject(oHoly);
        if(fD <= WH_SANCTUARY_RANGE)
            sRefuge = GetName(oHoly) + " (jesteś bezpieczny)";
        else
            sRefuge = GetName(oHoly) + " (" + FloatToString(fD, 0, 0) + "m)";
    }
    else if(GetIsObjectValid(oWater))
    {
        float fD = GetDistanceToObject(oWater);
        sRefuge = GetName(oWater) + " (" + FloatToString(fD, 0, 0) + "m)";
    }
    NuiSetBind(oPC, nToken, WH_BIND_REFUGE, JsonString(sRefuge));

    // Trophy count (cached local var, refreshed on window open and trophy award)
    int nTrophies = GetLocalInt(oPC, WH_LVAR_TROPHY_C);
    int nCaught   = WHSqlGetTimesCaught(oPC);
    string sTrophy = IntToString(nTrophies);
    if(nCaught > 0) sTrophy = sTrophy + "  (schwytany " + IntToString(nCaught) + "x)";
    NuiSetBind(oPC, nToken, WH_BIND_TROPHY, JsonString(sTrophy));

    // Status line
    string sStatus = "";
    json   jStatusClr = NuiColor(200, 200, 200);
    if(nPhase != WH_PHASE_DORMANT)
    {
        if(nMarked)
        {
            sStatus    = "Zostales schwytany przez Gon!";
            jStatusClr = NuiColor(210, 40, 40);
        }
        else if(WHNearSanctuary(oPC, WH_TAG_HOLY))
        {
            sStatus    = "Swiety grunt oslania cie.";
            jStatusClr = NuiColor(140, 200, 140);
        }
        else if(nScent >= WH_SCENT_CHASE)
        {
            sStatus    = "Myśliwi tropią cię!";
            jStatusClr = NuiColor(220, 90, 40);
        }
        else if(nScent >= WH_SCENT_WARN)
        {
            sStatus    = "Czujesz na sobie wzrok Myśliwych...";
            jStatusClr = NuiColor(220, 190, 50);
        }
        else
        {
            sStatus    = "Jesteś bezpieczny na razie.";
            jStatusClr = NuiColor(140, 200, 140);
        }
    }
    NuiSetBind(oPC, nToken, WH_BIND_STATUS,     JsonString(sStatus));
    NuiSetBind(oPC, nToken, WH_BIND_STATUS_CLR, jStatusClr);
}

// ----------------------------------------------------------------
// NUI — window management
// ----------------------------------------------------------------

void WHOpenWindow(object oPC)
{
    // Refresh cached trophy count before opening
    SetLocalInt(oPC, WH_LVAR_TROPHY_C, WHSqlGetTrophies(oPC));

    int nToken = NuiFindWindow(oPC, WH_WINDOW);
    if(nToken != 0)
    {
        WHFeedWindow(oPC, nToken);
        return;
    }

    int nGuiW = GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH);
    int nGuiH = GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT);
    float fX  = (IntToFloat(nGuiW) - GetNuiScaleDimension(oPC, WH_W)) / 2.0;
    float fY  = (IntToFloat(nGuiH) - GetNuiScaleDimension(oPC, WH_H)) / 2.0;
    json  jGeom = NuiRect(fX, fY, GetNuiScaleDimension(oPC, WH_W), GetNuiScaleDimension(oPC, WH_H));

    json jWin = NuiWindow(
        WHBuildWindow(oPC),
        JsonString("Dziki Gon"),
        NuiBind(WH_WIN_GEOM),
        JsonBool(FALSE),  // resizable
        JsonBool(FALSE),  // collapsed
        JsonBool(FALSE),  // closable (use our own button)
        JsonBool(FALSE),  // transparent
        JsonBool(TRUE));  // border

    nToken = NuiCreate(oPC, jWin, WH_WINDOW, WH_EV_SCRIPT);
    NuiSetBind(oPC, nToken, WH_WIN_GEOM, jGeom);
    WHFeedWindow(oPC, nToken);
}

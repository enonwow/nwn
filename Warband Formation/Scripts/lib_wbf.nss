#include "lib_wbf_def"

// ----------------------------------------------------------------
// Equipment checks
// ----------------------------------------------------------------

int WbfHasShield(object oPC)
{
    int nType = GetBaseItemType(GetItemInSlot(INVENTORY_SLOT_LEFTHAND, oPC));
    return (nType == BASE_ITEM_SMALLSHIELD
         || nType == BASE_ITEM_LARGESHIELD
         || nType == BASE_ITEM_TOWERSHIELD);
}

// ----------------------------------------------------------------
// Formation requirements
// ----------------------------------------------------------------

// nParticipants = total PCs in formation (including leader)
// nShields      = how many carry a shield
int WbfMeetsReqs(int nFormId, int nParticipants, int nShields)
{
    int nMin    = WbfGetMinMembers(nFormId);
    int nMinSh  = WbfGetMinShields(nFormId);

    if(nParticipants < nMin) return FALSE;

    if(nMinSh == 0) return TRUE;
    if(nMinSh == -1) return (nShields == nParticipants); // ALL must carry
    return (nShields >= nMinSh);
}

// ----------------------------------------------------------------
// PC lookup
// ----------------------------------------------------------------

object WbfFindPCByUUID(string sUUID)
{
    if(sUUID == "") return OBJECT_INVALID;
    object oPC = GetFirstPC();
    while(GetIsObjectValid(oPC))
    {
        if(GetObjectUUID(oPC) == sUUID) return oPC;
        oPC = GetNextPC();
    }
    return OBJECT_INVALID;
}

// ----------------------------------------------------------------
// Nearby scan
// ----------------------------------------------------------------

// Returns JsonArray of {uuid, name, has_shield} for PCs within WBF_RANGE (excluding oPC).
json WbfScanNearby(object oPC)
{
    json jList = JsonArray();
    object oNear = GetFirstPC();
    while(GetIsObjectValid(oNear))
    {
        if(oNear != oPC
           && GetArea(oNear) == GetArea(oPC)
           && GetDistanceBetween(oPC, oNear) <= WBF_RANGE)
        {
            json jEntry = JsonObject();
            jEntry = JsonObjectSet(jEntry, "uuid",      JsonString(GetObjectUUID(oNear)));
            jEntry = JsonObjectSet(jEntry, "name",      JsonString(GetName(oNear)));
            jEntry = JsonObjectSet(jEntry, "has_shield",JsonBool(WbfHasShield(oNear)));
            jList = JsonArrayInsert(jList, jEntry);
        }
        oNear = GetNextPC();
    }
    return jList;
}

// ----------------------------------------------------------------
// Effects
// ----------------------------------------------------------------

void WbfApplyFormationEffects(object oTarget, int nFormId)
{
    effect eA, eB, eC;
    switch(nFormId)
    {
        case WBF_FORM_IRON:
            eA = TagEffect(EffectACIncrease(2, AC_DODGE_BONUS), WBF_EFFECT_TAG);
            eB = TagEffect(EffectMovementSpeedDecrease(15),     WBF_EFFECT_TAG);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT, eA, oTarget);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT, eB, oTarget);
            break;

        case WBF_FORM_WOLF:
            eA = TagEffect(EffectAttackIncrease(2),          WBF_EFFECT_TAG);
            eB = TagEffect(EffectMovementSpeedIncrease(10),  WBF_EFFECT_TAG);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT, eA, oTarget);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT, eB, oTarget);
            break;

        case WBF_FORM_TORTOISE:
            eA = TagEffect(EffectACIncrease(4, AC_DODGE_BONUS),          WBF_EFFECT_TAG);
            eB = TagEffect(EffectMovementSpeedDecrease(30),              WBF_EFFECT_TAG);
            eC = TagEffect(EffectImmunity(IMMUNITY_TYPE_KNOCKDOWN),      WBF_EFFECT_TAG);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT, eA, oTarget);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT, eB, oTarget);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT, eC, oTarget);
            break;

        case WBF_FORM_HUNT:
            eA = TagEffect(EffectAttackIncrease(3),          WBF_EFFECT_TAG);
            eB = TagEffect(EffectImmunity(IMMUNITY_TYPE_FEAR), WBF_EFFECT_TAG);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT, eA, oTarget);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT, eB, oTarget);
            break;
    }
}

void WbfRemoveEffects(object oTarget)
{
    effect e = GetFirstEffect(oTarget);
    while(GetIsEffectValid(e))
    {
        if(GetEffectTag(e) == WBF_EFFECT_TAG)
        {
            RemoveEffect(oTarget, e);
            e = GetFirstEffect(oTarget);
        }
        else
            e = GetNextEffect(oTarget);
    }
}

// ----------------------------------------------------------------
// Formation lifecycle
// ----------------------------------------------------------------

// Attempts to activate nFormId for oLeader using jNearby (from WbfScanNearby).
// Returns 1 on success, 0 if requirements not met.
int WbfActivate(object oLeader, int nFormId, json jNearby)
{
    // Cannot enter a new formation while in one
    if(GetLocalInt(oLeader, WBF_LVAR_FORM_ID) != WBF_FORM_NONE)
    {
        SendMessageToPC(oLeader, "[Formacja] Najpierw zerwijcie aktywna formacje.");
        return FALSE;
    }

    int nNearby   = JsonGetLength(jNearby);
    int nTotal    = nNearby + 1; // +1 leader
    int nShields  = WbfHasShield(oLeader) ? 1 : 0;

    int i;
    for(i = 0; i < nNearby; i++)
    {
        json jEntry = JsonArrayGet(jNearby, i);
        if(JsonGetInt(JsonObjectGet(jEntry, "has_shield"))) nShields++;
    }

    if(!WbfMeetsReqs(nFormId, nTotal, nShields))
    {
        SendMessageToPC(oLeader, "[Formacja] Oddzial nie spelnia wymagan formacji.");
        return FALSE;
    }

    // Check no member is already in another formation
    for(i = 0; i < nNearby; i++)
    {
        string sMemberUUID = JsonGetString(JsonObjectGet(JsonArrayGet(jNearby, i), "uuid"));
        object oMember     = WbfFindPCByUUID(sMemberUUID);
        if(GetIsObjectValid(oMember) && GetLocalString(oMember, WBF_LVAR_IN_FORMATION) != "")
        {
            SendMessageToPC(oLeader, "[Formacja] Jeden z pobliskich graczy juz jest w innej formacji.");
            return FALSE;
        }
    }

    // Build members array (minimum set needed; excess nearby PCs are excluded)
    int nMin = WbfGetMinMembers(nFormId);
    json jMembers = JsonArray();
    int nAdded = 0;

    // Prefer shield-carriers for shield-requiring formations
    if(WbfRequiresShields(nFormId))
    {
        for(i = 0; i < nNearby && nAdded < nMin - 1; i++)
        {
            json jEntry = JsonArrayGet(jNearby, i);
            if(JsonGetInt(JsonObjectGet(jEntry, "has_shield")))
            {
                jMembers = JsonArrayInsert(jMembers, JsonObjectGet(jEntry, "uuid"));
                nAdded++;
            }
        }
    }

    // Fill remaining slots from any available PC
    for(i = 0; i < nNearby && nAdded < nMin - 1; i++)
    {
        string sUUID = JsonGetString(JsonObjectGet(JsonArrayGet(jNearby, i), "uuid"));
        // Avoid duplicates
        int bAlready = FALSE;
        int j;
        for(j = 0; j < JsonGetLength(jMembers); j++)
        {
            if(JsonGetString(JsonArrayGet(jMembers, j)) == sUUID) { bAlready = TRUE; break; }
        }
        if(!bAlready)
        {
            jMembers = JsonArrayInsert(jMembers, JsonString(sUUID));
            nAdded++;
        }
    }

    // Apply effects and mark all participants
    string sLeaderUUID = GetObjectUUID(oLeader);
    WbfApplyFormationEffects(oLeader, nFormId);
    SetLocalString(oLeader, WBF_LVAR_IN_FORMATION, sLeaderUUID);

    for(i = 0; i < JsonGetLength(jMembers); i++)
    {
        string sMemberUUID = JsonGetString(JsonArrayGet(jMembers, i));
        object oMember = WbfFindPCByUUID(sMemberUUID);
        if(GetIsObjectValid(oMember))
        {
            WbfApplyFormationEffects(oMember, nFormId);
            SetLocalString(oMember, WBF_LVAR_IN_FORMATION, sLeaderUUID);
            SendMessageToPC(oMember, "[Formacja] Dowodca prowadzi formacje: " + WbfGetNamePL(nFormId) + ".");
        }
    }

    // Record on leader
    SetLocalInt  (oLeader, WBF_LVAR_FORM_ID,      nFormId);
    SetLocalJson (oLeader, WBF_LVAR_MEMBERS,       jMembers);
    SetLocalInt  (oLeader, WBF_LVAR_ACTIVATED_AT,  WbfGetUnixTime());

    SendMessageToPC(oLeader, "[Formacja] Formacja '" + WbfGetNamePL(nFormId) + "' aktywna.");
    return TRUE;
}

void WbfBreakFormation(object oLeader, int bAutoBreak)
{
    int nFormId = GetLocalInt(oLeader, WBF_LVAR_FORM_ID);
    if(nFormId == WBF_FORM_NONE) return;

    json jMembers    = GetLocalJson(oLeader, WBF_LVAR_MEMBERS);
    int  nActivAt    = GetLocalInt (oLeader, WBF_LVAR_ACTIVATED_AT);
    int  nMemberCnt  = JsonGetLength(jMembers) + 1; // +1 for leader

    WbfLogSession(GetObjectUUID(oLeader), nFormId, nMemberCnt, nActivAt);

    // Remove effects from all members
    int i;
    for(i = 0; i < JsonGetLength(jMembers); i++)
    {
        string sUUID   = JsonGetString(JsonArrayGet(jMembers, i));
        object oMember = WbfFindPCByUUID(sUUID);
        if(GetIsObjectValid(oMember))
        {
            WbfRemoveEffects(oMember);
            DeleteLocalString(oMember, WBF_LVAR_IN_FORMATION);
            if(bAutoBreak)
                SendMessageToPC(oMember, "[Formacja] Oddzial stracil szyk -- formacja rozwiazana.");
        }
    }

    // Remove from leader
    WbfRemoveEffects(oLeader);
    DeleteLocalInt  (oLeader, WBF_LVAR_FORM_ID);
    DeleteLocalJson (oLeader, WBF_LVAR_MEMBERS);
    DeleteLocalInt  (oLeader, WBF_LVAR_ACTIVATED_AT);
    DeleteLocalString(oLeader, WBF_LVAR_IN_FORMATION);

    if(bAutoBreak)
        SendMessageToPC(oLeader, "[Formacja] Formacja rozwiazana -- oddzial sie rozproszyl.");

    // Refresh UI if open
    int nToken = NuiFindWindow(oLeader, WBF_WINDOW);
    if(nToken != 0) WbfFeedWindow(oLeader, nToken);
}

// ----------------------------------------------------------------
// Heartbeat validation
// ----------------------------------------------------------------

void WbfHeartbeatCheck(object oLeader)
{
    int  nFormId  = GetLocalInt(oLeader, WBF_LVAR_FORM_ID);
    json jMembers = GetLocalJson(oLeader, WBF_LVAR_MEMBERS);

    int nTotal   = 1; // leader
    int nShields = WbfHasShield(oLeader) ? 1 : 0;
    int bBroken  = FALSE;

    int i;
    for(i = 0; i < JsonGetLength(jMembers); i++)
    {
        string sUUID   = JsonGetString(JsonArrayGet(jMembers, i));
        object oMember = WbfFindPCByUUID(sUUID);

        if(!GetIsObjectValid(oMember)
           || GetArea(oMember) != GetArea(oLeader)
           || GetDistanceBetween(oLeader, oMember) > WBF_RANGE)
        {
            bBroken = TRUE;
            break;
        }
        nTotal++;
        if(WbfHasShield(oMember)) nShields++;
    }

    if(!bBroken && !WbfMeetsReqs(nFormId, nTotal, nShields))
        bBroken = TRUE;

    if(bBroken) WbfBreakFormation(oLeader, TRUE);
}

void WbfOnModuleHeartbeat()
{
    // Check active formation leaders
    object oPC = GetFirstPC();
    while(GetIsObjectValid(oPC))
    {
        if(GetLocalInt(oPC, WBF_LVAR_FORM_ID) != WBF_FORM_NONE)
            WbfHeartbeatCheck(oPC);
        oPC = GetNextPC();
    }

    // Clean up stale members whose leader disconnected
    oPC = GetFirstPC();
    while(GetIsObjectValid(oPC))
    {
        string sLeaderUUID = GetLocalString(oPC, WBF_LVAR_IN_FORMATION);
        if(sLeaderUUID != "" && GetLocalInt(oPC, WBF_LVAR_FORM_ID) == WBF_FORM_NONE)
        {
            if(!GetIsObjectValid(WbfFindPCByUUID(sLeaderUUID)))
            {
                WbfRemoveEffects(oPC);
                DeleteLocalString(oPC, WBF_LVAR_IN_FORMATION);
                SendMessageToPC(oPC, "[Formacja] Dowodca opuscil gre. Formacja rozwiazana.");
            }
        }
        oPC = GetNextPC();
    }
}

// ----------------------------------------------------------------
// Roster display text
// ----------------------------------------------------------------

string WbfBuildRosterText(object oPC, json jNearby)
{
    int nCount = JsonGetLength(jNearby);
    if(nCount == 0)
        return "Brak graczy w poblizu (zasieg: " + FloatToString(WBF_RANGE, 1, 0) + "m).";

    string sOut = "";
    int i;
    for(i = 0; i < nCount; i++)
    {
        json   jEntry  = JsonArrayGet(jNearby, i);
        string sName   = JsonGetString(JsonObjectGet(jEntry, "name"));
        int    bShield = JsonGetInt   (JsonObjectGet(jEntry, "has_shield"));
        sOut += sName + (bShield ? " [tarcza]" : "") + "\n";
    }
    return sOut;
}

// ----------------------------------------------------------------
// NUI builder
// ----------------------------------------------------------------

json BuildWbfFormationList(object oPC)
{
    float fBtnW  = GetNuiScaleDimension(oPC, 100.0);
    float fBtnH  = GetNuiScaleDimension(oPC,  38.0);
    float fLblH  = GetNuiScaleDimension(oPC,  18.0);
    float fInfoW = GetNuiScaleDimension(oPC, 340.0);

    // Per-row: info column + activate button
    json jNameLbl = NuiLabel(NuiBind(WBF_BIND_ROW_NAME), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jNameLbl = NuiHeight(jNameLbl, fLblH);

    json jReqLbl = NuiLabel(NuiBind(WBF_BIND_ROW_REQ), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jReqLbl = NuiHeight(jReqLbl, fLblH);
    jReqLbl = NuiStyleForegroundColor(jReqLbl, NuiColor(180, 180, 180));

    json jFxLbl = NuiLabel(NuiBind(WBF_BIND_ROW_FX), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jFxLbl = NuiHeight(jFxLbl, fLblH);
    jFxLbl = NuiStyleForegroundColor(jFxLbl, NuiColor(140, 220, 140));

    json jInfoChildren = JsonArray();
    jInfoChildren = JsonArrayInsert(jInfoChildren, jNameLbl);
    jInfoChildren = JsonArrayInsert(jInfoChildren, jReqLbl);
    jInfoChildren = JsonArrayInsert(jInfoChildren, jFxLbl);
    json jInfoSection = NuiWidth(NuiCol(jInfoChildren), fInfoW);

    json jActBtn = NuiButton(NuiBind(WBF_BIND_ROW_BTNLBL));
    jActBtn = NuiId(jActBtn, WBF_BTN_ROW_ACT);
    jActBtn = NuiEnabled(jActBtn, NuiBind(WBF_BIND_ROW_BTN_ENA));
    jActBtn = NuiWidth(jActBtn, fBtnW);
    jActBtn = NuiHeight(jActBtn, fBtnH);

    json jCellRow = JsonArray();
    jCellRow = JsonArrayInsert(jCellRow, jInfoSection);
    jCellRow = JsonArrayInsert(jCellRow, NuiSpacer());
    jCellRow = JsonArrayInsert(jCellRow, jActBtn);

    json jCell = NuiGroup(NuiRow(jCellRow), FALSE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, "wbf_cell");
    jCell = NuiEncouraged(jCell, NuiBind(WBF_BIND_ROW_ENC));

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind("wbf_rowcount"), GetNuiScaleDimension(oPC, WBF_ROW_H));
    jList = NuiHeight(jList, GetNuiScaleDimension(oPC, WBF_LIST_H));
    return jList;
}

json BuildWbfWindow(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, 32.0);
    float fBtnW = GetNuiScaleDimension(oPC, 150.0);

    // -- Header: title + close button --
    json jTitleLbl = NuiLabel(JsonString("Szykownia Wojenna"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTitleLbl = NuiHeight(jTitleLbl, fBtnH);

    json jCloseBtn = NuiButton(JsonString("X"));
    jCloseBtn = NuiId(jCloseBtn, WBF_BTN_CLOSE);
    jCloseBtn = NuiWidth(jCloseBtn, GetNuiScaleDimension(oPC, 30.0));
    jCloseBtn = NuiHeight(jCloseBtn, fBtnH);

    json jHeaderRow = JsonArray();
    jHeaderRow = JsonArrayInsert(jHeaderRow, jTitleLbl);
    jHeaderRow = JsonArrayInsert(jHeaderRow, NuiSpacer());
    jHeaderRow = JsonArrayInsert(jHeaderRow, jCloseBtn);

    // -- Roster text --
    json jRosterLabel = NuiLabel(NuiBind(WBF_BIND_NEARBY_CNT),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jRosterLabel = NuiHeight(jRosterLabel, GetNuiScaleDimension(oPC, 20.0));

    json jRosterText = NuiGroup(NuiText(NuiBind(WBF_BIND_ROSTER_TXT), FALSE),
        TRUE, NUI_SCROLLBARS_NONE);
    jRosterText = NuiHeight(jRosterText, GetNuiScaleDimension(oPC, 60.0));

    // -- Formation list --
    json jFormList = BuildWbfFormationList(oPC);

    // -- Active status --
    json jStatusLbl = NuiLabel(NuiBind(WBF_BIND_STATUS_LBL),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jStatusLbl = NuiHeight(jStatusLbl, GetNuiScaleDimension(oPC, 24.0));
    jStatusLbl = NuiStyleForegroundColor(jStatusLbl, NuiColor(220, 190, 100));

    // -- Bottom: break + close --
    json jBreakBtn = NuiButton(JsonString("Zerwij formacje"));
    jBreakBtn = NuiId(jBreakBtn, WBF_BTN_BREAK);
    jBreakBtn = NuiEnabled(jBreakBtn, NuiBind(WBF_BIND_BREAK_ENA));
    jBreakBtn = NuiWidth(jBreakBtn, fBtnW);
    jBreakBtn = NuiHeight(jBreakBtn, fBtnH);

    json jBotRow = JsonArray();
    jBotRow = JsonArrayInsert(jBotRow, jBreakBtn);
    jBotRow = JsonArrayInsert(jBotRow, NuiSpacer());

    // -- Assemble main column --
    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiRow(jHeaderRow));
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 4.0));
    jCol = JsonArrayInsert(jCol, jRosterLabel);
    jCol = JsonArrayInsert(jCol, jRosterText);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 4.0));
    jCol = JsonArrayInsert(jCol, jFormList);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 4.0));
    jCol = JsonArrayInsert(jCol, jStatusLbl);
    jCol = JsonArrayInsert(jCol, NuiRow(jBotRow));

    // Side spacers for centering
    json jSide   = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    float fContW = GetNuiScaleDimension(oPC, 468.0);
    json jMainRow = JsonArray();
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    jMainRow = JsonArrayInsert(jMainRow, NuiWidth(NuiCol(jCol), fContW));
    jMainRow = JsonArrayInsert(jMainRow, jSide);

    return NuiWindow(
        NuiRow(jMainRow),
        JsonBool(FALSE),
        NuiBind(WBF_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE));
}

// ----------------------------------------------------------------
// Window open / feed
// ----------------------------------------------------------------

void WbfOpenWindow(object oPC)
{
    int nToken = NuiFindWindow(oPC, WBF_WINDOW);
    if(nToken != 0)
    {
        WbfFeedWindow(oPC, nToken);
        return;
    }

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - GetNuiScaleDimension(oPC, WBF_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - GetNuiScaleDimension(oPC, WBF_H)) / 2.0;
    json jGeom = NuiRect(fCX, fCY, GetNuiScaleDimension(oPC, WBF_W), GetNuiScaleDimension(oPC, WBF_H));

    nToken = NuiCreate(oPC, BuildWbfWindow(oPC), WBF_WINDOW, WBF_EV_SCRIPT);
    NuiSetBind(oPC, nToken, WBF_WIN_GEOM, jGeom);

    WbfFeedWindow(oPC, nToken);
}

void WbfFeedFormationList(object oPC, int nToken)
{
    json jNearby   = WbfScanNearby(oPC);
    int  nNearby   = JsonGetLength(jNearby);
    int  nSelfShld = WbfHasShield(oPC);
    int  nFormId   = GetLocalInt(oPC, WBF_LVAR_FORM_ID);
    int  bInForm   = (GetLocalString(oPC, WBF_LVAR_IN_FORMATION) != "");

    // Count shields including oPC
    int nTotal   = nNearby + 1;
    int nShields = nSelfShld;
    int i;
    for(i = 0; i < nNearby; i++)
        if(JsonGetInt(JsonObjectGet(JsonArrayGet(jNearby, i), "has_shield"))) nShields++;

    json jNames    = JsonArray();
    json jReqs     = JsonArray();
    json jFxs      = JsonArray();
    json jBtnEna   = JsonArray();
    json jBtnLbl   = JsonArray();
    json jEncs     = JsonArray();

    int f;
    for(f = 1; f <= WBF_FORM_COUNT; f++)
    {
        int bMeets  = WbfMeetsReqs(f, nTotal, nShields);
        int bActive = (nFormId == f);
        int bEnable = bMeets && !bInForm;

        jNames  = JsonArrayInsert(jNames,  JsonString(WbfGetNamePL(f)));
        jReqs   = JsonArrayInsert(jReqs,   JsonString(WbfGetRequirementText(f)));
        jFxs    = JsonArrayInsert(jFxs,    JsonString(WbfGetEffectsText(f)));
        jBtnEna = JsonArrayInsert(jBtnEna, JsonBool(bEnable));
        jBtnLbl = JsonArrayInsert(jBtnLbl, JsonString(bActive ? "Aktywna" : "Aktywuj"));
        jEncs   = JsonArrayInsert(jEncs,   JsonBool(bActive));
    }

    NuiSetBind(oPC, nToken, WBF_BIND_ROW_NAME,   jNames);
    NuiSetBind(oPC, nToken, WBF_BIND_ROW_REQ,    jReqs);
    NuiSetBind(oPC, nToken, WBF_BIND_ROW_FX,     jFxs);
    NuiSetBind(oPC, nToken, WBF_BIND_ROW_BTN_ENA, jBtnEna);
    NuiSetBind(oPC, nToken, WBF_BIND_ROW_BTNLBL, jBtnLbl);
    NuiSetBind(oPC, nToken, WBF_BIND_ROW_ENC,    jEncs);
    NuiSetBind(oPC, nToken, "wbf_rowcount",       JsonInt(WBF_FORM_COUNT));
}

void WbfFeedWindow(object oPC, int nToken)
{
    json   jNearby  = WbfScanNearby(oPC);
    int    nNearby  = JsonGetLength(jNearby);
    int    nFormId  = GetLocalInt(oPC, WBF_LVAR_FORM_ID);
    int    bInForm  = (GetLocalString(oPC, WBF_LVAR_IN_FORMATION) != "");

    // Nearby count label
    string sNearby = "W zasiegu " + FloatToString(WBF_RANGE, 1, 0) + "m: "
        + IntToString(nNearby) + (nNearby == 1 ? " gracz" : " graczy");
    NuiSetBind(oPC, nToken, WBF_BIND_NEARBY_CNT, JsonString(sNearby));

    // Roster text
    NuiSetBind(oPC, nToken, WBF_BIND_ROSTER_TXT, JsonString(WbfBuildRosterText(oPC, jNearby)));

    // Current formation status
    string sStatus = "Aktywna formacja: " + (nFormId != WBF_FORM_NONE ? WbfGetNamePL(nFormId) : "brak");
    NuiSetBind(oPC, nToken, WBF_BIND_STATUS_LBL, JsonString(sStatus));

    // Break button: only enabled if this PC is the leader
    NuiSetBind(oPC, nToken, WBF_BIND_BREAK_ENA, JsonBool(nFormId != WBF_FORM_NONE));

    // Formation list
    WbfFeedFormationList(oPC, nToken);
}

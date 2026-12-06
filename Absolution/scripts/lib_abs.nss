// lib_abs.nss — core mechanics, NUI builder and feed functions.

#include "lib_abs_def"

// ================================================================
// Tier helpers
// ================================================================

int AbsGetTier(int nMarks)
{
    if(nMarks <= 0)                return 0;
    if(nMarks <  ABS_TIER2_MIN)   return 1;
    if(nMarks <  ABS_TIER3_MIN)   return 2;
    return 3;
}

// ================================================================
// Effects — apply / remove per sin type
// ================================================================

void AbsRemoveSinEffects(object oPC, string sTag)
{
    effect eEff = GetFirstEffect(oPC);
    while(GetIsEffectValid(eEff))
    {
        if(GetEffectTag(eEff) == sTag)
            RemoveEffect(oPC, eEff);
        eEff = GetNextEffect(oPC);
    }
}

void AbsApplySinEffects(object oPC, int nSinType, int nTier)
{
    string sTag;
    effect eLink;

    if(nSinType == ABS_SIN_BLOOD)
    {
        sTag  = ABS_FX_BLOOD;
        AbsRemoveSinEffects(oPC, sTag);
        if(nTier <= 0) return;
        // Blood guilt dulls the fighting instinct and divine favour.
        effect eAtk  = EffectAttackDecrease(nTier);
        if(nTier >= 2)
        {
            effect eSave = EffectSavingThrowDecrease(SAVING_THROW_ALL, nTier - 1,
                                                     SAVING_THROW_TYPE_ALL);
            eLink = EffectLinkEffects(eAtk, eSave);
        }
        else
            eLink = eAtk;
    }
    else if(nSinType == ABS_SIN_GREED)
    {
        sTag  = ABS_FX_GREED;
        AbsRemoveSinEffects(oPC, sTag);
        if(nTier <= 0) return;
        // Greed corrupts social grace and dulls the senses.
        effect ePersuade = EffectSkillDecrease(SKILL_PERSUADE, nTier * 2);
        if(nTier >= 2)
        {
            effect eBluff = EffectSkillDecrease(SKILL_BLUFF, nTier);
            eLink = EffectLinkEffects(ePersuade, eBluff);
        }
        else
            eLink = ePersuade;
    }
    else  // ABS_SIN_DARKNESS
    {
        sTag  = ABS_FX_DARK;
        AbsRemoveSinEffects(oPC, sTag);
        if(nTier <= 0) return;
        // Darkness erodes the will and arcane discipline.
        effect eWill   = EffectSavingThrowDecrease(SAVING_THROW_WILL, nTier,
                                                   SAVING_THROW_TYPE_ALL);
        if(nTier >= 2)
        {
            effect eSpell = EffectSkillDecrease(SKILL_SPELLCRAFT, nTier * 2);
            eLink = EffectLinkEffects(eWill, eSpell);
        }
        else
            eLink = eWill;
    }

    eLink = TagEffect(eLink, sTag);
    eLink = ExtraordinaryEffect(eLink);
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, eLink, oPC);
}

void AbsRefreshAllEffects(object oPC)
{
    string sUuid = GetObjectUUID(oPC);
    int i;
    for(i = 0; i < ABS_SIN_COUNT; i++)
    {
        int nMarks = AbsGetMarks(sUuid, i);
        AbsApplySinEffects(oPC, i, AbsGetTier(nMarks));
    }
}

// ================================================================
// Flavour / label helpers
// ================================================================

string AbsSinName(int nType)
{
    if(nType == ABS_SIN_BLOOD)   return "Pietno Krwi";
    if(nType == ABS_SIN_GREED)   return "Pietno Chciwosci";
    return "Pietno Ciemnosci";
}

string AbsTierLabel(int nTier)
{
    if(nTier == 0) return "[ czysty ]";
    if(nTier == 1) return "[ lekkie  ]";
    if(nTier == 2) return "[ ciezkie ]";
    return "[ SKRAJNE ]";
}

string AbsSinDesc(int nType, int nTier)
{
    if(nType == ABS_SIN_BLOOD)
    {
        if(nTier == 0) return "Rece twoje sa czyste.";
        if(nTier == 1) return "Piecze cie krew nieco winna...";
        if(nTier == 2) return "Twoje rece skqpane sa we krwi niewinnych.";
        return "Duch pomordowanych nie da ci spokoju. Tracisz pewnosc w walce.";
    }
    if(nType == ABS_SIN_GREED)
    {
        if(nTier == 0) return "Chciwosc nie zaciemnia ci serca.";
        if(nTier == 1) return "Bogactwo zaczyna cie zaciemniac...";
        if(nTier == 2) return "Zloto kusi i corumpuje twoje slowa.";
        return "Pieniadz rzadzi twoim sercem. Ludzie wyczuwaja twoja chciwosc.";
    }
    // Darkness
    if(nTier == 0) return "Dusza twoja jest czysta od mroku.";
    if(nTier == 1) return "Ciemnosc otarla sie o ciebie...";
    if(nTier == 2) return "Moc mroczna zostawila slad w twojej duszy.";
    return "Ciemnosc zyje w tobie. Wola twa kruszy sie pod jej naporem.";
}

json AbsSinColor(int nTier)
{
    if(nTier == 0) return NuiColor(180, 220, 180);
    if(nTier == 1) return NuiColor(240, 220, 130);
    if(nTier == 2) return NuiColor(240, 150,  60);
    return NuiColor(240, 70, 50);
}

// Gold cost for alms penance (variable by penance type).
int AbsPenanceAlmsCost(json jPenance)
{
    if(JsonGetType(jPenance) == JSON_TYPE_NULL) return 0;
    int nType = JsonGetInt(JsonObjectGet(jPenance, "penance_type"));
    int nReq  = JsonGetInt(JsonObjectGet(jPenance, "amount_req"));
    if(nType == ABS_PENANCE_ALMS)    return nReq;        // gold is the penance
    if(nType == ABS_PENANCE_SERVICE) return nReq * 60;   // convert kills → gold at premium
    return nReq * 80;                                     // prayer → gold
}

string AbsPenanceDesc(json jPenance)
{
    if(JsonGetType(jPenance) == JSON_TYPE_NULL)
        return "Brak aktywnej pokuty. Dusza twoja odpoczyta.";

    int nType = JsonGetInt(JsonObjectGet(jPenance, "penance_type"));
    int nReq  = JsonGetInt(JsonObjectGet(jPenance, "amount_req"));
    int nDone = JsonGetInt(JsonObjectGet(jPenance, "amount_done"));
    string sProg = "(" + IntToString(nDone) + " / " + IntToString(nReq) + ")";

    if(nType == ABS_PENANCE_ALMS)
        return "Jalmuznie: Oddaj " + IntToString(nReq) + " sztuk zlota kapitelowi.";
    if(nType == ABS_PENANCE_SERVICE)
        return "Sluzba: Pokonaj " + IntToString(nReq) + " wrogow wiary " + sProg +
               ". Mozesz tez ofiarowac " + IntToString(AbsPenanceAlmsCost(jPenance)) + " sz. zlota.";
    return "Modlitwa: Nawiedz " + IntToString(nReq) + " oltarzy " + sProg +
           ". Lub ofiaruj " + IntToString(AbsPenanceAlmsCost(jPenance)) + " sz. zlota.";
}

// ================================================================
// Confession & absolution logic
// ================================================================

// Called when player has no active penance and clicks "Spowiedz sie".
void AbsStartConfession(object oPC)
{
    string sUuid = GetObjectUUID(oPC);

    int nPenId = AbsGetActivePenanceId(sUuid);
    if(nPenId > 0)
    {
        SendMessageToPC(oPC, "[Spowiedz] Masz juz aktywna pokute. Wykonaj ja wpierw.");
        return;
    }

    // Find worst sin tier.
    int nWorstSin  = -1;
    int nWorstTier = 0;
    int i;
    for(i = 0; i < ABS_SIN_COUNT; i++)
    {
        int nT = AbsGetTier(AbsGetMarks(sUuid, i));
        if(nT > nWorstTier) { nWorstTier = nT; nWorstSin = i; }
    }

    if(nWorstSin < 0 || nWorstTier <= 0)
    {
        SendMessageToPC(oPC, "[Spowiedz] Dusza twoja jest czysta — nie ma czego wyznawac.");
        return;
    }

    int nPenType;
    int nAmtReq;
    if(nWorstSin == ABS_SIN_BLOOD)
    {
        // Blood guilt demands a deed, not gold.
        nPenType = ABS_PENANCE_SERVICE;
        nAmtReq  = nWorstTier * 5;         // 5 / 10 / 15 kills
    }
    else if(nWorstSin == ABS_SIN_GREED)
    {
        nPenType = ABS_PENANCE_ALMS;
        nAmtReq  = nWorstTier * 150;        // 150 / 300 / 450 gold
    }
    else
    {
        // Darkness redeemed by prayer — or gold.
        nPenType = ABS_PENANCE_PRAYER;
        nAmtReq  = nWorstTier;              // 1 / 2 / 3 shrine visits
    }

    nPenId = AbsAssignPenance(sUuid, nWorstSin, nPenType, nAmtReq);
    SetLocalInt(oPC, ABS_LVAR_PEN_ID, nPenId);

    SendMessageToPC(oPC, "[Spowiedz] Wyznales swoje grzechy. Pokuta zostala ci przydzielona.");
}

// Clears marks and removes effects for one sin. Called when penance is complete.
void AbsAbsolveSin(object oPC, int nSinType)
{
    AbsSetMarks(GetObjectUUID(oPC), nSinType, 0);
    string sFxTag;
    if(nSinType == ABS_SIN_BLOOD)   sFxTag = ABS_FX_BLOOD;
    else if(nSinType == ABS_SIN_GREED) sFxTag = ABS_FX_GREED;
    else                            sFxTag = ABS_FX_DARK;
    AbsRemoveSinEffects(oPC, sFxTag);
    SendMessageToPC(oPC, "[Spowiedz] Pietno " + AbsSinName(nSinType) + " zostalo z ciebie zdjete.");
}

// Player clicks "Ofiaruj zloto" button — donates gold for alms equivalent cost.
void AbsCompleteAlmsPenance(object oPC, int nToken)
{
    string sUuid = GetObjectUUID(oPC);
    int nPenId = AbsGetActivePenanceId(sUuid);
    if(nPenId <= 0)
    {
        SendMessageToPC(oPC, "[Spowiedz] Nie masz aktywnej pokuty.");
        return;
    }

    json jPen   = AbsGetPenance(nPenId);
    int nCost   = AbsPenanceAlmsCost(jPen);
    int nSinType = JsonGetInt(JsonObjectGet(jPen, "sin_type"));

    if(GetGold(oPC) < nCost)
    {
        SendMessageToPC(oPC, "[Spowiedz] Potrzebujesz " + IntToString(nCost) +
                        " sztuk zlota. Brakuje ci srodkow na pokute.");
        return;
    }

    AssignCommand(oPC, TakeGoldFromCreature(nCost, oPC, TRUE));
    AbsCompletePenance(nPenId);
    SetLocalInt(oPC, ABS_LVAR_PEN_ID, 0);
    AbsAbsolveSin(oPC, nSinType);
    AbsFeedMain(oPC, nToken);
}

// Player clicks "Zakoncz sluzbe" after accumulating enough kills.
void AbsCompleteServicePenance(object oPC, int nToken)
{
    string sUuid = GetObjectUUID(oPC);
    int nPenId   = AbsGetActivePenanceId(sUuid);
    if(nPenId <= 0)
    {
        SendMessageToPC(oPC, "[Spowiedz] Nie masz aktywnej pokuty.");
        return;
    }

    json jPen    = AbsGetPenance(nPenId);
    int nDone    = JsonGetInt(JsonObjectGet(jPen, "amount_done"));
    int nReq     = JsonGetInt(JsonObjectGet(jPen, "amount_req"));
    int nSinType = JsonGetInt(JsonObjectGet(jPen, "sin_type"));

    if(nDone < nReq)
    {
        SendMessageToPC(oPC, "[Spowiedz] Nie ukonczone — " +
                        IntToString(nDone) + " / " + IntToString(nReq) + " wrogow pokonanych.");
        return;
    }

    AbsCompletePenance(nPenId);
    SetLocalInt(oPC, ABS_LVAR_PEN_ID, 0);
    AbsAbsolveSin(oPC, nSinType);
    AbsFeedMain(oPC, nToken);
}

// Called from OnCreatureDeath for enemies tagged "abs_enemy".
// Module designer hooks this into their existing OnCreatureDeath script.
void AbsOnKillEnemy(object oKiller)
{
    if(!GetIsPC(oKiller) && !GetIsDMPossessed(oKiller)) return;

    string sUuid = GetObjectUUID(oKiller);
    int nPenId   = AbsGetActivePenanceId(sUuid);
    if(nPenId <= 0) return;

    json jPen = AbsGetPenance(nPenId);
    if(JsonGetType(jPen) == JSON_TYPE_NULL) return;
    if(JsonGetInt(JsonObjectGet(jPen, "penance_type")) != ABS_PENANCE_SERVICE) return;

    AbsIncrementPenance(nPenId, 1);

    int nDone = JsonGetInt(JsonObjectGet(jPen, "amount_done")) + 1;
    int nReq  = JsonGetInt(JsonObjectGet(jPen, "amount_req"));
    if(nDone >= nReq)
        SendMessageToPC(oKiller, "[Spowiedz] Sluzba wypelniona. Powroc do konfesjonalu.");
    else
        SendMessageToPC(oKiller, "[Spowiedz] Sluzba: " + IntToString(nDone) +
                        " / " + IntToString(nReq) + " wrogow.");
}

// Called from placeable OnUsed for placeables tagged "abs_shrine".
void AbsOnShrineUse(object oPC)
{
    if(!GetIsPC(oPC)) return;
    string sUuid = GetObjectUUID(oPC);
    int nPenId   = AbsGetActivePenanceId(sUuid);
    if(nPenId <= 0) return;

    json jPen = AbsGetPenance(nPenId);
    if(JsonGetType(jPen) == JSON_TYPE_NULL) return;
    if(JsonGetInt(JsonObjectGet(jPen, "penance_type")) != ABS_PENANCE_PRAYER) return;

    AbsIncrementPenance(nPenId, 1);

    int nDone = JsonGetInt(JsonObjectGet(jPen, "amount_done")) + 1;
    int nReq  = JsonGetInt(JsonObjectGet(jPen, "amount_req"));
    SendMessageToPC(oPC, "[Spowiedz] Oltarz nawiedzone: " + IntToString(nDone) +
                    " / " + IntToString(nReq) + ".");
    if(nDone >= nReq)
        SendMessageToPC(oPC, "[Spowiedz] Modlitwa wypelniona. Powroc do konfesjonalu.");
}

// ================================================================
// NUI builder
// ================================================================

json AbsBuildSinSection(object oPC, int nSinIdx)
{
    string sSfx  = IntToString(nSinIdx);
    float fLineH = GetNuiScaleDimension(oPC, 22.0);
    float fDescH = GetNuiScaleDimension(oPC, 18.0);
    float fLblW  = GetNuiScaleDimension(oPC, 150.0);
    float fTierW = GetNuiScaleDimension(oPC, 100.0);

    // Header: sin name | spacer | marks | tier
    json jNameLbl = NuiLabel(NuiBind(ABS_BIND_SIN_NAME + sSfx),
                             JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jNameLbl = NuiWidth(jNameLbl,  fLblW);
    jNameLbl = NuiHeight(jNameLbl, fLineH);
    jNameLbl = NuiStyleForegroundColor(jNameLbl, NuiBind(ABS_BIND_SIN_COLOR + sSfx));

    json jMarksLbl = NuiLabel(NuiBind(ABS_BIND_SIN_MARKS + sSfx),
                              JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jMarksLbl = NuiWidth(jMarksLbl,  GetNuiScaleDimension(oPC, 60.0));
    jMarksLbl = NuiHeight(jMarksLbl, fLineH);
    jMarksLbl = NuiStyleForegroundColor(jMarksLbl, NuiBind(ABS_BIND_SIN_COLOR + sSfx));

    json jTierLbl = NuiLabel(NuiBind(ABS_BIND_SIN_TIER + sSfx),
                             JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jTierLbl = NuiWidth(jTierLbl,  fTierW);
    jTierLbl = NuiHeight(jTierLbl, fLineH);
    jTierLbl = NuiStyleForegroundColor(jTierLbl, NuiBind(ABS_BIND_SIN_COLOR + sSfx));

    json jHeaderCols = JsonArray();
    jHeaderCols = JsonArrayInsert(jHeaderCols, jNameLbl);
    jHeaderCols = JsonArrayInsert(jHeaderCols, NuiSpacer());
    jHeaderCols = JsonArrayInsert(jHeaderCols, jMarksLbl);
    jHeaderCols = JsonArrayInsert(jHeaderCols, jTierLbl);

    // Description italic-ish, muted gold colour
    json jDescLbl = NuiLabel(NuiBind(ABS_BIND_SIN_DESC + sSfx),
                             JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jDescLbl = NuiHeight(jDescLbl, fDescH);
    jDescLbl = NuiStyleForegroundColor(jDescLbl, NuiColor(180, 150, 100));

    json jSinCols = JsonArray();
    jSinCols = JsonArrayInsert(jSinCols, NuiRow(jHeaderCols));
    jSinCols = JsonArrayInsert(jSinCols, jDescLbl);
    return NuiCol(jSinCols);
}

json AbsBuildMainView(object oPC)
{
    float fBtnH  = GetNuiScaleDimension(oPC, 32.0);
    float fLblH  = GetNuiScaleDimension(oPC, 22.0);

    // Separator helper
    json jSep1 = NuiLabel(JsonString("--- GRZECHY ---"),
                          JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jSep1 = NuiHeight(jSep1, GetNuiScaleDimension(oPC, 20.0));
    jSep1 = NuiStyleForegroundColor(jSep1, NuiColor(100, 80, 55));

    json jSep2 = NuiLabel(JsonString("--- POKUTA ---"),
                          JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jSep2 = NuiHeight(jSep2, GetNuiScaleDimension(oPC, 20.0));
    jSep2 = NuiStyleForegroundColor(jSep2, NuiColor(100, 80, 55));

    // Sin sections
    json jSin0 = AbsBuildSinSection(oPC, 0);
    json jSin1 = AbsBuildSinSection(oPC, 1);
    json jSin2 = AbsBuildSinSection(oPC, 2);

    // Purity
    json jPurityLbl = NuiLabel(NuiBind(ABS_BIND_PURITY),
                               JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jPurityLbl = NuiHeight(jPurityLbl, fLblH);
    jPurityLbl = NuiStyleForegroundColor(jPurityLbl, NuiColor(220, 200, 150));

    // Penance description
    json jPenDesc = NuiLabel(NuiBind(ABS_BIND_PEN_DESC),
                             JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jPenDesc = NuiHeight(jPenDesc, GetNuiScaleDimension(oPC, 46.0));

    // Service progress line
    json jSrvProg = NuiLabel(NuiBind(ABS_BIND_SERVICE_PROG),
                             JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jSrvProg = NuiHeight(jSrvProg, fLblH);
    jSrvProg = NuiStyleForegroundColor(jSrvProg, NuiColor(180, 150, 100));

    // Buttons
    json jConfessBtn = NuiButton(JsonString("Spowiedz sie"));
    jConfessBtn = NuiId(jConfessBtn,      ABS_BTN_CONFESS);
    jConfessBtn = NuiEnabled(jConfessBtn, NuiBind(ABS_BIND_CONFESS_ENA));
    jConfessBtn = NuiHeight(jConfessBtn,  fBtnH);

    json jAlmsBtn = NuiButton(NuiBind(ABS_BIND_ALMS_LBL));
    jAlmsBtn = NuiId(jAlmsBtn,      ABS_BTN_ALMS);
    jAlmsBtn = NuiEnabled(jAlmsBtn, NuiBind(ABS_BIND_ALMS_ENA));
    jAlmsBtn = NuiHeight(jAlmsBtn,  fBtnH);

    json jSrvBtn = NuiButton(JsonString("Zakoncz sluzbe"));
    jSrvBtn = NuiId(jSrvBtn,      ABS_BTN_SERVICE);
    jSrvBtn = NuiEnabled(jSrvBtn, NuiBind(ABS_BIND_SERVICE_ENA));
    jSrvBtn = NuiHeight(jSrvBtn,  fBtnH);

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, jConfessBtn);
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());
    jBtnRow = JsonArrayInsert(jBtnRow, jAlmsBtn);
    jBtnRow = JsonArrayInsert(jBtnRow, jSrvBtn);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jSep1);
    jCol = JsonArrayInsert(jCol, jSin0);
    jCol = JsonArrayInsert(jCol, jSin1);
    jCol = JsonArrayInsert(jCol, jSin2);
    jCol = JsonArrayInsert(jCol, jPurityLbl);
    jCol = JsonArrayInsert(jCol, jSep2);
    jCol = JsonArrayInsert(jCol, jPenDesc);
    jCol = JsonArrayInsert(jCol, jSrvProg);
    jCol = JsonArrayInsert(jCol, NuiRow(jBtnRow));

    // Centre with side spacers (Mailbox pattern)
    json jSide = NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer()));
    float fContentW = GetNuiScaleDimension(oPC, 440.0);
    json jMainRow = JsonArray();
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    jMainRow = JsonArrayInsert(jMainRow, NuiWidth(NuiCol(jCol), fContentW));
    jMainRow = JsonArrayInsert(jMainRow, jSide);
    return NuiRow(jMainRow);
}

void AbsCreateWindow(object oPC)
{
    if(NuiFindWindow(oPC, ABS_WINDOW) != 0)
    {
        NuiSetGroupLayout(oPC, NuiFindWindow(oPC, ABS_WINDOW),
                          ABS_GRP_CONTENT, AbsBuildMainView(oPC));
        AbsFeedMain(oPC, NuiFindWindow(oPC, ABS_WINDOW));
        return;
    }

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH)) -
                 GetNuiScaleDimension(oPC, ABS_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) -
                 GetNuiScaleDimension(oPC, ABS_H)) / 2.0;
    json jGeom = NuiRect(fCX, fCY,
                         GetNuiScaleDimension(oPC, ABS_W),
                         GetNuiScaleDimension(oPC, ABS_H));

    float fBtnH = GetNuiScaleDimension(oPC, 30.0);

    json jTitle = NuiLabel(JsonString("Spowiedz — Rachunek Sumienia"),
                           JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiHeight(jTitle, fBtnH);
    jTitle = NuiStyleForegroundColor(jTitle, NuiColor(220, 200, 140));

    json jClose = NuiButton(JsonString("X"));
    jClose = NuiId(jClose,     ABS_BTN_CLOSE);
    jClose = NuiWidth(jClose,  GetNuiScaleDimension(oPC, 30.0));
    jClose = NuiHeight(jClose, fBtnH);

    json jTopBar = JsonArray();
    jTopBar = JsonArrayInsert(jTopBar, jTitle);
    jTopBar = JsonArrayInsert(jTopBar, NuiSpacer());
    jTopBar = JsonArrayInsert(jTopBar, jClose);

    json jGrp = NuiGroup(AbsBuildMainView(oPC), FALSE, NUI_SCROLLBARS_NONE);
    jGrp = NuiId(jGrp, ABS_GRP_CONTENT);

    json jRootCols = JsonArray();
    jRootCols = JsonArrayInsert(jRootCols, NuiRow(jTopBar));
    jRootCols = JsonArrayInsert(jRootCols, jGrp);
    json jRoot = NuiCol(jRootCols);

    json jWin = NuiWindow(jRoot,
        JsonBool(FALSE),
        NuiBind(ABS_BIND_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE));

    int nToken = NuiCreate(oPC, jWin, ABS_WINDOW, ABS_EV_SCRIPT);
    NuiSetBind(oPC, nToken, ABS_BIND_WIN_GEOM, jGeom);
    AbsFeedMain(oPC, nToken);
}

// ================================================================
// Feed — populate all binds from current player state
// ================================================================

void AbsFeedMain(object oPC, int nToken)
{
    string sUuid = GetObjectUUID(oPC);

    int nTotalMarks = 0;
    int i;
    for(i = 0; i < ABS_SIN_COUNT; i++)
    {
        int nMarks = AbsGetMarks(sUuid, i);
        int nTier  = AbsGetTier(nMarks);
        nTotalMarks += nMarks;

        string sSfx = IntToString(i);
        NuiSetBind(oPC, nToken, ABS_BIND_SIN_NAME  + sSfx, JsonString(AbsSinName(i)));
        NuiSetBind(oPC, nToken, ABS_BIND_SIN_MARKS + sSfx,
                   JsonString(IntToString(nMarks) + " mk."));
        NuiSetBind(oPC, nToken, ABS_BIND_SIN_TIER  + sSfx, JsonString(AbsTierLabel(nTier)));
        NuiSetBind(oPC, nToken, ABS_BIND_SIN_DESC  + sSfx, JsonString(AbsSinDesc(i, nTier)));
        NuiSetBind(oPC, nToken, ABS_BIND_SIN_COLOR + sSfx, AbsSinColor(nTier));
    }

    // Purity percentage (caps at 24 marks for the 0% floor)
    int nCapMarks = nTotalMarks > 24 ? 24 : nTotalMarks;
    int nPurity   = 100 - (nCapMarks * 100 / 24);
    NuiSetBind(oPC, nToken, ABS_BIND_PURITY,
               JsonString("Czystosc duszy: " + IntToString(nPurity) + "%  ("
                          + IntToString(nTotalMarks) + " lacznych piety)"));

    // Active penance
    int nPenId   = AbsGetActivePenanceId(sUuid);
    SetLocalInt(oPC, ABS_LVAR_PEN_ID, nPenId);
    json jPen    = AbsGetPenance(nPenId);
    int bHasPen  = (JsonGetType(jPen) != JSON_TYPE_NULL);
    int bHasSin  = (nTotalMarks > 0);

    NuiSetBind(oPC, nToken, ABS_BIND_PEN_DESC, JsonString(AbsPenanceDesc(jPen)));

    int nAlmsCost = AbsPenanceAlmsCost(jPen);
    NuiSetBind(oPC, nToken, ABS_BIND_ALMS_LBL,
               JsonString("Ofiaruj " + IntToString(nAlmsCost) + " sz. zlota"));

    // Service button enabled only when service penance is active and kills sufficient
    int bIsService = bHasPen &&
                     (JsonGetInt(JsonObjectGet(jPen, "penance_type")) == ABS_PENANCE_SERVICE);
    int bServDone  = bIsService &&
                     (JsonGetInt(JsonObjectGet(jPen, "amount_done")) >=
                      JsonGetInt(JsonObjectGet(jPen, "amount_req")));

    string sSrvProg = "";
    if(bIsService)
        sSrvProg = "Postep sluzby: " +
                   IntToString(JsonGetInt(JsonObjectGet(jPen, "amount_done"))) + " / " +
                   IntToString(JsonGetInt(JsonObjectGet(jPen, "amount_req"))) + " wrogow pokonanych.";

    NuiSetBind(oPC, nToken, ABS_BIND_SERVICE_PROG, JsonString(sSrvProg));
    NuiSetBind(oPC, nToken, ABS_BIND_CONFESS_ENA,  JsonBool(bHasSin && !bHasPen));
    NuiSetBind(oPC, nToken, ABS_BIND_ALMS_ENA,     JsonBool(bHasPen && nAlmsCost > 0));
    NuiSetBind(oPC, nToken, ABS_BIND_SERVICE_ENA,  JsonBool(bServDone));
}

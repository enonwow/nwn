#include "lib_nui"
#include "sql_cut"
#include "lib_cut_def"

void FeedCutWindow(object oPC, int nToken);
void CutTick(object oPC, int nSession);

void CutFloat(object oPC, string sMsg)
{
    string sFull = "[Szare Palce] " + sMsg;
    FloatingTextStringOnCreature(sFull, oPC, FALSE, FALSE);
    SendMessageToPC(oPC, sFull);
}

void CutSetLog(object oPC, string sMsg)
{
    SetLocalString(oPC, CUT_LVAR_LOG, sMsg);
}

// ----------------------------------------------------------------
// Rank
// ----------------------------------------------------------------

int CutRankLiftsReq(int nRank)
{
    switch(nRank)
    {
        case 1: return 5;
        case 2: return 15;
        case 3: return 35;
    }
    return 0;
}

int CutRankFromLifts(int nLifts)
{
    int nRank = 0;
    int i;
    for(i = 1; i < CUT_RANK_COUNT; i++)
    {
        if(nLifts >= CutRankLiftsReq(i)) nRank = i;
    }
    return nRank;
}

string CutRankName(int nRank)
{
    switch(nRank)
    {
        case 0: return "Ciura";
        case 1: return "Kieszonkowiec";
        case 2: return "Szczur Rynsztoka";
        case 3: return "Cien Bractwa";
    }
    return "Nieznany";
}

int CutGetRank(object oPC)
{
    return CutRankFromLifts(CutDbGetInt(oPC, "lifts_ok"));
}

// ----------------------------------------------------------------
// Difficulty
// ----------------------------------------------------------------

int CutThiefPower(object oPC)
{
    int nPower = GetSkillRank(SKILL_PICK_POCKET, oPC) + CutGetRank(oPC) * 2;
    if(GetIsNight()) nPower += 3;
    return nPower;
}

int CutVictimAlert(object oPC, object oTarget)
{
    int nAlert = GetHitDice(oTarget) + GetSkillRank(SKILL_SPOT, oTarget);
    nAlert += CutGetHeat(oPC) / 10;
    nAlert += CutGetAlarm(GetTag(GetArea(oTarget))) / 10;
    return nAlert;
}

int CutZoneHalfWidth(int nPower, int nAlert)
{
    int nHalf = 2 + (nPower - nAlert) / 5;
    if(nHalf < 2) nHalf = 2;
    if(nHalf > 7) nHalf = 7;
    return nHalf;
}

// ----------------------------------------------------------------
// Track rects
// ----------------------------------------------------------------

json CutCellRect(object oPC, int nStart, int nCells)
{
    float fCell = GetNuiScaleDimension(oPC, CUT_TRACK_PX) / IntToFloat(CUT_TRACK_LEN);
    return NuiRect(IntToFloat(nStart) * fCell, 0.0,
        IntToFloat(nCells) * fCell, GetNuiScaleDimension(oPC, CUT_TRACK_PH));
}

void CutFeedTrack(object oPC, int nToken)
{
    int nZone = GetLocalInt(oPC, CUT_LVAR_ZONE);
    int nHalf = GetLocalInt(oPC, CUT_LVAR_ZONE_W);
    int nPos  = GetLocalInt(oPC, CUT_LVAR_POS);
    NuiSetBind(oPC, nToken, CUT_BIND_ZONE_RECT, CutCellRect(oPC, nZone - nHalf, nHalf * 2 + 1));
    NuiSetBind(oPC, nToken, CUT_BIND_CURSOR_RECT, CutCellRect(oPC, nPos, 1));
}

void CutNewZone(object oPC)
{
    int nHalf = GetLocalInt(oPC, CUT_LVAR_ZONE_W);
    int nSpan = CUT_TRACK_LEN - 2 * nHalf - 1;
    SetLocalInt(oPC, CUT_LVAR_ZONE, nHalf + Random(nSpan));
}

// ----------------------------------------------------------------
// Fence goods
// ----------------------------------------------------------------

int CutIsLoot(object oItem)
{
    return GetStringLeft(GetTag(oItem), GetStringLength(CUT_LOOT_TAG_PREFIX)) == CUT_LOOT_TAG_PREFIX;
}

int CutLootCount(object oPC)
{
    int nCount = 0;
    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem))
    {
        if(CutIsLoot(oItem)) nCount++;
        oItem = GetNextItemInInventory(oPC);
    }
    return nCount;
}

int CutLootValue(object oPC)
{
    int nValue = 0;
    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem))
    {
        if(CutIsLoot(oItem)) nValue += GetLocalInt(oItem, CUT_LVAR_VALUE);
        oItem = GetNextItemInInventory(oPC);
    }
    return nValue;
}

string CutTrinketName(int nTier, int nRoll)
{
    string sName;
    if(nTier == 0)
    {
        switch(nRoll % 4)
        {
            case 0: sName = "Cynowy medalion"; break;
            case 1: sName = "Koscany grzebien"; break;
            case 2: sName = "Zatluszczony kiesel"; break;
            default: sName = "Wytarta moneta pogrzebowa"; break;
        }
    }
    else if(nTier == 1)
    {
        switch(nRoll % 4)
        {
            case 0: sName = "Srebrny sygnet z wytartym herbem"; break;
            case 1: sName = "Zegarek z martwego krasnoluda"; break;
            case 2: sName = "Sznur perel o ciemnym polysku"; break;
            default: sName = "Flakonik pachnacy grobem"; break;
        }
    }
    else
    {
        switch(nRoll % 4)
        {
            case 0: sName = "Pieczec ze zlotego laurowca"; break;
            case 1: sName = "Rubin krwawy jak swieza rana"; break;
            case 2: sName = "Relikwiarz z palcem swietego"; break;
            default: sName = "Brosza rodu, ktory wygasl"; break;
        }
    }
    return sName;
}

void CutCreateTrinket(object oPC, object oTarget)
{
    int nHD   = GetHitDice(oTarget);
    int nTier = nHD <= 5 ? 0 : (nHD <= 12 ? 1 : 2);
    int nRoll = Random(100);

    object oItem = CreateItemOnObject(CUT_LOOT_BLUEPRINT, oPC);
    if(!GetIsObjectValid(oItem)) return;

    SetName(oItem, CutTrinketName(nTier, nRoll));
    SetTag(oItem, CUT_LOOT_TAG_PREFIX + IntToString(nTier));
    SetIdentified(oItem, TRUE);
    SetLocalInt(oItem, CUT_LVAR_VALUE, (10 + Random(20 * nHD + 10)) * (nTier + 1));
    CutFloat(oPC, "W dloni masz cos blyszczacego: " + GetName(oItem) + ".");
}

void CutSellLoot(object oPC)
{
    if(CutGetHeat(oPC) >= CUT_HEAT_FENCE_MAX)
    {
        CutSetLog(oPC, "Paser mruzy oczy: \"Za goraco wokol ciebie. Wroc, gdy ucichnie.\"");
        return;
    }

    int nGross = 0;
    int nCount = 0;
    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem))
    {
        object oNext = GetNextItemInInventory(oPC);
        if(CutIsLoot(oItem))
        {
            nGross += GetLocalInt(oItem, CUT_LVAR_VALUE);
            nCount++;
            DestroyObject(oItem);
        }
        oItem = oNext;
    }

    if(nCount == 0)
    {
        CutSetLog(oPC, "Nie masz niczego, co paser chcialby ogladac.");
        return;
    }

    int nPay   = nGross * (50 + CutGetRank(oPC) * 8) / 100;
    int nTithe = nPay * CUT_FENCE_TITHE_PCT / 100;
    int nNet   = nPay - nTithe;
    GiveGoldToCreature(oPC, nNet);
    CutDbAddInt(oPC, "gold_fenced", nNet);

    CutSetLog(oPC, "Paser odlicza " + IntToString(nNet) + " zlota za " + IntToString(nCount)
        + " fantow. Bractwo zabiera dziesiecine: " + IntToString(nTithe) + ".");
}

// ----------------------------------------------------------------
// Session
// ----------------------------------------------------------------

void CutEndSession(object oPC)
{
    SetLocalInt(oPC, CUT_LVAR_STAGE, 0);
    SetLocalInt(oPC, CUT_LVAR_SESSION, GetLocalInt(oPC, CUT_LVAR_SESSION) + 1);
    DeleteLocalObject(oPC, CUT_LVAR_TARGET);
}

void CutRefresh(object oPC)
{
    int nToken = NuiFindWindow(oPC, CUT_WINDOW);
    if(nToken != 0) FeedCutWindow(oPC, nToken);
}

void CutAlertGuards(object oPC, object oTarget)
{
    AssignCommand(oTarget, SpeakString("Zlodziej! Trzymac go! Straz!"));

    object oGuard = GetFirstObjectInShape(SHAPE_SPHERE, CUT_GUARD_RADIUS, GetLocation(oTarget), FALSE, OBJECT_TYPE_CREATURE);
    while(GetIsObjectValid(oGuard))
    {
        if(!GetIsPC(oGuard) && GetLocalInt(oGuard, CUT_LVAR_IS_GUARD) && !GetIsDead(oGuard))
        {
            SetIsTemporaryEnemy(oPC, oGuard, TRUE, CUT_GUARD_HUNT_S);
            AssignCommand(oGuard, ActionAttack(oPC));
        }
        oGuard = GetNextObjectInShape(SHAPE_SPHERE, CUT_GUARD_RADIUS, GetLocation(oTarget), FALSE, OBJECT_TYPE_CREATURE);
    }
}

void CutCaught(object oPC, object oTarget)
{
    string sArea = GetTag(GetArea(oPC));

    CutDbAddInt(oPC, "caught", 1);
    CutAddHeat(oPC, CUT_HEAT_CAUGHT);
    CutAddAlarm(sArea, CUT_ALARM_CAUGHT);

    int nFine = GetHitDice(oPC) * 10;
    if(nFine > GetGold(oPC)) nFine = GetGold(oPC);
    if(nFine > 0) TakeGoldFromCreature(nFine, oPC, TRUE);

    CutAlertGuards(oPC, oTarget);
    CutEndSession(oPC);
    CutSetLog(oPC, "Dlon zamyka sie na twoim nadgarstku! Tlum rozstepuje sie, zaczyna sie poscig. Tracisz "
        + IntToString(nFine) + " zlota w szamotaninie.");
    CutFloat(oPC, "Zlapany na goracym uczynku!");
}

void CutSuccess(object oPC, object oTarget)
{
    int nRankBefore = CutGetRank(oPC);
    int nHD   = GetHitDice(oTarget);
    if(nHD < 1) nHD = 1;

    int nGold = (8 + Random(8 * nHD + 1)) * (100 + nRankBefore * 25) / 100;
    GiveGoldToCreature(oPC, nGold);

    CutDbAddInt(oPC, "lifts_ok", 1);
    CutDbAddInt(oPC, "gold_stolen", nGold);
    CutAddHeat(oPC, CUT_HEAT_LIFT);
    CutMarkVictim(oPC, GetObjectUUID(oTarget));

    string sLog = "Sakiewka znika w twoim rekawie. " + IntToString(nGold) + " zlota. Ofiara nic nie czuje.";
    if(Random(100) < CUT_LOOT_CHANCE_PCT) CutCreateTrinket(oPC, oTarget);

    int nRankAfter = CutGetRank(oPC);
    if(nRankAfter > nRankBefore)
    {
        sLog += " Bractwo kiwa glowa: jestes teraz - " + CutRankName(nRankAfter) + ".";
        CutFloat(oPC, "Awans w Bractwie: " + CutRankName(nRankAfter) + "!");
    }

    CutEndSession(oPC);
    CutSetLog(oPC, sLog);
}

void CutAbort(object oPC, string sReason)
{
    CutEndSession(oPC);
    CutSetLog(oPC, sReason);
    CutRefresh(oPC);
}

void CutStartSession(object oPC, object oTarget)
{
    int nPower = CutThiefPower(oPC);
    int nAlert = CutVictimAlert(oPC, oTarget);

    SetLocalObject(oPC, CUT_LVAR_TARGET, oTarget);
    SetLocalInt(oPC, CUT_LVAR_STAGE, 1);
    SetLocalInt(oPC, CUT_LVAR_SUSP, 0);
    SetLocalInt(oPC, CUT_LVAR_POS, 0);
    SetLocalInt(oPC, CUT_LVAR_DIR, 1);
    SetLocalInt(oPC, CUT_LVAR_ZONE_W, CutZoneHalfWidth(nPower, nAlert));
    SetLocalInt(oPC, CUT_LVAR_SPEED, nAlert - nPower > 6 ? 2 : 1);
    CutNewZone(oPC);

    int nSession = GetLocalInt(oPC, CUT_LVAR_SESSION) + 1;
    SetLocalInt(oPC, CUT_LVAR_SESSION, nSession);

    CutSetLog(oPC, "Zblizasz sie do " + GetName(oTarget) + ". Wstrzymaj oddech i wybierz moment.");
    CutRefresh(oPC);
    DelayCommand(CUT_TICK_S, CutTick(oPC, nSession));
}

void CutTick(object oPC, int nSession)
{
    if(!GetIsObjectValid(oPC)) return;
    if(GetLocalInt(oPC, CUT_LVAR_SESSION) != nSession) return;
    if(GetLocalInt(oPC, CUT_LVAR_STAGE) == 0) return;

    int nToken = NuiFindWindow(oPC, CUT_WINDOW);
    if(nToken == 0)
    {
        CutEndSession(oPC);
        return;
    }

    object oTarget = GetLocalObject(oPC, CUT_LVAR_TARGET);
    if(!GetIsObjectValid(oTarget) || GetIsDead(oTarget)
        || GetArea(oTarget) != GetArea(oPC)
        || GetDistanceBetween(oPC, oTarget) > CUT_MAX_RANGE + 1.5)
    {
        CutAbort(oPC, "Cel zniknal ci z oczu. Moment minal.");
        return;
    }

    int nPos = GetLocalInt(oPC, CUT_LVAR_POS);
    int nDir = GetLocalInt(oPC, CUT_LVAR_DIR);
    nPos += nDir * GetLocalInt(oPC, CUT_LVAR_SPEED);
    if(nPos >= CUT_TRACK_LEN - 1)
    {
        nPos = CUT_TRACK_LEN - 1;
        nDir = -1;
    }
    else if(nPos <= 0)
    {
        nPos = 0;
        nDir = 1;
    }
    SetLocalInt(oPC, CUT_LVAR_POS, nPos);
    SetLocalInt(oPC, CUT_LVAR_DIR, nDir);

    NuiSetBind(oPC, nToken, CUT_BIND_CURSOR_RECT, CutCellRect(oPC, nPos, 1));
    DelayCommand(CUT_TICK_S, CutTick(oPC, nSession));
}

string CutStageName(int nStage)
{
    switch(nStage)
    {
        case 1: return "Namierz sakiewke";
        case 2: return "Podetnij rzemien";
        case 3: return "Wysun lup z fald";
    }
    return "";
}

void CutStrike(object oPC)
{
    int nStage = GetLocalInt(oPC, CUT_LVAR_STAGE);
    if(nStage == 0) return;

    object oTarget = GetLocalObject(oPC, CUT_LVAR_TARGET);
    int nOff = GetLocalInt(oPC, CUT_LVAR_POS) - GetLocalInt(oPC, CUT_LVAR_ZONE);
    if(nOff < 0) nOff = -nOff;

    if(nOff <= GetLocalInt(oPC, CUT_LVAR_ZONE_W))
    {
        nStage++;
        if(nStage > CUT_STAGE_COUNT)
        {
            CutSuccess(oPC, oTarget);
        }
        else
        {
            SetLocalInt(oPC, CUT_LVAR_STAGE, nStage);
            CutNewZone(oPC);
            CutSetLog(oPC, "Palce slizgaja sie bezszelestnie. Teraz: " + CutStageName(nStage) + ".");
        }
    }
    else
    {
        int nSusp = GetLocalInt(oPC, CUT_LVAR_SUSP) + CUT_SUSP_PER_MISS;
        SetLocalInt(oPC, CUT_LVAR_SUSP, nSusp);
        CutAddHeat(oPC, CUT_HEAT_MISS);

        if(nSusp >= CUT_SUSP_MAX)
        {
            CutCaught(oPC, oTarget);
        }
        else
        {
            CutNewZone(oPC);
            CutSetLog(oPC, "Material zaszelescil. " + GetName(oTarget) + " zerka przez ramie...");
        }
    }
    CutRefresh(oPC);
}

void CutWalkAway(object oPC)
{
    if(GetLocalInt(oPC, CUT_LVAR_STAGE) == 0) return;
    CutAbort(oPC, "Cofasz reke i wtapiasz sie w tlum. Nikt nic nie zauwazyl.");
}

// ----------------------------------------------------------------
// Targeting
// ----------------------------------------------------------------

void CutBeginTargeting(object oPC)
{
    if(GetLocalInt(oPC, CUT_LVAR_STAGE) != 0) return;

    if(CutGetAlarm(GetTag(GetArea(oPC))) >= CUT_ALARM_LOCKDOWN)
    {
        CutSetLog(oPC, "Straz stoi na kazdym rogu. Dzis te ulice sa dla ciebie zamkniete.");
        CutRefresh(oPC);
        return;
    }

    CutSetLog(oPC, "Wskaz ofiare. Podejdz na odleglosc wyciagnietej reki.");
    CutRefresh(oPC);
    EnterTargetingMode(oPC, OBJECT_TYPE_CREATURE);
}

void CutOnPlayerTarget(object oPC)
{
    object oTarget = GetTargetingModeSelectedObject();
    if(!GetIsObjectValid(oTarget)) return;

    string sWhy = "";
    if(oTarget == oPC || GetIsPC(oTarget) || GetIsDead(oTarget))
        sWhy = "Tego nie obrabujesz.";
    else if(GetIsEnemy(oTarget, oPC) || GetIsInCombat(oPC))
        sWhy = "Za pozno na subtelnosci - ten juz cie widzi.";
    else if(GetArea(oTarget) != GetArea(oPC) || GetDistanceBetween(oPC, oTarget) > CUT_MAX_RANGE)
        sWhy = "Za daleko. Zblizyc sie trzeba, nim sie zaryzykuje.";
    else if(CutVictimOnCooldown(oPC, GetObjectUUID(oTarget)))
        sWhy = "Ta kieszen juz oproznilas. Poczekaj, az sie napelni.";

    if(sWhy != "")
    {
        CutSetLog(oPC, sWhy);
        CutRefresh(oPC);
        return;
    }

    CutStartSession(oPC, oTarget);
}

// ----------------------------------------------------------------
// Window
// ----------------------------------------------------------------

json CutHeader(object oPC, string sBindOrText, int bBind, float fH)
{
    json jLbl;
    if(bBind) jLbl = NuiLabel(NuiBind(sBindOrText), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    else      jLbl = NuiLabel(JsonString(sBindOrText), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    return NuiHeight(jLbl, GetNuiScaleDimension(oPC, fH));
}

json CutButton(object oPC, string sText, string sId, string sEnaBind, float fW)
{
    json jBtn = NuiId(NuiButton(JsonString(sText)), sId);
    jBtn = NuiEnabled(jBtn, NuiBind(sEnaBind));
    jBtn = NuiWidth(jBtn, GetNuiScaleDimension(oPC, fW));
    return NuiHeight(jBtn, GetNuiScaleDimension(oPC, 30.0));
}

json CutBuildTrack(object oPC)
{
    json jDl = JsonArray();
    jDl = JsonArrayInsert(jDl, NuiDrawListRect(JsonBool(TRUE), NuiColor(28, 24, 22),
        JsonBool(TRUE), JsonFloat(1.0), CutCellRect(oPC, 0, CUT_TRACK_LEN)));
    jDl = JsonArrayInsert(jDl, NuiDrawListRect(NuiBind(CUT_BIND_TRACK_VIS), NuiColor(120, 40, 40),
        JsonBool(TRUE), JsonFloat(1.0), NuiBind(CUT_BIND_ZONE_RECT)));
    jDl = JsonArrayInsert(jDl, NuiDrawListRect(NuiBind(CUT_BIND_TRACK_VIS), NuiColor(225, 215, 185),
        JsonBool(TRUE), JsonFloat(1.0), NuiBind(CUT_BIND_CURSOR_RECT)));

    json jSpacer = NuiWidth(NuiHeight(NuiSpacer(), GetNuiScaleDimension(oPC, CUT_TRACK_PH)),
        GetNuiScaleDimension(oPC, CUT_TRACK_PX));
    return NuiDrawList(jSpacer, JsonBool(FALSE), jDl);
}

void CreateCutWindow(object oPC, int bFence)
{
    SetLocalInt(oPC, CUT_LVAR_FENCE, bFence);

    int nExisting = NuiFindWindow(oPC, CUT_WINDOW);
    if(nExisting != 0)
    {
        FeedCutWindow(oPC, nExisting);
        return;
    }

    CutCreateCharTables(oPC);
    DeleteLocalString(oPC, CUT_LVAR_LOG);

    float fW = GetNuiScaleDimension(oPC, CUT_W);
    float fH = GetNuiScaleDimension(oPC, CUT_H);

    json jClose = NuiId(NuiButton(JsonString("X")), CUT_BTN_CLOSE);
    jClose = NuiWidth(jClose, GetNuiScaleDimension(oPC, 35.0));
    jClose = NuiHeight(jClose, GetNuiScaleDimension(oPC, 30.0));

    json jTopRow = JsonArray();
    jTopRow = JsonArrayInsert(jTopRow, CutHeader(oPC, CUT_BIND_TITLE, TRUE, 30.0));
    jTopRow = JsonArrayInsert(jTopRow, NuiSpacer());
    jTopRow = JsonArrayInsert(jTopRow, jClose);

    json jHeat = NuiProgress(NuiBind(CUT_BIND_HEAT_PROG));
    jHeat = NuiStyleForegroundColor(jHeat, NuiBind(CUT_BIND_HEAT_COL));
    jHeat = NuiWidth(jHeat, GetNuiScaleDimension(oPC, 240.0));
    jHeat = NuiHeight(jHeat, GetNuiScaleDimension(oPC, 20.0));

    json jHeatRow = JsonArray();
    jHeatRow = JsonArrayInsert(jHeatRow, NuiWidth(CutHeader(oPC, CUT_BIND_HEAT_LBL, TRUE, 22.0),
        GetNuiScaleDimension(oPC, 220.0)));
    jHeatRow = JsonArrayInsert(jHeatRow, jHeat);

    json jSusp = NuiProgress(NuiBind(CUT_BIND_SUSP_PROG));
    jSusp = NuiStyleForegroundColor(jSusp, NuiColor(200, 150, 60));
    jSusp = NuiWidth(jSusp, GetNuiScaleDimension(oPC, 240.0));
    jSusp = NuiHeight(jSusp, GetNuiScaleDimension(oPC, 18.0));

    json jSuspRow = JsonArray();
    jSuspRow = JsonArrayInsert(jSuspRow, NuiWidth(CutHeader(oPC, CUT_BIND_SUSP_LBL, TRUE, 22.0),
        GetNuiScaleDimension(oPC, 220.0)));
    jSuspRow = JsonArrayInsert(jSuspRow, jSusp);

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());
    jBtnRow = JsonArrayInsert(jBtnRow, CutButton(oPC, "Wybierz ofiare", CUT_BTN_PICK, CUT_BIND_PICK_ENA, 130.0));
    jBtnRow = JsonArrayInsert(jBtnRow, CutButton(oPC, "Teraz!", CUT_BTN_STRIKE, CUT_BIND_STRIKE_ENA, 110.0));
    jBtnRow = JsonArrayInsert(jBtnRow, CutButton(oPC, "Odejdz", CUT_BTN_WALK, CUT_BIND_WALK_ENA, 110.0));
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());

    json jTrackRow = JsonArray();
    jTrackRow = JsonArrayInsert(jTrackRow, NuiSpacer());
    jTrackRow = JsonArrayInsert(jTrackRow, CutBuildTrack(oPC));
    jTrackRow = JsonArrayInsert(jTrackRow, NuiSpacer());

    json jStreet = JsonArray();
    jStreet = JsonArrayInsert(jStreet, CutHeader(oPC, CUT_BIND_TARGET, TRUE, 24.0));
    jStreet = JsonArrayInsert(jStreet, CutHeader(oPC, CUT_BIND_STAGE, TRUE, 24.0));
    jStreet = JsonArrayInsert(jStreet, NuiRow(jTrackRow));
    jStreet = JsonArrayInsert(jStreet, NuiRow(jSuspRow));
    jStreet = JsonArrayInsert(jStreet, NuiRow(jBtnRow));
    json jStreetGrp = NuiVisible(NuiGroup(NuiCol(jStreet), FALSE, NUI_SCROLLBARS_NONE),
        NuiBind(CUT_BIND_STREET_VIS));

    json jSell = CutButton(oPC, "Sprzedaj lup", CUT_BTN_SELL, CUT_BIND_SELL_ENA, 180.0);
    json jSellRow = JsonArray();
    jSellRow = JsonArrayInsert(jSellRow, NuiSpacer());
    jSellRow = JsonArrayInsert(jSellRow, jSell);
    jSellRow = JsonArrayInsert(jSellRow, NuiSpacer());

    json jFence = JsonArray();
    jFence = JsonArrayInsert(jFence, CutHeader(oPC, CUT_BIND_FENCE_LBL, TRUE, 70.0));
    jFence = JsonArrayInsert(jFence, NuiRow(jSellRow));
    json jFenceGrp = NuiVisible(NuiGroup(NuiCol(jFence), FALSE, NUI_SCROLLBARS_NONE),
        NuiBind(CUT_BIND_FENCE_VIS));

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiRow(jTopRow));
    jCol = JsonArrayInsert(jCol, CutHeader(oPC, CUT_BIND_RANK_LBL, TRUE, 24.0));
    jCol = JsonArrayInsert(jCol, NuiRow(jHeatRow));
    jCol = JsonArrayInsert(jCol, jStreetGrp);
    jCol = JsonArrayInsert(jCol, jFenceGrp);
    jCol = JsonArrayInsert(jCol, CutHeader(oPC, CUT_BIND_LOG, TRUE, 60.0));
    jCol = JsonArrayInsert(jCol, CutHeader(oPC, CUT_BIND_STATS_LBL, TRUE, 24.0));

    json jNui = NuiWindow(NuiCol(jCol),
        JsonBool(FALSE), NuiBind(WINDOW_GEOMETRY),
        JsonBool(FALSE), JsonBool(FALSE),
        JsonBool(FALSE), JsonBool(TRUE), JsonBool(FALSE));

    int nTk = NuiCreate(oPC, jNui, CUT_WINDOW, CUT_EV_SCRIPT);
    NuiSetBind(oPC, nTk, WINDOW_GEOMETRY, NuiRect(-1.0, -1.0, fW, fH));
    NuiSetBind(oPC, nTk, CUT_BIND_TITLE, JsonString(bFence ? "Paser z Zaulka Wisielcow" : "Bractwo Szarych Palcow"));

    FeedCutWindow(oPC, nTk);
}

json CutHeatColor(int nHeat)
{
    if(nHeat >= 70) return NuiColor(190, 40, 40);
    if(nHeat >= 35) return NuiColor(220, 150, 40);
    return NuiColor(110, 150, 120);
}

string CutHeatText(int nHeat)
{
    if(nHeat >= 70) return "Poszukiwany: wszyscy znaja twoja twarz";
    if(nHeat >= 35) return "Podejrzany: straz ma cie na oku";
    if(nHeat > 0)   return "Ostroznie: ktos cie pamieta";
    return "Czysty: nikt cie nie zna";
}

void FeedCutWindow(object oPC, int nToken)
{
    int bFence  = GetLocalInt(oPC, CUT_LVAR_FENCE);
    int nStage  = GetLocalInt(oPC, CUT_LVAR_STAGE);
    int nLifts  = CutDbGetInt(oPC, "lifts_ok");
    int nRank   = CutRankFromLifts(nLifts);
    int nHeat   = CutGetHeat(oPC);

    string sRank = "Ranga: " + CutRankName(nRank) + "  (udane kradzieze: " + IntToString(nLifts) + ")";
    if(nRank + 1 < CUT_RANK_COUNT)
        sRank += " - nastepna ranga po " + IntToString(CutRankLiftsReq(nRank + 1));
    NuiSetBind(oPC, nToken, CUT_BIND_RANK_LBL, JsonString(sRank));

    NuiSetBind(oPC, nToken, CUT_BIND_HEAT_LBL, JsonString(CutHeatText(nHeat)));
    NuiSetBind(oPC, nToken, CUT_BIND_HEAT_PROG, JsonFloat(IntToFloat(nHeat) / CUT_HEAT_MAX));
    NuiSetBind(oPC, nToken, CUT_BIND_HEAT_COL, CutHeatColor(nHeat));

    NuiSetBind(oPC, nToken, CUT_BIND_STREET_VIS, JsonBool(!bFence));
    NuiSetBind(oPC, nToken, CUT_BIND_FENCE_VIS, JsonBool(bFence));
    NuiSetBind(oPC, nToken, CUT_BIND_TRACK_VIS, JsonBool(nStage > 0));

    object oTarget = GetLocalObject(oPC, CUT_LVAR_TARGET);
    string sTarget = "Nikogo nie obserwujesz.";
    if(nStage > 0 && GetIsObjectValid(oTarget)) sTarget = "Ofiara: " + GetName(oTarget);
    NuiSetBind(oPC, nToken, CUT_BIND_TARGET, JsonString(sTarget));
    NuiSetBind(oPC, nToken, CUT_BIND_STAGE, JsonString(nStage > 0
        ? "Etap " + IntToString(nStage) + "/" + IntToString(CUT_STAGE_COUNT) + ": " + CutStageName(nStage)
        : "Wybierz ofiare i podejdz blisko."));

    int nSusp = GetLocalInt(oPC, CUT_LVAR_SUSP);
    NuiSetBind(oPC, nToken, CUT_BIND_SUSP_LBL, JsonString("Czujnosc ofiary: " + IntToString(nSusp) + " / " + IntToString(CUT_SUSP_MAX)));
    NuiSetBind(oPC, nToken, CUT_BIND_SUSP_PROG, JsonFloat(IntToFloat(nSusp) / CUT_SUSP_MAX));

    NuiSetBind(oPC, nToken, CUT_BIND_PICK_ENA, JsonBool(nStage == 0));
    NuiSetBind(oPC, nToken, CUT_BIND_STRIKE_ENA, JsonBool(nStage > 0));
    NuiSetBind(oPC, nToken, CUT_BIND_WALK_ENA, JsonBool(nStage > 0));

    if(nStage > 0) CutFeedTrack(oPC, nToken);

    int nLoot = CutLootCount(oPC);
    int nPay  = CutLootValue(oPC) * (50 + nRank * 8) / 100 * (100 - CUT_FENCE_TITHE_PCT) / 100;
    NuiSetBind(oPC, nToken, CUT_BIND_FENCE_LBL, JsonString(nLoot > 0
        ? "Paser obraca fanty w palcach. Masz " + IntToString(nLoot) + " sztuk; da ci ok. "
            + IntToString(nPay) + " zlota po dziesieciny dla Bractwa."
        : "Paser skubie brode: \"Przynies cos blyszczacego, a pogadamy.\""));
    NuiSetBind(oPC, nToken, CUT_BIND_SELL_ENA, JsonBool(nLoot > 0));

    string sLog = GetLocalString(oPC, CUT_LVAR_LOG);
    if(sLog == "") sLog = "Pieczec Bractwa pulsuje slabo w ciemnosci. Czekaja na twoj ruch.";
    NuiSetBind(oPC, nToken, CUT_BIND_LOG, JsonString(sLog));

    NuiSetBind(oPC, nToken, CUT_BIND_STATS_LBL, JsonString("Zlapany: " + IntToString(CutDbGetInt(oPC, "caught"))
        + "  |  Ukradziono: " + IntToString(CutDbGetInt(oPC, "gold_stolen"))
        + " zl  |  Spieniezono: " + IntToString(CutDbGetInt(oPC, "gold_fenced")) + " zl"));
}

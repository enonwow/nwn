#include "lib_mine_def"

// ----------------------------------------------------------------
// State helpers
// ----------------------------------------------------------------

json MineGetState(object oPC)
{
    return GetLocalJson(oPC, MINE_LVAR_STATE);
}

void MineSetState(object oPC, json jState)
{
    SetLocalJson(oPC, MINE_LVAR_STATE, jState);
}

json MineArrSet(json jArr, int nIdx, int nVal)
{
    return JsonArraySet(jArr, nIdx, JsonInt(nVal));
}

int MineArrGet(json jArr, int nIdx)
{
    return JsonGetInt(JsonArrayGet(jArr, nIdx));
}

int MineIsHazard(int nType)
{
    return nType == MINE_CELL_GAS || nType == MINE_CELL_WEAK;
}

int MineAdjHazards(json jCells, int nIdx)
{
    int nCol = nIdx % MINE_COLS;
    int nRow = nIdx / MINE_COLS;
    int nCount = 0;
    int dR, dC;
    for(dR = -1; dR <= 1; dR++)
    {
        for(dC = -1; dC <= 1; dC++)
        {
            if(dR == 0 && dC == 0) continue;
            int nR = nRow + dR;
            int nC = nCol + dC;
            if(nR < 0 || nC < 0 || nC >= MINE_COLS || nR >= MINE_CELLS / MINE_COLS) continue;
            if(MineIsHazard(MineArrGet(jCells, nR * MINE_COLS + nC)))
                nCount++;
        }
    }
    return nCount;
}

string MineFormatWait(int nSeconds)
{
    int nMin = (nSeconds + 59) / 60;
    return IntToString(nMin) + " min";
}

// ----------------------------------------------------------------
// Vein generation
// ----------------------------------------------------------------

json MineScatter(json jCells, int nType, int nCount)
{
    int nPlaced = 0;
    int nGuard  = 0;
    while(nPlaced < nCount && nGuard < 200)
    {
        nGuard++;
        int nIdx = Random(MINE_CELLS);
        if(MineArrGet(jCells, nIdx) != MINE_CELL_ROCK) continue;
        jCells = MineArrSet(jCells, nIdx, nType);
        nPlaced++;
    }
    return jCells;
}

json MineBuildState(object oPC, object oVein)
{
    int nTier = GetLocalInt(oVein, MINE_VAR_TIER);
    if(nTier < 1) nTier = 1;
    if(nTier > 3) nTier = 3;
    int nLevel = MineGetLevel(oPC);

    json jCells = JsonArray();
    json jRev   = JsonArray();
    int i;
    for(i = 0; i < MINE_CELLS; i++)
    {
        jCells = JsonArrayInsert(jCells, JsonInt(MINE_CELL_ROCK));
        jRev   = JsonArrayInsert(jRev,   JsonInt(0));
    }

    jCells = MineScatter(jCells, MINE_CELL_GAS,  1 + nTier);
    jCells = MineScatter(jCells, MINE_CELL_WEAK, 2 + nTier);
    jCells = MineScatter(jCells, MINE_CELL_IRON, 5 - nTier);
    if(nTier >= 2) jCells = MineScatter(jCells, MINE_CELL_SILVER, nTier + 1);
    if(nTier >= 2) jCells = MineScatter(jCells, MINE_CELL_GEM, nTier - 1);

    int nWarn = -1;
    if(nLevel >= MINE_SEER_LEVEL)
    {
        int nGuard = 0;
        while(nWarn < 0 && nGuard < 100)
        {
            nGuard++;
            int nPick = Random(MINE_CELLS);
            if(MineIsHazard(MineArrGet(jCells, nPick))) nWarn = nPick;
        }
    }

    int nStamina = MINE_BASE_STAMINA + nLevel * MINE_STAMINA_PER_LVL;

    json jState = JsonObject();
    jState = JsonObjectSet(jState, "cells",  jCells);
    jState = JsonObjectSet(jState, "rev",    jRev);
    jState = JsonObjectSet(jState, "tier",   JsonInt(nTier));
    jState = JsonObjectSet(jState, "sta",    JsonInt(nStamina));
    jState = JsonObjectSet(jState, "stamax", JsonInt(nStamina));
    jState = JsonObjectSet(jState, "cave",   JsonInt(0));
    jState = JsonObjectSet(jState, "iron",   JsonInt(0));
    jState = JsonObjectSet(jState, "silver", JsonInt(0));
    jState = JsonObjectSet(jState, "gems",   JsonInt(0));
    jState = JsonObjectSet(jState, "mode",   JsonInt(0));
    jState = JsonObjectSet(jState, "warn",   JsonInt(nWarn));
    jState = JsonObjectSet(jState, "log",    JsonString("Skala milczy. Wsluchaj sie w jej echo, nim uderzysz."));
    return jState;
}

// ----------------------------------------------------------------
// UI
// ----------------------------------------------------------------

json MineBuildBar(object oPC, string sBind, string sLblBind)
{
    json jBar = NuiProgress(NuiBind(sBind));
    jBar = NuiHeight(jBar, MineScale(oPC, 18.0));
    json jLbl = NuiLabel(NuiBind(sLblBind), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jLbl = NuiWidth(jLbl, MineScale(oPC, 150.0));
    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, jLbl);
    jRow = JsonArrayInsert(jRow, jBar);
    return NuiRow(jRow);
}

json MineBuildView(object oPC)
{
    float fCell = MineScale(oPC, 72.0);
    float fBtnH = MineScale(oPC, 32.0);

    json jTitle = NuiLabel(NuiBind(MINE_BIND_TITLE), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiHeight(jTitle, fBtnH);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jTitle);
    jCol = JsonArrayInsert(jCol, MineBuildBar(oPC, MINE_BIND_STAMINA, MINE_BIND_STA_LBL));
    jCol = JsonArrayInsert(jCol, MineBuildBar(oPC, MINE_BIND_CAVE,    MINE_BIND_CAVE_LBL));

    int nRow, nCol;
    for(nRow = 0; nRow < MINE_CELLS / MINE_COLS; nRow++)
    {
        json jRow = JsonArray();
        jRow = JsonArrayInsert(jRow, NuiSpacer());
        for(nCol = 0; nCol < MINE_COLS; nCol++)
        {
            string sIdx = IntToString(nRow * MINE_COLS + nCol);
            json jBtn = NuiButton(NuiBind(MINE_BIND_CELL_TXT + sIdx));
            jBtn = NuiId(jBtn, MINE_BTN_CELL + sIdx);
            jBtn = NuiEnabled(jBtn, NuiBind(MINE_BIND_CELL_ENA + sIdx));
            jBtn = NuiStyleForegroundColor(jBtn, NuiBind(MINE_BIND_CELL_COL + sIdx));
            jBtn = NuiWidth(jBtn, fCell);
            jBtn = NuiHeight(jBtn, fCell * 0.8);
            jRow = JsonArrayInsert(jRow, jBtn);
        }
        jRow = JsonArrayInsert(jRow, NuiSpacer());
        jCol = JsonArrayInsert(jCol, NuiRow(jRow));
    }

    json jHaul = NuiLabel(NuiBind(MINE_BIND_HAUL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jHaul = NuiHeight(jHaul, fBtnH);
    jCol = JsonArrayInsert(jCol, jHaul);

    json jLog = NuiGroup(NuiText(NuiBind(MINE_BIND_LOG), FALSE), TRUE, NUI_SCROLLBARS_NONE);
    jLog = NuiHeight(jLog, MineScale(oPC, 60.0));
    jCol = JsonArrayInsert(jCol, jLog);

    json jMode = NuiButton(NuiBind(MINE_BIND_MODE_LBL));
    jMode = NuiId(jMode, MINE_BTN_MODE);
    jMode = NuiHeight(jMode, fBtnH);
    jMode = NuiTooltip(jMode, JsonString("Podpora rozbraja ukryte zagrozenie i obniza ryzyko zawalu, ale kosztuje sily. Postawiona na zlym polu zasypie zyle."));

    json jRetreat = NuiButton(JsonString("Wycofaj sie z urobkiem"));
    jRetreat = NuiId(jRetreat, MINE_BTN_RETREAT);
    jRetreat = NuiHeight(jRetreat, fBtnH);

    json jBot = JsonArray();
    jBot = JsonArrayInsert(jBot, jMode);
    jBot = JsonArrayInsert(jBot, jRetreat);
    jCol = JsonArrayInsert(jCol, NuiRow(jBot));

    return NuiCol(jCol);
}

string MineCellText(json jState, int nIdx)
{
    json jCells = JsonObjectGet(jState, "cells");
    int nRev  = MineArrGet(JsonObjectGet(jState, "rev"), nIdx);
    int nType = MineArrGet(jCells, nIdx);

    if(nRev == 0)
        return nIdx == JsonGetInt(JsonObjectGet(jState, "warn")) ? "(!)" : "?";
    if(nRev == 2)
        return "[#]";

    switch(nType)
    {
        case MINE_CELL_IRON:   return "Fe";
        case MINE_CELL_SILVER: return "Ag";
        case MINE_CELL_GEM:    return "*";
        case MINE_CELL_GAS:    return "GAZ";
        case MINE_CELL_WEAK:   return "!!";
    }
    int nAdj = MineAdjHazards(jCells, nIdx);
    return nAdj == 0 ? "." : IntToString(nAdj);
}

int MineCellColor(json jState, int nIdx)
{
    int nRev  = MineArrGet(JsonObjectGet(jState, "rev"), nIdx);
    int nType = MineArrGet(JsonObjectGet(jState, "cells"), nIdx);

    if(nRev == 0)
        return nIdx == JsonGetInt(JsonObjectGet(jState, "warn")) ? MINE_COL_DANGER : MINE_COL_HIDDEN;
    if(nRev == 2) return MINE_COL_SHORED;
    if(MineIsHazard(nType)) return MINE_COL_DANGER;
    if(nType == MINE_CELL_ROCK) return MINE_COL_ROCK;
    return MINE_COL_ORE;
}

void MineFeed(object oPC, int nToken)
{
    json jState = MineGetState(oPC);
    if(JsonGetType(jState) != JSON_TYPE_OBJECT) return;

    int nSta    = JsonGetInt(JsonObjectGet(jState, "sta"));
    int nStaMax = JsonGetInt(JsonObjectGet(jState, "stamax"));
    int nCave   = JsonGetInt(JsonObjectGet(jState, "cave"));
    if(nCave > 100) nCave = 100;

    NuiSetBind(oPC, nToken, MINE_BIND_STAMINA,  JsonFloat(IntToFloat(nSta) / IntToFloat(nStaMax)));
    NuiSetBind(oPC, nToken, MINE_BIND_STA_LBL,  JsonString("Sily: " + IntToString(nSta) + "/" + IntToString(nStaMax)));
    NuiSetBind(oPC, nToken, MINE_BIND_CAVE,     JsonFloat(IntToFloat(nCave) / 100.0));
    NuiSetBind(oPC, nToken, MINE_BIND_CAVE_LBL, JsonString("Zawal: " + IntToString(nCave) + "%"));
    NuiSetBind(oPC, nToken, MINE_BIND_HAUL,     JsonString("Urobek: zelazo " + IntToString(JsonGetInt(JsonObjectGet(jState, "iron")))
        + "  srebro " + IntToString(JsonGetInt(JsonObjectGet(jState, "silver")))
        + "  kamienie " + IntToString(JsonGetInt(JsonObjectGet(jState, "gems")))));
    NuiSetBind(oPC, nToken, MINE_BIND_LOG,      JsonString(JsonGetString(JsonObjectGet(jState, "log"))));
    NuiSetBind(oPC, nToken, MINE_BIND_MODE_LBL, JsonString(JsonGetInt(JsonObjectGet(jState, "mode")) == 0
        ? "Tryb: kucie (kilof)" : "Tryb: podporowanie (belki)"));

    json jRev = JsonObjectGet(jState, "rev");
    int i;
    for(i = 0; i < MINE_CELLS; i++)
    {
        string sIdx = IntToString(i);
        NuiSetBind(oPC, nToken, MINE_BIND_CELL_TXT + sIdx, JsonString(MineCellText(jState, i)));
        NuiSetBind(oPC, nToken, MINE_BIND_CELL_ENA + sIdx, JsonBool(MineArrGet(jRev, i) == 0));
        NuiSetBind(oPC, nToken, MINE_BIND_CELL_COL + sIdx, MineColor(MineCellColor(jState, i)));
    }
}

// ----------------------------------------------------------------
// Mechanics
// ----------------------------------------------------------------

json MineCascade(json jState, int nStart)
{
    json jCells = JsonObjectGet(jState, "cells");
    json jRev   = JsonObjectGet(jState, "rev");
    json jQueue = JsonArrayInsert(JsonArray(), JsonInt(nStart));
    int nHead = 0;

    while(nHead < JsonGetLength(jQueue))
    {
        int nIdx = MineArrGet(jQueue, nHead);
        nHead++;
        if(MineAdjHazards(jCells, nIdx) != 0) continue;

        int nCol = nIdx % MINE_COLS;
        int nRow = nIdx / MINE_COLS;
        int dR, dC;
        for(dR = -1; dR <= 1; dR++)
        {
            for(dC = -1; dC <= 1; dC++)
            {
                int nR = nRow + dR;
                int nC = nCol + dC;
                if(nR < 0 || nC < 0 || nC >= MINE_COLS || nR >= MINE_CELLS / MINE_COLS) continue;
                int nNext = nR * MINE_COLS + nC;
                if(MineArrGet(jRev, nNext) != 0) continue;
                if(MineArrGet(jCells, nNext) != MINE_CELL_ROCK) continue;
                jRev = MineArrSet(jRev, nNext, 1);
                jQueue = JsonArrayInsert(jQueue, JsonInt(nNext));
            }
        }
    }
    return JsonObjectSet(jState, "rev", jRev);
}

int MineStateInt(json jState, string sKey)
{
    return JsonGetInt(JsonObjectGet(jState, sKey));
}

json MineStateAdd(json jState, string sKey, int nDelta)
{
    return JsonObjectSet(jState, sKey, JsonInt(MineStateInt(jState, sKey) + nDelta));
}

void MineDamage(object oPC, int nAmount, int nDamageType)
{
    int nHp = GetCurrentHitPoints(oPC);
    if(nAmount >= nHp) nAmount = nHp - 1;
    if(nAmount <= 0) return;
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(nAmount, nDamageType), oPC);
}

void MineCloseWindow(object oPC, int nToken)
{
    DeleteLocalJson(oPC, MINE_LVAR_STATE);
    DeleteLocalObject(oPC, MINE_LVAR_VEIN);
    NuiDestroy(oPC, nToken);
}

void MineCollapse(object oPC, int nToken, json jState)
{
    object oVein = GetLocalObject(oPC, MINE_LVAR_VEIN);
    int nTier    = MineStateInt(jState, "tier");

    int nDmg = d6(2) * nTier;
    if(ReflexSave(oPC, 14 + nTier * 2) > 0) nDmg = nDmg / 2;
    MineDamage(oPC, nDmg, DAMAGE_TYPE_BLUDGEONING);

    int nSalvage = MineStateInt(jState, "iron") / 2;
    if(nSalvage > 0)
        CreateItemOnObject(MINE_RES_IRON, oPC, nSalvage);

    MineAddCollapse(oPC);
    if(GetIsObjectValid(oVein))
        MineSetVeinCooldown(GetTag(oVein), MINE_VEIN_COOLDOWN * 2);

    FloatingTextStringOnCreature("Strop jeczy i wali sie w dol! Zawal!", oPC, FALSE);
    SendMessageToPC(oPC, "[Kopalnia] Sklepienie runelo. Ocalales tylko polowe zelaza, reszta zostala pod gruzem.");
    MineCloseWindow(oPC, nToken);
}

void MineRetreat(object oPC, int nToken)
{
    json jState  = MineGetState(oPC);
    object oVein = GetLocalObject(oPC, MINE_LVAR_VEIN);
    if(JsonGetType(jState) != JSON_TYPE_OBJECT) return;

    int nTier   = MineStateInt(jState, "tier");
    int nLevel  = MineGetLevel(oPC);
    int nIron   = MineStateInt(jState, "iron");
    int nSilver = MineStateInt(jState, "silver");
    int nGems   = MineStateInt(jState, "gems");

    // A practised miner sometimes pulls more out of the same seam
    int nBonus = 0;
    int i;
    for(i = 0; i < nIron + nSilver + nGems; i++)
        if(Random(100) < nLevel * 4) nBonus++;
    if(nIron + nSilver + nGems > 0 && nBonus > 0)
        nIron += nBonus;

    if(nIron > 0)   CreateItemOnObject(MINE_RES_IRON,   oPC, nIron);
    if(nSilver > 0) CreateItemOnObject(MINE_RES_SILVER, oPC, nSilver);
    if(nGems > 0)   CreateItemOnObject(MINE_RES_GEM,    oPC, nGems);

    int nXp = nIron + nSilver * 3 + nGems * 8;
    if(nXp > 0)
    {
        MineAddProgress(oPC, nXp * nTier, nIron, nSilver, nGems, nTier);
        GiveXPToCreature(oPC, nXp * nTier * 5);
        SendMessageToPC(oPC, "[Kopalnia] Wynosisz na powierzchnie: zelazo " + IntToString(nIron)
            + ", srebro " + IntToString(nSilver) + ", kamienie " + IntToString(nGems) + ".");
        if(MineGetLevel(oPC) > nLevel)
            SendMessageToPC(oPC, "[Kopalnia] Twoje dlonie poznaly kamien lepiej. Rzemioslo gornika: poziom " + IntToString(MineGetLevel(oPC)) + ".");
    }
    else
        SendMessageToPC(oPC, "[Kopalnia] Wracasz z pustymi rekami. Gora nie oddala nic.");

    if(GetIsObjectValid(oVein))
        MineSetVeinCooldown(GetTag(oVein), MINE_VEIN_COOLDOWN);

    MineCloseWindow(oPC, nToken);
}

void MineCheckEnd(object oPC, int nToken)
{
    json jState = MineGetState(oPC);
    if(MineStateInt(jState, "cave") >= 100)
    {
        MineCollapse(oPC, nToken, jState);
        return;
    }
    if(MineStateInt(jState, "sta") <= 0)
    {
        SendMessageToPC(oPC, "[Kopalnia] Ramiona drza ze zmeczenia. Musisz wyjsc na powierzchnie.");
        MineRetreat(oPC, nToken);
        return;
    }
    MineFeed(oPC, nToken);
}

void MineStrike(object oPC, int nToken, int nIdx)
{
    json jState = MineGetState(oPC);
    json jCells = JsonObjectGet(jState, "cells");
    json jRev   = JsonObjectGet(jState, "rev");
    if(MineArrGet(jRev, nIdx) != 0) return;

    int nTier = MineStateInt(jState, "tier");
    int nType = MineArrGet(jCells, nIdx);
    string sLog;

    jState = MineStateAdd(jState, "sta", -1);
    jState = MineStateAdd(jState, "cave", MINE_CAVE_PER_STRIKE);
    jRev = MineArrSet(jRev, nIdx, 1);
    jState = JsonObjectSet(jState, "rev", jRev);

    switch(nType)
    {
        case MINE_CELL_IRON:
            jState = MineStateAdd(jState, "iron", 1);
            sLog = "Kilof krzesze iskry. Zyla zelaza zalsni w mroku.";
            break;
        case MINE_CELL_SILVER:
            jState = MineStateAdd(jState, "silver", 1);
            sLog = "Srebrna zylka blyska w swietle pochodni.";
            break;
        case MINE_CELL_GEM:
            jState = MineStateAdd(jState, "gems", 1);
            sLog = "Miedzy odlamkami tli sie surowy kamien. Nieoszlifowany, lecz cenny.";
            break;
        case MINE_CELL_GAS:
            jState = MineStateAdd(jState, "cave", MINE_CAVE_GAS_HIT);
            MineDamage(oPC, d6() * nTier, DAMAGE_TYPE_ACID);
            sLog = "Z pekniecia bucha zolty, gryzacy opar! Pieka cie pluca.";
            break;
        case MINE_CELL_WEAK:
            jState = MineStateAdd(jState, "cave", MINE_CAVE_WEAK_HIT);
            sLog = "Drewniany stempel trzeszczy. Z sufitu sypie sie kurz i drobny gruz.";
            break;
        default:
            if(MineAdjHazards(jCells, nIdx) == 0)
            {
                jState = MineCascade(jState, nIdx);
                sLog = "Pusta skala. Echo niesie sie daleko, bezpiecznie.";
            }
            else
                sLog = "Jalowa skala. Cos niedobrego czai sie obok.";
    }

    jState = JsonObjectSet(jState, "log", JsonString(sLog));
    MineSetState(oPC, jState);
    MineCheckEnd(oPC, nToken);
}

void MineShore(object oPC, int nToken, int nIdx)
{
    json jState = MineGetState(oPC);
    json jCells = JsonObjectGet(jState, "cells");
    json jRev   = JsonObjectGet(jState, "rev");
    if(MineArrGet(jRev, nIdx) != 0) return;

    int nType = MineArrGet(jCells, nIdx);
    string sLog;
    jState = MineStateAdd(jState, "sta", -1);

    if(MineIsHazard(nType))
    {
        jRev = MineArrSet(jRev, nIdx, 2);
        int nCave = MineStateInt(jState, "cave") - MINE_CAVE_SHORE_EASE;
        jState = JsonObjectSet(jState, "cave", JsonInt(nCave < 0 ? 0 : nCave));
        sLog = nType == MINE_CELL_GAS
            ? "Zatykasz szczeline glina i belka. Opar syczy, lecz nie ucieka."
            : "Belka staje pod slabym stropem. Skala przestaje jeczec.";
    }
    else
    {
        jRev = MineArrSet(jRev, nIdx, 1);
        jCells = MineArrSet(jCells, nIdx, MINE_CELL_ROCK);
        jState = JsonObjectSet(jState, "cells", jCells);
        sLog = "Podpora stanela na zdrowej skale. Zmarnowany trud, a to, co tu lezalo, zasypalo.";
    }

    jState = JsonObjectSet(jState, "rev", jRev);
    jState = JsonObjectSet(jState, "log", JsonString(sLog));
    MineSetState(oPC, jState);
    MineCheckEnd(oPC, nToken);
}

void MineToggleMode(object oPC, int nToken)
{
    json jState = MineGetState(oPC);
    jState = JsonObjectSet(jState, "mode", JsonInt(1 - MineStateInt(jState, "mode")));
    MineSetState(oPC, jState);
    MineFeed(oPC, nToken);
}

// ----------------------------------------------------------------
// Entry point
// ----------------------------------------------------------------

void CreateMineWindow(object oPC, object oVein)
{
    if(NuiFindWindow(oPC, MINE_WINDOW) != 0) return;

    if(!GetIsObjectValid(GetItemPossessedBy(oPC, MINE_TAG_PICKAXE)))
    {
        FloatingTextStringOnCreature("Bez kilofa nie ruszysz tej skaly.", oPC, FALSE);
        return;
    }

    int nWait = MineGetVeinWait(GetTag(oVein));
    if(nWait > 0)
    {
        SendMessageToPC(oPC, "[Kopalnia] Ta zyla jest wyczerpana. Skala odpocznie za ok. " + MineFormatWait(nWait) + ".");
        return;
    }

    MineSetState(oPC, MineBuildState(oPC, oVein));
    SetLocalObject(oPC, MINE_LVAR_VEIN, oVein);

    json jWin = NuiWindow(MineBuildView(oPC),
        JsonString("Kopalnia"),
        NuiRect(-1.0, -1.0, MineScale(oPC, MINE_W), MineScale(oPC, MINE_H)),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(TRUE),
        JsonBool(FALSE), JsonBool(TRUE));

    int nToken = NuiCreate(oPC, jWin, MINE_WINDOW, MINE_EV_SCRIPT);

    string sName = GetLocalString(oVein, MINE_VAR_NAME);
    if(sName == "") sName = "Zyla rudy";
    NuiSetBind(oPC, nToken, MINE_BIND_TITLE,
        JsonString(sName + "  -  glebokosc " + IntToString(MineStateInt(MineGetState(oPC), "tier"))
        + "  -  rzemioslo " + IntToString(MineGetLevel(oPC))));
    MineFeed(oPC, nToken);
}

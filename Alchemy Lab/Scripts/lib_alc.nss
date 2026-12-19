#include "lib_nui"
#include "sql_alc"

void FeedAlcAll(object oPC, int nToken);

json AlcGetReagent(string sTag)
{
    return JsonObjectGet(GetLocalJson(GetModule(), ALC_LVAR_CACHE), sTag);
}

string AlcFormatVector(int nS, int nR, int nB, int nA)
{
    string s = "";
    if(nS > 0) s += "Si" + IntToString(nS) + " ";
    if(nR > 0) s += "Rt" + IntToString(nR) + " ";
    if(nB > 0) s += "Kr" + IntToString(nB) + " ";
    if(nA > 0) s += "Po" + IntToString(nA) + " ";
    if(s == "") return "-";
    return GetStringLeft(s, GetStringLength(s) - 1);
}

int AlcGetSkill(object oPC)
{
    int nSkill = 1 + AlcGetStat(oPC, "brews") / ALC_BREWS_PER_SKILL;
    return nSkill > ALC_MAX_SKILL ? ALC_MAX_SKILL : nSkill;
}

json AlcScanInventory(object oPC)
{
    json jInv = JsonArray();
    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem))
    {
        string sTag = GetTag(oItem);
        if(GetStringLeft(sTag, GetStringLength(ALC_REAGENT_TAG)) == ALC_REAGENT_TAG)
        {
            json jR = AlcGetReagent(sTag);
            if(JsonGetType(jR) == JSON_TYPE_OBJECT)
            {
                json jRow = JsonObject();
                jRow = JsonObjectSet(jRow, "uuid", JsonString(GetObjectUUID(oItem)));
                jRow = JsonObjectSet(jRow, "tag", JsonString(sTag));
                jRow = JsonObjectSet(jRow, "stack", JsonInt(GetItemStackSize(oItem)));
                jInv = JsonArrayInsert(jInv, jRow);
            }
        }
        oItem = GetNextItemInInventory(oPC);
    }
    return jInv;
}

int AlcCountSlotUse(json jSlots, string sUuid)
{
    int nUse = 0;
    int i;
    for(i = 0; i < JsonGetLength(jSlots); i++)
        if(JsonGetString(JsonObjectGet(JsonArrayGet(jSlots, i), "uuid")) == sUuid)
            nUse++;
    return nUse;
}

json AlcSumSlots(json jSlots)
{
    json jSum = JsonObject();
    int nS, nR, nB, nA, nT;
    int i;
    for(i = 0; i < JsonGetLength(jSlots); i++)
    {
        json jR = AlcGetReagent(JsonGetString(JsonObjectGet(JsonArrayGet(jSlots, i), "tag")));
        nS += JsonGetInt(JsonObjectGet(jR, "s"));
        nR += JsonGetInt(JsonObjectGet(jR, "r"));
        nB += JsonGetInt(JsonObjectGet(jR, "b"));
        nA += JsonGetInt(JsonObjectGet(jR, "a"));
        nT += JsonGetInt(JsonObjectGet(jR, "t"));
    }
    jSum = JsonObjectSet(jSum, "s", JsonInt(nS));
    jSum = JsonObjectSet(jSum, "r", JsonInt(nR));
    jSum = JsonObjectSet(jSum, "b", JsonInt(nB));
    jSum = JsonObjectSet(jSum, "a", JsonInt(nA));
    jSum = JsonObjectSet(jSum, "t", JsonInt(nT));
    return jSum;
}

json AlcBuildInvList(object oPC)
{
    float fRowH = GetNuiScaleDimension(oPC, 26.0);
    json jName = NuiLabel(NuiBind(ALC_BIND_INV_NAME), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    json jInfo = NuiLabel(NuiBind(ALC_BIND_INV_INFO), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jInfo = NuiWidth(jInfo, GetNuiScaleDimension(oPC, 120.0));
    jInfo = NuiStyleForegroundColor(jInfo, GetNuiColorNwnGold());

    json jCellRow = JsonArrayInsert(JsonArray(), jName);
    jCellRow = JsonArrayInsert(jCellRow, jInfo);
    json jCell = NuiGroup(NuiRow(jCellRow), TRUE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, ALC_BTN_INV_ROW);

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    return NuiList(jTmpl, NuiBind(ALC_BIND_INV_COUNT), fRowH);
}

json AlcBuildSlotList(object oPC)
{
    float fRowH = GetNuiScaleDimension(oPC, 26.0);
    json jName = NuiLabel(NuiBind(ALC_BIND_SLOT_NAME), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    json jCell = NuiGroup(NuiRow(JsonArrayInsert(JsonArray(), jName)), TRUE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, ALC_BTN_SLOT_ROW);

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind(ALC_BIND_SLOT_COUNT), fRowH);
    return NuiHeight(jList, fRowH * IntToFloat(ALC_MAX_SLOTS) + GetNuiScaleDimension(oPC, 8.0));
}

json AlcBuildBookList(object oPC)
{
    float fRowH = GetNuiScaleDimension(oPC, 44.0);
    json jName = NuiLabel(NuiBind(ALC_BIND_BOOK_NAME), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    json jInfo = NuiLabel(NuiBind(ALC_BIND_BOOK_INFO), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jInfo = NuiStyleForegroundColor(jInfo, GetNuiColorNwnGold());

    json jCol = JsonArrayInsert(JsonArray(), jName);
    jCol = JsonArrayInsert(jCol, jInfo);
    json jCell = NuiGroup(NuiCol(jCol), TRUE, NUI_SCROLLBARS_NONE);

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    return NuiList(jTmpl, NuiBind(ALC_BIND_BOOK_COUNT), fRowH);
}

json AlcBuildCenter(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, 32.0);

    json jSlotLbl = NuiLabel(JsonString("Kocioł (2-4 składniki):"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jSlotLbl = NuiHeight(jSlotLbl, fBtnH);

    json jGauge = NuiProgress(NuiBind(ALC_BIND_HEAT));
    jGauge = NuiHeight(jGauge, GetNuiScaleDimension(oPC, 28.0));

    json jHeatLbl = NuiLabel(NuiBind(ALC_BIND_HEAT_LBL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    json jZoneLbl = NuiLabel(NuiBind(ALC_BIND_ZONE_LBL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jZoneLbl = NuiStyleForegroundColor(jZoneLbl, GetNuiColorNwnGold());

    json jDown = NuiButton(JsonString("Przygaś"));
    jDown = NuiId(jDown, ALC_BTN_HEAT_DOWN);
    jDown = NuiEnabled(jDown, NuiBind(ALC_BIND_HEAT_ENA));
    jDown = NuiHeight(jDown, fBtnH);
    json jUp = NuiButton(JsonString("Dodaj ognia"));
    jUp = NuiId(jUp, ALC_BTN_HEAT_UP);
    jUp = NuiEnabled(jUp, NuiBind(ALC_BIND_HEAT_ENA));
    jUp = NuiHeight(jUp, fBtnH);
    json jHeatRow = JsonArrayInsert(JsonArray(), jDown);
    jHeatRow = JsonArrayInsert(jHeatRow, jUp);

    json jBrew = NuiButton(JsonString("Warz"));
    jBrew = NuiId(jBrew, ALC_BTN_BREW);
    jBrew = NuiEnabled(jBrew, NuiBind(ALC_BIND_BREW_ENA));
    jBrew = NuiHeight(jBrew, fBtnH);

    json jStatus = NuiText(NuiBind(ALC_BIND_STATUS), TRUE, NUI_SCROLLBARS_AUTO);
    jStatus = NuiHeight(jStatus, GetNuiScaleDimension(oPC, 110.0));

    json jSkill = NuiLabel(NuiBind(ALC_BIND_SKILL_LBL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));

    json jCol = JsonArrayInsert(JsonArray(), jSlotLbl);
    jCol = JsonArrayInsert(jCol, AlcBuildSlotList(oPC));
    jCol = JsonArrayInsert(jCol, jGauge);
    jCol = JsonArrayInsert(jCol, jHeatLbl);
    jCol = JsonArrayInsert(jCol, jZoneLbl);
    jCol = JsonArrayInsert(jCol, NuiRow(jHeatRow));
    jCol = JsonArrayInsert(jCol, jBrew);
    jCol = JsonArrayInsert(jCol, jStatus);
    jCol = JsonArrayInsert(jCol, jSkill);
    return NuiCol(jCol);
}

void CreateAlcWindow(object oPC)
{
    int nOld = NuiFindWindow(oPC, ALC_WINDOW);
    if(nOld != 0) NuiDestroy(oPC, nOld);

    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH))  - GetNuiScaleDimension(oPC, ALC_W)) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - GetNuiScaleDimension(oPC, ALC_H)) / 2.0;
    json jGeom = NuiRect(fCX, fCY, GetNuiScaleDimension(oPC, ALC_W), GetNuiScaleDimension(oPC, ALC_H));

    json jInvLbl = NuiLabel(JsonString("Zapasy (kliknij, by wrzucić):"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jInvLbl = NuiHeight(jInvLbl, GetNuiScaleDimension(oPC, 32.0));
    json jLeft = JsonArrayInsert(JsonArray(), jInvLbl);
    jLeft = JsonArrayInsert(jLeft, AlcBuildInvList(oPC));

    json jBookLbl = NuiLabel(JsonString("Księga receptur:"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jBookLbl = NuiHeight(jBookLbl, GetNuiScaleDimension(oPC, 32.0));
    json jRight = JsonArrayInsert(JsonArray(), jBookLbl);
    jRight = JsonArrayInsert(jRight, AlcBuildBookList(oPC));

    json jRow = JsonArrayInsert(JsonArray(), NuiCol(jLeft));
    jRow = JsonArrayInsert(jRow, AlcBuildCenter(oPC));
    jRow = JsonArrayInsert(jRow, NuiCol(jRight));

    json jWin = NuiWindow(NuiRow(jRow),
        JsonString("Pracownia Alchemiczna"),
        NuiBind(ALC_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE),
        JsonBool(TRUE));

    int nToken = NuiCreate(oPC, jWin, ALC_WINDOW, ALC_EV_SCRIPT);
    NuiSetBind(oPC, nToken, ALC_WIN_GEOM, jGeom);

    DeleteLocalInt(oPC, ALC_LVAR_BREWING);
    SetLocalJson(oPC, ALC_LVAR_SLOTS, JsonArray());
    NuiSetBind(oPC, nToken, ALC_BIND_STATUS, JsonString("Kocioł stygnie w ciszy. Wrzuć składniki i spróbuj szczęścia — księga receptur zapisuje tylko to, co przeżyjesz."));
    NuiSetBind(oPC, nToken, ALC_BIND_HEAT, JsonFloat(IntToFloat(ALC_HEAT_START) / 100.0));
    NuiSetBind(oPC, nToken, ALC_BIND_HEAT_LBL, JsonString("Żar: zimny"));
    NuiSetBind(oPC, nToken, ALC_BIND_ZONE_LBL, JsonString(""));
    FeedAlcAll(oPC, nToken);
}

void FeedAlcInventory(object oPC, int nToken)
{
    json jInv = AlcScanInventory(oPC);
    SetLocalJson(oPC, ALC_LVAR_INV, jInv);
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);

    json jNames = JsonArray();
    json jInfos = JsonArray();
    int i;
    for(i = 0; i < JsonGetLength(jInv); i++)
    {
        json jRow = JsonArrayGet(jInv, i);
        json jR = AlcGetReagent(JsonGetString(JsonObjectGet(jRow, "tag")));
        int nLeft = JsonGetInt(JsonObjectGet(jRow, "stack")) - AlcCountSlotUse(jSlots, JsonGetString(JsonObjectGet(jRow, "uuid")));
        jNames = JsonArrayInsert(jNames, JsonString(JsonGetString(JsonObjectGet(jR, "name")) + " x" + IntToString(nLeft)));
        jInfos = JsonArrayInsert(jInfos, JsonString(AlcFormatVector(JsonGetInt(JsonObjectGet(jR, "s")), JsonGetInt(JsonObjectGet(jR, "r")),
            JsonGetInt(JsonObjectGet(jR, "b")), JsonGetInt(JsonObjectGet(jR, "a")))));
    }
    NuiSetBind(oPC, nToken, ALC_BIND_INV_NAME, jNames);
    NuiSetBind(oPC, nToken, ALC_BIND_INV_INFO, jInfos);
    NuiSetBind(oPC, nToken, ALC_BIND_INV_COUNT, JsonInt(JsonGetLength(jInv)));
}

void FeedAlcSlots(object oPC, int nToken)
{
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    json jNames = JsonArray();
    int i;
    for(i = 0; i < JsonGetLength(jSlots); i++)
        jNames = JsonArrayInsert(jNames, JsonObjectGet(AlcGetReagent(JsonGetString(JsonObjectGet(JsonArrayGet(jSlots, i), "tag"))), "name"));

    NuiSetBind(oPC, nToken, ALC_BIND_SLOT_NAME, jNames);
    NuiSetBind(oPC, nToken, ALC_BIND_SLOT_COUNT, JsonInt(JsonGetLength(jSlots)));

    int bBrewing = GetLocalInt(oPC, ALC_LVAR_BREWING);
    NuiSetBind(oPC, nToken, ALC_BIND_BREW_ENA, JsonBool(!bBrewing && JsonGetLength(jSlots) >= ALC_MIN_SLOTS));
    NuiSetBind(oPC, nToken, ALC_BIND_HEAT_ENA, JsonBool(bBrewing));
}

void FeedAlcBook(object oPC, int nToken)
{
    json jIds = AlcGetKnownRecipeIds(oPC);
    json jNames = JsonArray();
    json jInfos = JsonArray();
    int i;
    for(i = 0; i < JsonGetLength(jIds); i++)
    {
        json jRec = AlcGetRecipeById(JsonGetInt(JsonArrayGet(jIds, i)));
        jNames = JsonArrayInsert(jNames, JsonObjectGet(jRec, "name"));
        jInfos = JsonArrayInsert(jInfos, JsonString(AlcFormatVector(JsonGetInt(JsonObjectGet(jRec, "s")), JsonGetInt(JsonObjectGet(jRec, "r")),
            JsonGetInt(JsonObjectGet(jRec, "b")), JsonGetInt(JsonObjectGet(jRec, "a")))
            + "  |  żar " + IntToString(JsonGetInt(JsonObjectGet(jRec, "lo"))) + "-" + IntToString(JsonGetInt(JsonObjectGet(jRec, "hi")))));
    }
    NuiSetBind(oPC, nToken, ALC_BIND_BOOK_NAME, jNames);
    NuiSetBind(oPC, nToken, ALC_BIND_BOOK_INFO, jInfos);
    NuiSetBind(oPC, nToken, ALC_BIND_BOOK_COUNT, JsonInt(JsonGetLength(jIds)));
}

void FeedAlcAll(object oPC, int nToken)
{
    FeedAlcInventory(oPC, nToken);
    FeedAlcSlots(oPC, nToken);
    FeedAlcBook(oPC, nToken);
    NuiSetBind(oPC, nToken, ALC_BIND_SKILL_LBL, JsonString("Biegłość alchemiczna: " + IntToString(AlcGetSkill(oPC)) + "/" + IntToString(ALC_MAX_SKILL)));
}

void AlcAddSlot(object oPC, int nToken, int nIdx)
{
    json jInv = GetLocalJson(oPC, ALC_LVAR_INV);
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    if(nIdx < 0 || nIdx >= JsonGetLength(jInv)) return;

    if(JsonGetLength(jSlots) >= ALC_MAX_SLOTS)
    {
        SendMessageToPC(oPC, "Kocioł jest pełny po brzegi.");
        return;
    }

    json jRow = JsonArrayGet(jInv, nIdx);
    string sUuid = JsonGetString(JsonObjectGet(jRow, "uuid"));
    if(AlcCountSlotUse(jSlots, sUuid) >= JsonGetInt(JsonObjectGet(jRow, "stack")))
    {
        SendMessageToPC(oPC, "Nie masz już więcej tego składnika.");
        return;
    }

    json jSlot = JsonObject();
    jSlot = JsonObjectSet(jSlot, "uuid", JsonString(sUuid));
    jSlot = JsonObjectSet(jSlot, "tag", JsonObjectGet(jRow, "tag"));
    SetLocalJson(oPC, ALC_LVAR_SLOTS, JsonArrayInsert(jSlots, jSlot));
    FeedAlcInventory(oPC, nToken);
    FeedAlcSlots(oPC, nToken);
}

void AlcRemoveSlot(object oPC, int nToken, int nIdx)
{
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    if(nIdx < 0 || nIdx >= JsonGetLength(jSlots)) return;

    SetLocalJson(oPC, ALC_LVAR_SLOTS, JsonArrayDel(jSlots, nIdx));
    FeedAlcInventory(oPC, nToken);
    FeedAlcSlots(oPC, nToken);
}

void AlcDamageCapped(object oPC, int nDamage)
{
    int nMax = GetCurrentHitPoints(oPC) - 1;
    if(nDamage > nMax) nDamage = nMax;
    if(nDamage > 0)
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(nDamage, DAMAGE_TYPE_ACID), oPC);
}

void AlcConsumeSlots(json jSlots)
{
    int i;
    for(i = 0; i < JsonGetLength(jSlots); i++)
    {
        object oItem = GetObjectByUUID(JsonGetString(JsonObjectGet(JsonArrayGet(jSlots, i), "uuid")));
        if(!GetIsObjectValid(oItem)) continue;
        int nStack = GetItemStackSize(oItem);
        if(nStack > 1) SetItemStackSize(oItem, nStack - 1);
        else DestroyObject(oItem);
    }
}

int AlcSlotsStillValid(json jSlots)
{
    int i;
    for(i = 0; i < JsonGetLength(jSlots); i++)
    {
        string sUuid = JsonGetString(JsonObjectGet(JsonArrayGet(jSlots, i), "uuid"));
        object oItem = GetObjectByUUID(sUuid);
        if(!GetIsObjectValid(oItem) || GetItemStackSize(oItem) < AlcCountSlotUse(jSlots, sUuid))
            return FALSE;
    }
    return TRUE;
}

void AlcEndBrew(object oPC, int nToken, string sStatus)
{
    DeleteLocalInt(oPC, ALC_LVAR_BREWING);
    DeleteLocalJson(oPC, "ALC_RUN");
    SetLocalJson(oPC, ALC_LVAR_SLOTS, JsonArray());
    NuiSetBind(oPC, nToken, ALC_BIND_STATUS, JsonString(sStatus));
    NuiSetBind(oPC, nToken, ALC_BIND_ZONE_LBL, JsonString(""));
    FeedAlcAll(oPC, nToken);
}

void AlcFinishBrew(object oPC, int nToken, int nScore)
{
    json jRun = GetLocalJson(oPC, "ALC_RUN");
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    int nRecipe = JsonGetInt(JsonObjectGet(jRun, "id"));
    int nTox = JsonGetInt(JsonObjectGet(jRun, "tox"));
    string sSummary = " (żar w strefie: " + IntToString(nScore) + "/" + IntToString(ALC_TICKS) + ")";

    if(!AlcSlotsStillValid(jSlots))
    {
        AlcEndBrew(oPC, nToken, "Ktoś — lub coś — ruszyło twoje zapasy w trakcie warzenia. Kocioł wykipiał na próżno.");
        return;
    }
    AlcConsumeSlots(jSlots);

    if(nRecipe == 0)
    {
        AlcDamageCapped(oPC, d4() + nTox);
        AlcEndBrew(oPC, nToken, "Z kotła bucha cuchnący, zielonkawy dym. Zostaje po nim tylko lepki szlam, a opary palą ci gardło." + sSummary);
        return;
    }

    if(nScore < ALC_SCORE_GOOD)
    {
        AlcDamageCapped(oPC, d6() + nTox);
        AlcEndBrew(oPC, nToken, "Kocioł pęka z hukiem, a gorący żużel opryskuje ci dłonie. Mikstura przepadła." + sSummary);
        return;
    }

    int bPerfect = (nScore >= ALC_SCORE_PERFECT);
    object oPotion = CreateItemOnObject(JsonGetString(JsonObjectGet(jRun, "resref")), oPC, bPerfect ? 2 : 1);
    string sName = JsonGetString(JsonObjectGet(jRun, "name"));
    if(GetIsObjectValid(oPotion))
        SetName(oPotion, bPerfect ? sName + " (Doskonały)" : sName);

    string sMsg = bPerfect
        ? "Wywar błyszczy w świetle jak płynny bursztyn. Dwie fiolki pełne mocy — rzadkie szczęście." + sSummary
        : "Wywar jest mętny, lecz stabilny. Fiolka zapełnia się powoli." + sSummary;

    if(!JsonGetInt(JsonObjectGet(jRun, "known")))
    {
        AlcLearnRecipe(oPC, nRecipe);
        GiveXPToCreature(oPC, JsonGetInt(JsonObjectGet(jRun, "xp")));
        sMsg += "\nZapisujesz recepturę w księdze: " + sName + ". Wiedza ta kosztowała cię wiele spalonych palców.";
    }

    int nSkillBefore = AlcGetSkill(oPC);
    AlcAddStat(oPC, "brews", 1);
    if(AlcGetSkill(oPC) > nSkillBefore)
        sMsg += "\nTwoja ręka jest pewniejsza — biegłość alchemiczna rośnie.";

    AlcEndBrew(oPC, nToken, sMsg);
}

void AlcBrewTick(object oPC, int nRunId, int nTick, int nScore)
{
    int nToken = NuiFindWindow(oPC, ALC_WINDOW);
    if(nToken == 0 || GetLocalInt(oPC, ALC_LVAR_RUN_ID) != nRunId || !GetLocalInt(oPC, ALC_LVAR_BREWING))
        return;

    json jRun = GetLocalJson(oPC, "ALC_RUN");
    int nAmp = JsonGetInt(JsonObjectGet(jRun, "amp"));
    int nHeat = GetLocalInt(oPC, ALC_LVAR_HEAT) + Random(2 * nAmp + 1) - nAmp;
    nHeat = nHeat < 0 ? 0 : (nHeat > 100 ? 100 : nHeat);
    SetLocalInt(oPC, ALC_LVAR_HEAT, nHeat);

    if(nHeat >= JsonGetInt(JsonObjectGet(jRun, "lo")) && nHeat <= JsonGetInt(JsonObjectGet(jRun, "hi")))
        nScore++;

    NuiSetBind(oPC, nToken, ALC_BIND_HEAT, JsonFloat(IntToFloat(nHeat) / 100.0));
    NuiSetBind(oPC, nToken, ALC_BIND_HEAT_LBL, JsonString("Żar: " + IntToString(nHeat) + "   |   Tchnienie " + IntToString(nTick + 1) + "/" + IntToString(ALC_TICKS)));

    if(nTick + 1 >= ALC_TICKS)
        AlcFinishBrew(oPC, nToken, nScore);
    else
        DelayCommand(ALC_TICK_SECONDS, AlcBrewTick(oPC, nRunId, nTick + 1, nScore));
}

void AlcStartBrew(object oPC, int nToken)
{
    json jSlots = GetLocalJson(oPC, ALC_LVAR_SLOTS);
    if(GetLocalInt(oPC, ALC_LVAR_BREWING) || JsonGetLength(jSlots) < ALC_MIN_SLOTS) return;

    if(!AlcSlotsStillValid(jSlots))
    {
        SendMessageToPC(oPC, "Brakuje ci składników z kotła.");
        FeedAlcAll(oPC, nToken);
        return;
    }

    json jSum = AlcSumSlots(jSlots);
    json jRec = AlcFindRecipeByVector(JsonGetInt(JsonObjectGet(jSum, "s")), JsonGetInt(JsonObjectGet(jSum, "r")),
        JsonGetInt(JsonObjectGet(jSum, "b")), JsonGetInt(JsonObjectGet(jSum, "a")));

    int nSkill = AlcGetSkill(oPC);
    int nTox = JsonGetInt(JsonObjectGet(jSum, "t"));
    int nAmp = ALC_BASE_DRIFT - nSkill + nTox;
    if(nAmp < ALC_MIN_DRIFT) nAmp = ALC_MIN_DRIFT;

    json jRun = JsonObject();
    int bKnown = FALSE;
    int nLo = ALC_UNKNOWN_ZONE_LO;
    int nHi = ALC_UNKNOWN_ZONE_HI;
    if(JsonGetType(jRec) == JSON_TYPE_OBJECT)
    {
        int nId = JsonGetInt(JsonObjectGet(jRec, "id"));
        bKnown = AlcIsRecipeKnown(oPC, nId);
        nLo = JsonGetInt(JsonObjectGet(jRec, "lo")) - nSkill / 2;
        nHi = JsonGetInt(JsonObjectGet(jRec, "hi")) + nSkill / 2;
        jRun = JsonObjectSet(jRun, "id", JsonInt(nId));
        jRun = JsonObjectSet(jRun, "name", JsonObjectGet(jRec, "name"));
        jRun = JsonObjectSet(jRun, "resref", JsonObjectGet(jRec, "resref"));
        jRun = JsonObjectSet(jRun, "xp", JsonObjectGet(jRec, "xp"));
    }
    else
        jRun = JsonObjectSet(jRun, "id", JsonInt(0));

    jRun = JsonObjectSet(jRun, "known", JsonInt(bKnown));
    jRun = JsonObjectSet(jRun, "lo", JsonInt(nLo));
    jRun = JsonObjectSet(jRun, "hi", JsonInt(nHi));
    jRun = JsonObjectSet(jRun, "amp", JsonInt(nAmp));
    jRun = JsonObjectSet(jRun, "tox", JsonInt(nTox));
    SetLocalJson(oPC, "ALC_RUN", jRun);

    int nRunId = GetLocalInt(oPC, ALC_LVAR_RUN_ID) + 1;
    SetLocalInt(oPC, ALC_LVAR_RUN_ID, nRunId);
    SetLocalInt(oPC, ALC_LVAR_BREWING, TRUE);
    SetLocalInt(oPC, ALC_LVAR_HEAT, ALC_HEAT_START);

    NuiSetBind(oPC, nToken, ALC_BIND_HEAT, JsonFloat(IntToFloat(ALC_HEAT_START) / 100.0));
    NuiSetBind(oPC, nToken, ALC_BIND_HEAT_LBL, JsonString("Żar: " + IntToString(ALC_HEAT_START)));
    NuiSetBind(oPC, nToken, ALC_BIND_ZONE_LBL, JsonString(bKnown
        ? "Idealny żar: " + IntToString(nLo) + " - " + IntToString(nHi)
        : "Idealny żar: nieznany — kieruj się przeczuciem"));
    NuiSetBind(oPC, nToken, ALC_BIND_STATUS, JsonString("Kocioł zaczyna bulgotać. Płomień tańczy — trzymaj go w ryzach."));
    FeedAlcSlots(oPC, nToken);

    DelayCommand(ALC_TICK_SECONDS, AlcBrewTick(oPC, nRunId, 0, 0));
}

void AlcAdjustHeat(object oPC, int nToken, int nDelta)
{
    if(!GetLocalInt(oPC, ALC_LVAR_BREWING)) return;

    int nHeat = GetLocalInt(oPC, ALC_LVAR_HEAT) + nDelta;
    nHeat = nHeat < 0 ? 0 : (nHeat > 100 ? 100 : nHeat);
    SetLocalInt(oPC, ALC_LVAR_HEAT, nHeat);
    NuiSetBind(oPC, nToken, ALC_BIND_HEAT, JsonFloat(IntToFloat(nHeat) / 100.0));
    NuiSetBind(oPC, nToken, ALC_BIND_HEAT_LBL, JsonString("Żar: " + IntToString(nHeat)));
}

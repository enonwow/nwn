#include "lib_nui"
#include "sql_ldr"

void LdrRefreshWindow(object oPC);

// ----------------------------------------------------------------
// Light sources
// ----------------------------------------------------------------

int LdrGetLightType(object oItem)
{
    if(!GetIsObjectValid(oItem)) return LDR_LIGHT_NONE;
    string sTag = GetTag(oItem);
    if(sTag == LDR_TAG_TORCH)   return LDR_LIGHT_TORCH;
    if(sTag == LDR_TAG_LAMP)    return LDR_LIGHT_LAMP;
    if(sTag == LDR_TAG_LANTERN) return LDR_LIGHT_LANTERN;
    return LDR_LIGHT_NONE;
}

int LdrFuelMax(int nType)
{
    if(nType == LDR_LIGHT_TORCH)   return LDR_FUEL_TORCH;
    if(nType == LDR_LIGHT_LAMP)    return LDR_FUEL_LAMP;
    if(nType == LDR_LIGHT_LANTERN) return LDR_FUEL_LANTERN;
    return 0;
}

int LdrFlameVfx(int nType)
{
    if(nType == LDR_LIGHT_LANTERN) return VFX_DUR_LIGHT_YELLOW_15;
    if(nType == LDR_LIGHT_LAMP)    return VFX_DUR_LIGHT_ORANGE_10;
    return VFX_DUR_LIGHT_ORANGE_5;
}

string LdrLightName(int nType)
{
    if(nType == LDR_LIGHT_TORCH)   return "Pochodnia";
    if(nType == LDR_LIGHT_LAMP)    return "Lampa olejna";
    if(nType == LDR_LIGHT_LANTERN) return "Latarnia";
    return "Brak";
}

int LdrGetFuel(object oItem)
{
    if(!GetLocalInt(oItem, LDR_LVAR_FUEL_INIT))
    {
        SetLocalInt(oItem, LDR_LVAR_FUEL_INIT, TRUE);
        SetLocalInt(oItem, LDR_LVAR_FUEL, LdrFuelMax(LdrGetLightType(oItem)));
    }
    return GetLocalInt(oItem, LDR_LVAR_FUEL);
}

void LdrSetFuel(object oItem, int nFuel)
{
    SetLocalInt(oItem, LDR_LVAR_FUEL_INIT, TRUE);
    SetLocalInt(oItem, LDR_LVAR_FUEL, nFuel);
}

int LdrFuelPct(object oItem)
{
    int nMax = LdrFuelMax(LdrGetLightType(oItem));
    if(nMax <= 0) return 0;
    return (LdrGetFuel(oItem) * 100) / nMax;
}

string LdrFuelText(object oItem)
{
    int nSecs = LdrGetFuel(oItem) * 6;
    return IntToString(nSecs / 60) + " min (" + IntToString(LdrFuelPct(oItem)) + "%)";
}

object LdrGetLitItem(object oPC)
{
    object oItem = GetLocalObject(oPC, LDR_LVAR_LIT_ITEM);
    if(GetIsObjectValid(oItem) && GetItemPossessor(oItem) == oPC) return oItem;
    return OBJECT_INVALID;
}

void LdrRemoveTaggedEffects(object oPC, string sTag)
{
    effect e = GetFirstEffect(oPC);
    effect eNext;
    while(GetIsEffectValid(e))
    {
        eNext = GetNextEffect(oPC);
        if(GetEffectTag(e) == sTag) RemoveEffect(oPC, e);
        e = eNext;
    }
}

void LdrExtinguish(object oPC, string sReason)
{
    if(!GetLocalInt(oPC, LDR_LVAR_FLAME_ON)) return;

    LdrRemoveTaggedEffects(oPC, LDR_FX_FLAME_TAG);
    DeleteLocalObject(oPC, LDR_LVAR_LIT_ITEM);
    DeleteLocalInt(oPC, LDR_LVAR_FLAME_ON);
    DeleteLocalInt(oPC, LDR_LVAR_LOW_WARNED);
    if(sReason != "")
    {
        SendMessageToPC(oPC, sReason);
        LdrJournalAdd(oPC, LDR_JOURNAL_FLAME, sReason);
    }
}

int LdrLight(object oPC, object oItem)
{
    int nType = LdrGetLightType(oItem);
    if(nType == LDR_LIGHT_NONE || GetItemPossessor(oItem) != oPC) return FALSE;

    if(LdrGetFuel(oItem) <= 0)
    {
        SendMessageToPC(oPC, "Knot jest suchy. Nie ma czym podsycić płomienia.");
        return FALSE;
    }

    LdrExtinguish(oPC, "");

    effect eFlame = TagEffect(SupernaturalEffect(EffectVisualEffect(LdrFlameVfx(nType))), LDR_FX_FLAME_TAG);
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, eFlame, oPC);
    SetLocalObject(oPC, LDR_LVAR_LIT_ITEM, oItem);
    SetLocalInt(oPC, LDR_LVAR_FLAME_ON, TRUE);
    DeleteLocalInt(oPC, LDR_LVAR_LOW_WARNED);

    string sMsg = LdrLightName(nType) + " rozbłyska — cienie cofają się o krok.";
    SendMessageToPC(oPC, sMsg);
    LdrJournalAdd(oPC, LDR_JOURNAL_FLAME, sMsg);
    return TRUE;
}

int LdrRefuel(object oPC, object oOil)
{
    object oTarget = LdrGetLitItem(oPC);
    if(!GetIsObjectValid(oTarget)) oTarget = GetLocalObject(oPC, LDR_LVAR_SEL_ITEM);

    int nType = LdrGetLightType(oTarget);
    if(nType != LDR_LIGHT_LAMP && nType != LDR_LIGHT_LANTERN || GetItemPossessor(oTarget) != oPC)
    {
        SendMessageToPC(oPC, "Olej nie podsyci płomienia, którego nie ma. Wybierz lampę lub latarnię.");
        return FALSE;
    }

    int nMax = LdrFuelMax(nType);
    int nFuel = LdrGetFuel(oTarget);
    if(nFuel >= nMax)
    {
        SendMessageToPC(oPC, "Zbiornik jest pełen po brzegi.");
        return FALSE;
    }

    LdrSetFuel(oTarget, nFuel + LDR_FUEL_OIL_FLASK > nMax ? nMax : nFuel + LDR_FUEL_OIL_FLASK);

    int nStack = GetItemStackSize(oOil);
    if(nStack > 1) SetItemStackSize(oOil, nStack - 1);
    else DestroyObject(oOil);

    SendMessageToPC(oPC, "Tłusty olej spływa do zbiornika. Knot syczy i chwyta na nowo.");
    DeleteLocalInt(oPC, LDR_LVAR_LOW_WARNED);
    return TRUE;
}

// ----------------------------------------------------------------
// Darkness
// ----------------------------------------------------------------

void LdrEnsureAreaLoaded(object oArea)
{
    if(GetLocalInt(oArea, LDR_LVAR_DARK_LOADED)) return;
    SetLocalInt(oArea, LDR_LVAR_DARK_LOADED, TRUE);

    int nPreset = LdrAreaDarkLoad(GetTag(oArea));
    if(nPreset >= 0)
    {
        SetLocalInt(oArea, LDR_LVAR_DARK_SET, TRUE);
        SetLocalInt(oArea, LDR_LVAR_DARK, nPreset);
    }
}

int LdrAreaDarkness(object oArea)
{
    LdrEnsureAreaLoaded(oArea);
    if(GetLocalInt(oArea, LDR_LVAR_DARK_SET)) return GetLocalInt(oArea, LDR_LVAR_DARK);
    if(GetIsAreaAboveGround(oArea) == AREA_UNDERGROUND) return 2;
    if(GetIsNight()) return 1;
    return 0;
}

int LdrBrazierNear(object oPC)
{
    object oBrazier = GetNearestObjectByTag(LDR_TAG_BRAZIER, oPC);
    return GetIsObjectValid(oBrazier)
        && GetArea(oBrazier) == GetArea(oPC)
        && GetDistanceBetween(oPC, oBrazier) <= LDR_BRAZIER_RANGE;
}

int LdrEnemyNear(object oPC)
{
    object oFoe = GetNearestCreature(CREATURE_TYPE_REPUTATION, REPUTATION_TYPE_ENEMY, oPC,
        1, CREATURE_TYPE_IS_ALIVE, TRUE);
    return GetIsObjectValid(oFoe) && GetDistanceBetween(oPC, oFoe) <= LDR_ENEMY_RANGE;
}

// ----------------------------------------------------------------
// Dread
// ----------------------------------------------------------------

int LdrStageFor(int nDread)
{
    if(nDread >= LDR_THRESH_PANIC)  return LDR_STAGE_PANIC;
    if(nDread >= LDR_THRESH_TERROR) return LDR_STAGE_TERROR;
    if(nDread >= LDR_THRESH_FEARFUL) return LDR_STAGE_FEARFUL;
    if(nDread >= LDR_THRESH_UNEASY) return LDR_STAGE_UNEASY;
    return LDR_STAGE_CALM;
}

string LdrStageName(int nStage)
{
    switch(nStage)
    {
        case LDR_STAGE_UNEASY:  return "Niepokój";
        case LDR_STAGE_FEARFUL: return "Lęk";
        case LDR_STAGE_TERROR:  return "Trwoga";
        case LDR_STAGE_PANIC:   return "Obłęd strachu";
    }
    return "Spokój";
}

json LdrStageColor(int nStage)
{
    switch(nStage)
    {
        case LDR_STAGE_UNEASY:  return NuiColor(200, 190, 110);
        case LDR_STAGE_FEARFUL: return NuiColor(220, 150, 70);
        case LDR_STAGE_TERROR:  return NuiColor(210, 80, 60);
        case LDR_STAGE_PANIC:   return NuiColor(170, 40, 140);
    }
    return NuiColor(140, 190, 130);
}

string LdrStageEnterText(int nStage)
{
    switch(nStage)
    {
        case LDR_STAGE_UNEASY:  return "Coś w mroku wstrzymuje oddech razem z tobą.";
        case LDR_STAGE_FEARFUL: return "Serce tłucze się o żebra. Ciemność ma teraz oczy.";
        case LDR_STAGE_TERROR:  return "Dłonie ci drżą, a cienie na ścianach nie drżą wcale.";
        case LDR_STAGE_PANIC:   return "Świat zwęża się do jednego krzyku, którego nie wydałeś.";
    }
    return "Oddech się uspokaja. Światło trzyma kły mroku na dystans.";
}

void LdrApplyStageEffects(object oPC, int nStage)
{
    LdrRemoveTaggedEffects(oPC, LDR_FX_DREAD_TAG);
    if(nStage == LDR_STAGE_CALM) return;

    int nSense = nStage * 2;
    int nAb = nStage >= LDR_STAGE_FEARFUL ? nStage - 1 : 0;

    effect eLink = EffectSkillDecrease(SKILL_SPOT, nSense);
    eLink = EffectLinkEffects(eLink, EffectSkillDecrease(SKILL_LISTEN, nSense));
    if(nAb > 0)
        eLink = EffectLinkEffects(eLink, EffectAttackDecrease(nAb));
    if(nStage >= LDR_STAGE_TERROR)
        eLink = EffectLinkEffects(eLink, EffectSavingThrowDecrease(SAVING_THROW_ALL, nStage - 1));
    eLink = EffectLinkEffects(eLink, EffectVisualEffect(VFX_DUR_AURA_PULSE_GREY_BLACK));
    eLink = TagEffect(SupernaturalEffect(eLink), LDR_FX_DREAD_TAG);
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, eLink, oPC);
}

void LdrWhisper(object oPC)
{
    string sLine;
    switch(Random(6))
    {
        case 0: sLine = "Z ciemności dobiega szept: „…zgaś ją… zgaś…”"; break;
        case 1: sLine = "Ktoś drapie paznokciem o kamień tuż za twoimi plecami."; break;
        case 2: sLine = "Słyszysz własne imię, wypowiedziane cudzym głosem."; break;
        case 3: sLine = "Na skraju wzroku coś się poruszyło. Gdy patrzysz — nie ma nic."; break;
        case 4: sLine = "Mrok oddycha. Powoli. Z apetytem."; break;
        default: sLine = "Zimny palec dotyka karku. Odwracasz się — pustka."; break;
    }
    SendMessageToPC(oPC, sLine);
    FloatingTextStringOnCreature(sLine, oPC, FALSE);
}

void LdrSetDread(object oPC, int nDread, int bPersist)
{
    if(nDread < 0) nDread = 0;
    if(nDread > LDR_DREAD_MAX) nDread = LDR_DREAD_MAX;
    SetLocalInt(oPC, LDR_LVAR_DREAD, nDread);

    int nOld = GetLocalInt(oPC, LDR_LVAR_STAGE);
    int nNew = LdrStageFor(nDread);
    if(nNew != nOld)
    {
        SetLocalInt(oPC, LDR_LVAR_STAGE, nNew);
        LdrApplyStageEffects(oPC, nNew);
        string sText = "[" + LdrStageName(nNew) + "] " + LdrStageEnterText(nNew);
        SendMessageToPC(oPC, sText);
        if(nNew > nOld) LdrJournalAdd(oPC, LDR_JOURNAL_DREAD, sText);
        bPersist = TRUE;
    }

    if(bPersist)
    {
        LdrStateSet(oPC, "dread", nDread);
        LdrStateSet(oPC, "peak", nDread > LdrStateGet(oPC, "peak") ? nDread : LdrStateGet(oPC, "peak"));
    }
}

void LdrBreakdown(object oPC)
{
    LdrExtinguish(oPC, "Palce zaciskają się w drgawkach — płomień wypada ci z ręki i gaśnie.");
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectKnockdown(), oPC, 10.0);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_FEAR_S), oPC);
    LdrStateSet(oPC, "breakdowns", LdrStateGet(oPC, "breakdowns") + 1);
    LdrJournalAdd(oPC, LDR_JOURNAL_DREAD, "Załamanie. Straciłeś przytomność umysłu w ciemności.");
    LdrSetDread(oPC, LDR_BREAKDOWN_RESET, TRUE);
}

int LdrComputeDelta(object oPC, int bFlame, int bFlicker)
{
    if(GetIsResting(oPC)) return LDR_DELTA_REST;

    int nDark = LdrAreaDarkness(GetArea(oPC));
    int nDelta;

    if(nDark == 0)
        nDelta = LDR_DELTA_LIT_AREA;
    else if(nDark == 1)
        nDelta = bFlame ? LDR_DELTA_DIM_FLAME : LDR_DELTA_DIM_NO_FLAME;
    else if(!bFlame)
        nDelta = LDR_DELTA_PITCH_NO_FLAME;
    else
        nDelta = bFlicker ? LDR_DELTA_PITCH_FLICKER : LDR_DELTA_PITCH_FLAME;

    if(nDark > 0 && LdrBrazierNear(oPC)) nDelta = LDR_DELTA_BRAZIER;
    if(nDark > 0 && LdrEnemyNear(oPC))   nDelta += LDR_DELTA_ENEMY_NEAR;
    return nDelta;
}

// One heartbeat of burning + dread for a single PC
void LdrTick(object oPC)
{
    object oArea = GetArea(oPC);
    if(!GetIsObjectValid(oArea) || GetIsDead(oPC)) return;

    int nTick = GetLocalInt(oPC, LDR_LVAR_TICK) + 1;
    SetLocalInt(oPC, LDR_LVAR_TICK, nTick);

    object oLit = LdrGetLitItem(oPC);
    int bFlame = GetIsObjectValid(oLit);
    int bFlicker = FALSE;

    if(!bFlame && GetLocalInt(oPC, LDR_LVAR_FLAME_ON))
        LdrExtinguish(oPC, "Płomień zniknął wraz z tym, co go karmiło.");

    if(bFlame)
    {
        int nFuel = LdrGetFuel(oLit) - 1;
        LdrSetFuel(oLit, nFuel);

        if(nFuel <= 0)
        {
            int bTorch = LdrGetLightType(oLit) == LDR_LIGHT_TORCH;
            LdrExtinguish(oPC, bTorch
                ? "Pochodnia dopala się do zgliszczy i gaśnie z ostatnim sykiem."
                : "Knot kaszle dymem i gaśnie. Zbiornik świeci pustką.");
            if(bTorch) DestroyObject(oLit);
            bFlame = FALSE;
        }
        else if(LdrFuelPct(oLit) <= LDR_FUEL_LOW_PCT)
        {
            bFlicker = TRUE;
            if(!GetLocalInt(oPC, LDR_LVAR_LOW_WARNED))
            {
                SetLocalInt(oPC, LDR_LVAR_LOW_WARNED, TRUE);
                SendMessageToPC(oPC, "Płomień drży i kurczy się. Niewiele już zostało.");
            }
        }
    }

    int nDread = GetLocalInt(oPC, LDR_LVAR_DREAD) + LdrComputeDelta(oPC, bFlame, bFlicker);
    int bPersist = nTick % LDR_PERSIST_EVERY == 0;

    if(nDread >= LDR_DREAD_MAX)
    {
        LdrBreakdown(oPC);
    }
    else
    {
        LdrSetDread(oPC, nDread, bPersist);
        int nStage = GetLocalInt(oPC, LDR_LVAR_STAGE);
        if(nStage >= LDR_STAGE_FEARFUL && Random(8) == 0) LdrWhisper(oPC);
        if(nStage == LDR_STAGE_PANIC && Random(6) == 0)
        {
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectFrightened(), oPC, 12.0);
            SendMessageToPC(oPC, "Nogi niosą cię same — byle dalej od tego, czego nie ma.");
        }
    }

    LdrRefreshWindow(oPC);
}

void LdrOnEnter(object oPC)
{
    LdrCreateCharTables(oPC);

    int nDread = LdrStateGet(oPC, "dread");
    int nLastSeen = LdrStateGet(oPC, "last_seen");
    int nNow = LdrNowEpoch();
    if(nLastSeen > 0 && nNow > nLastSeen)
    {
        int nRelief = (nNow - nLastSeen) / 6;
        if(nRelief > LDR_OFFLINE_RELIEF_CAP) nRelief = LDR_OFFLINE_RELIEF_CAP;
        nDread -= nRelief;
    }

    LdrRemoveTaggedEffects(oPC, LDR_FX_FLAME_TAG);
    LdrRemoveTaggedEffects(oPC, LDR_FX_DREAD_TAG);
    DeleteLocalObject(oPC, LDR_LVAR_LIT_ITEM);
    DeleteLocalInt(oPC, LDR_LVAR_FLAME_ON);
    SetLocalInt(oPC, LDR_LVAR_STAGE, LDR_STAGE_CALM);
    LdrSetDread(oPC, nDread, TRUE);
}

void LdrOnLeave(object oPC)
{
    LdrExtinguish(oPC, "");
    LdrStateSet(oPC, "dread", GetLocalInt(oPC, LDR_LVAR_DREAD));
    LdrStateSet(oPC, "last_seen", LdrNowEpoch());
}

// ----------------------------------------------------------------
// Item activation (torch / lamp / lantern toggle, oil flask refuels)
// ----------------------------------------------------------------

void LdrOnActivateItem(object oPC, object oItem)
{
    if(GetTag(oItem) == LDR_TAG_OIL)
    {
        LdrRefuel(oPC, oItem);
        return;
    }

    if(LdrGetLightType(oItem) == LDR_LIGHT_NONE) return;

    if(LdrGetLitItem(oPC) == oItem) LdrExtinguish(oPC, "Gasisz płomień. Mrok natychmiast się przysuwa.");
    else LdrLight(oPC, oItem);
}

// ----------------------------------------------------------------
// Window
// ----------------------------------------------------------------

json LdrBuildItemList(object oPC)
{
    json jNameLbl = NuiLabel(NuiBind(LDR_BIND_ROW_NAME), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    json jFuelLbl = NuiLabel(NuiBind(LDR_BIND_ROW_FUEL), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jFuelLbl = NuiWidth(jFuelLbl, GetNuiScaleDimension(oPC, 120.0));

    json jCellRow = JsonArray();
    jCellRow = JsonArrayInsert(jCellRow, jNameLbl);
    jCellRow = JsonArrayInsert(jCellRow, jFuelLbl);

    json jCell = NuiGroup(NuiRow(jCellRow), TRUE, NUI_SCROLLBARS_NONE);
    jCell = NuiId(jCell, LDR_BTN_ROW);
    jCell = NuiEncouraged(jCell, NuiBind(LDR_BIND_ROW_ENC));

    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jCell, 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind(LDR_BIND_ROW_COUNT), GetNuiScaleDimension(oPC, 30.0));
    return NuiHeight(jList, GetNuiScaleDimension(oPC, 110.0));
}

json LdrBuildLogList(object oPC)
{
    json jLine = NuiLabel(NuiBind(LDR_BIND_LOG_LINE), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jLine = NuiStyleForegroundColor(jLine, NuiBind(LDR_BIND_LOG_COLOR));
    json jTmpl = JsonArrayInsert(JsonArray(), NuiListTemplateCell(jLine, 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind(LDR_BIND_LOG_COUNT), GetNuiScaleDimension(oPC, 22.0));
    return NuiHeight(jList, GetNuiScaleDimension(oPC, 130.0));
}

json LdrBuildBackground(object oPC, float fW, float fH)
{
    json jFill = NuiDrawListRect(JsonBool(TRUE), NuiColor(18, 14, 12, 235), JsonBool(TRUE),
        JsonFloat(0.0), NuiRect(0.0, 0.0, fW, fH),
        NUI_DRAW_LIST_ITEM_ORDER_BEFORE, NUI_DRAW_LIST_ITEM_RENDER_ALWAYS);
    return JsonArrayInsert(JsonArray(), jFill);
}

void LdrOpenWindow(object oPC)
{
    int nExisting = NuiFindWindow(oPC, LDR_WINDOW);
    if(nExisting)
    {
        NuiDestroy(oPC, nExisting);
        return;
    }

    float fW = GetNuiScaleDimension(oPC, 520.0);
    float fH = GetNuiScaleDimension(oPC, 560.0);
    float fBtnH = GetNuiScaleDimension(oPC, 32.0);

    json jStage = NuiLabel(NuiBind(LDR_BIND_STAGE_LBL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jStage = NuiStyleForegroundColor(jStage, NuiBind(LDR_BIND_STAGE_COLOR));
    jStage = NuiHeight(jStage, GetNuiScaleDimension(oPC, 28.0));

    json jDreadBar = NuiHeight(NuiProgress(NuiBind(LDR_BIND_DREAD_PCT)), GetNuiScaleDimension(oPC, 22.0));
    json jDreadLbl = NuiLabel(NuiBind(LDR_BIND_DREAD_LBL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jDreadLbl = NuiHeight(jDreadLbl, GetNuiScaleDimension(oPC, 20.0));

    json jFlameLbl = NuiLabel(NuiBind(LDR_BIND_FLAME_LBL), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jFlameLbl = NuiHeight(jFlameLbl, GetNuiScaleDimension(oPC, 22.0));
    json jFuelBar = NuiHeight(NuiProgress(NuiBind(LDR_BIND_FUEL_PCT)), GetNuiScaleDimension(oPC, 16.0));
    json jFuelLbl = NuiLabel(NuiBind(LDR_BIND_FUEL_LBL), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jFuelLbl = NuiHeight(jFuelLbl, GetNuiScaleDimension(oPC, 20.0));

    json jLightBtn = NuiId(NuiButton(NuiBind(LDR_BIND_LIGHT_LBL)), LDR_BTN_LIGHT);
    jLightBtn = NuiEnabled(jLightBtn, NuiBind(LDR_BIND_LIGHT_ENA));
    jLightBtn = NuiHeight(jLightBtn, fBtnH);
    json jRefuelBtn = NuiId(NuiButton(JsonString("Dolej oleju")), LDR_BTN_REFUEL);
    jRefuelBtn = NuiEnabled(jRefuelBtn, NuiBind(LDR_BIND_REFUEL_ENA));
    jRefuelBtn = NuiHeight(jRefuelBtn, fBtnH);
    json jCloseBtn = NuiId(NuiButton(JsonString("Zamknij")), LDR_BTN_CLOSE);
    jCloseBtn = NuiHeight(jCloseBtn, fBtnH);

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, jLightBtn);
    jBtnRow = JsonArrayInsert(jBtnRow, jRefuelBtn);
    jBtnRow = JsonArrayInsert(jBtnRow, jCloseBtn);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jStage);
    jCol = JsonArrayInsert(jCol, jDreadBar);
    jCol = JsonArrayInsert(jCol, jDreadLbl);
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 8.0));
    jCol = JsonArrayInsert(jCol, NuiLabel(JsonString("Źródła światła w sakwie:"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)));
    jCol = JsonArrayInsert(jCol, LdrBuildItemList(oPC));
    jCol = JsonArrayInsert(jCol, jFlameLbl);
    jCol = JsonArrayInsert(jCol, jFuelBar);
    jCol = JsonArrayInsert(jCol, jFuelLbl);
    jCol = JsonArrayInsert(jCol, NuiRow(jBtnRow));
    jCol = JsonArrayInsert(jCol, CreateEmptyRow(oPC, 8.0));
    jCol = JsonArrayInsert(jCol, NuiLabel(JsonString("Dziennik mroku:"), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)));
    jCol = JsonArrayInsert(jCol, LdrBuildLogList(oPC));

    json jRoot = NuiDrawList(NuiCol(jCol), JsonBool(FALSE), LdrBuildBackground(oPC, fW, fH));

    json jWin = NuiWindow(jRoot, JsonString("Latarnia i Trwoga"), NuiBind(LDR_WIN_GEOM),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(TRUE), JsonBool(FALSE), JsonBool(TRUE));

    float fX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH)) - fW) / 2.0;
    float fY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - fH) / 2.0;

    int nToken = NuiCreate(oPC, jWin, LDR_WINDOW, LDR_EV_SCRIPT);
    NuiSetBind(oPC, nToken, LDR_WIN_GEOM, NuiRect(fX, fY, fW, fH));
    LdrRefreshWindow(oPC);
}

void LdrFeedItems(object oPC, int nToken)
{
    object oSel = GetLocalObject(oPC, LDR_LVAR_SEL_ITEM);
    object oLit = LdrGetLitItem(oPC);

    json jNames = JsonArray();
    json jFuel = JsonArray();
    json jEnc = JsonArray();
    int nCount = 0;
    int bSelStillHeld = FALSE;

    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem))
    {
        int nType = LdrGetLightType(oItem);
        if(nType != LDR_LIGHT_NONE)
        {
            SetLocalObject(oPC, LDR_LVAR_ROW_ITEMS + IntToString(nCount), oItem);
            string sName = LdrLightName(nType);
            if(oItem == oLit) sName = "» " + sName + " (płonie)";
            jNames = JsonArrayInsert(jNames, JsonString(sName));
            jFuel = JsonArrayInsert(jFuel, JsonString(LdrFuelText(oItem)));
            jEnc = JsonArrayInsert(jEnc, JsonBool(oItem == oSel));
            if(oItem == oSel) bSelStillHeld = TRUE;
            nCount++;
        }
        oItem = GetNextItemInInventory(oPC);
    }

    if(!bSelStillHeld) DeleteLocalObject(oPC, LDR_LVAR_SEL_ITEM);

    NuiSetBind(oPC, nToken, LDR_BIND_ROW_COUNT, JsonInt(nCount));
    NuiSetBind(oPC, nToken, LDR_BIND_ROW_NAME, jNames);
    NuiSetBind(oPC, nToken, LDR_BIND_ROW_FUEL, jFuel);
    NuiSetBind(oPC, nToken, LDR_BIND_ROW_ENC, jEnc);
}

void LdrFeedLog(object oPC, int nToken)
{
    json jLog = LdrJournalGet(oPC);
    int nCount = JsonGetLength(jLog);
    json jLines = JsonArray();
    json jColors = JsonArray();
    int i;
    for(i = 0; i < nCount; i++)
    {
        json jRow = JsonArrayGet(jLog, i);
        int nKind = JsonGetInt(JsonObjectGet(jRow, "kind"));
        jLines = JsonArrayInsert(jLines, JsonObjectGet(jRow, "line"));
        if(nKind == LDR_JOURNAL_DREAD) jColors = JsonArrayInsert(jColors, NuiColor(210, 90, 80));
        else if(nKind == LDR_JOURNAL_FLAME) jColors = JsonArrayInsert(jColors, NuiColor(230, 180, 90));
        else jColors = JsonArrayInsert(jColors, NuiColor(190, 190, 190));
    }
    NuiSetBind(oPC, nToken, LDR_BIND_LOG_COUNT, JsonInt(nCount));
    NuiSetBind(oPC, nToken, LDR_BIND_LOG_LINE, jLines);
    NuiSetBind(oPC, nToken, LDR_BIND_LOG_COLOR, jColors);
}

void LdrFeedStatus(object oPC, int nToken)
{
    int nDread = GetLocalInt(oPC, LDR_LVAR_DREAD);
    int nStage = GetLocalInt(oPC, LDR_LVAR_STAGE);
    object oLit = LdrGetLitItem(oPC);
    object oSel = GetLocalObject(oPC, LDR_LVAR_SEL_ITEM);

    NuiSetBind(oPC, nToken, LDR_BIND_DREAD_PCT, JsonFloat(IntToFloat(nDread) / IntToFloat(LDR_DREAD_MAX)));
    NuiSetBind(oPC, nToken, LDR_BIND_DREAD_LBL, JsonString("Trwoga: " + IntToString(nDread / 10) + " / 100"));
    NuiSetBind(oPC, nToken, LDR_BIND_STAGE_LBL, JsonString(LdrStageName(nStage)));
    NuiSetBind(oPC, nToken, LDR_BIND_STAGE_COLOR, LdrStageColor(nStage));

    object oShown = GetIsObjectValid(oLit) ? oLit : oSel;
    if(GetIsObjectValid(oLit))
        NuiSetBind(oPC, nToken, LDR_BIND_FLAME_LBL, JsonString("Płonie: " + LdrLightName(LdrGetLightType(oLit))));
    else
        NuiSetBind(oPC, nToken, LDR_BIND_FLAME_LBL, JsonString("Brak płomienia. Ciemność nasłuchuje."));

    if(GetIsObjectValid(oShown))
    {
        NuiSetBind(oPC, nToken, LDR_BIND_FUEL_PCT, JsonFloat(IntToFloat(LdrFuelPct(oShown)) / 100.0));
        NuiSetBind(oPC, nToken, LDR_BIND_FUEL_LBL, JsonString("Paliwo: " + LdrFuelText(oShown)));
    }
    else
    {
        NuiSetBind(oPC, nToken, LDR_BIND_FUEL_PCT, JsonFloat(0.0));
        NuiSetBind(oPC, nToken, LDR_BIND_FUEL_LBL, JsonString("Wybierz źródło światła z listy."));
    }

    int nShownType = LdrGetLightType(oShown);
    int bCanRefuel = nShownType == LDR_LIGHT_LAMP || nShownType == LDR_LIGHT_LANTERN;
    NuiSetBind(oPC, nToken, LDR_BIND_REFUEL_ENA, JsonBool(bCanRefuel && GetIsObjectValid(GetItemPossessedBy(oPC, LDR_TAG_OIL))));
    NuiSetBind(oPC, nToken, LDR_BIND_LIGHT_ENA, JsonBool(GetIsObjectValid(oLit) || GetIsObjectValid(oSel)));
    NuiSetBind(oPC, nToken, LDR_BIND_LIGHT_LBL, JsonString(GetIsObjectValid(oLit) && (oLit == oSel || !GetIsObjectValid(oSel)) ? "Zgaś" : "Zapal"));
}

void LdrRefreshWindow(object oPC)
{
    int nToken = NuiFindWindow(oPC, LDR_WINDOW);
    if(!nToken) return;
    LdrFeedStatus(oPC, nToken);
    LdrFeedItems(oPC, nToken);
    LdrFeedLog(oPC, nToken);
}

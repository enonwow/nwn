// lib_fish.nss — core logic, NUI window and state machine for Mroczne Wody
#include "lib_fish_def"

// Forward declarations
void FishSetState(object oPC, int nToken, int nState);
void FishScheduleBite(object oPC, int nToken, int nTimerId);
void FishBiteMissed(object oPC, int nToken, int nTimerId);
void FishResolveReel(object oPC, int nToken);
json FishBuildScene(object oPC);

// ----------------------------------------------------------------
// DrawList water scene
// ----------------------------------------------------------------

json FishBuildScene(object oPC)
{
    int nState = GetLocalInt(oPC, FISH_LVAR_STATE);
    float fW   = GetNuiScaleDimension(oPC, FISH_WIN_W - 20.0);
    float fH   = GetNuiScaleDimension(oPC, FISH_CANVAS_H);
    float fHalf = fW / 2.0;

    json jDl = JsonArray();

    // --- Water background ---
    jDl = JsonArrayInsert(jDl, NuiDrawListRect(
        JsonBool(TRUE),
        NuiRect(0.0, 0.0, fW, fH),
        JsonBool(TRUE),
        JsonFloat(1.0),
        NuiColor(4, 14, 32),
        NUI_DRAW_LIST_ITEM_ORDER_BEFORE,
        NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));

    // Shimmer stripes
    int i;
    for(i = 0; i < 4; i++)
    {
        float fY = GetNuiScaleDimension(oPC, 55.0 + IntToFloat(i) * 22.0);
        float fA = GetNuiScaleDimension(oPC, fW * 0.8);
        float fX = (fW - fA) / 2.0;
        jDl = JsonArrayInsert(jDl, NuiDrawListRect(
            JsonBool(TRUE),
            NuiRect(fX, fY, fA, GetNuiScaleDimension(oPC, 1.5)),
            JsonBool(TRUE),
            JsonFloat(0.0),
            NuiColor(12, 38, 65),
            NUI_DRAW_LIST_ITEM_ORDER_BEFORE,
            NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));
    }

    // Moon reflection (top-right quadrant)
    float fMX = fW * 0.78;
    float fMY = GetNuiScaleDimension(oPC, 28.0);
    float fMR = GetNuiScaleDimension(oPC, 18.0);
    jDl = JsonArrayInsert(jDl, NuiDrawListCircle(
        JsonBool(TRUE),
        NuiRect(fMX - fMR, fMY - fMR, fMR * 2.0, fMR * 2.0),
        JsonBool(TRUE),
        JsonFloat(0.0),
        NuiColor(200, 195, 170),
        NUI_DRAW_LIST_ITEM_ORDER_BEFORE,
        NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));

    if(nState == FISH_STATE_IDLE)
    {
        // No bobber — just the horizon text
        jDl = JsonArrayInsert(jDl, NuiDrawListText(
            JsonBool(TRUE),
            NuiColor(60, 90, 130),
            NuiRect(0.0, fH * 0.6, fW, GetNuiScaleDimension(oPC, 20.0)),
            JsonString("— rzuć wędkę, by zacząć —"),
            NUI_DRAW_LIST_ITEM_ORDER_BEFORE,
            NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));
        return jDl;
    }

    // Fishing line: thin vertical rect from top-center down to bobber
    float fBobX  = fHalf;
    float fBobY  = fH * 0.52;
    float fLineW = GetNuiScaleDimension(oPC, 1.5);

    jDl = JsonArrayInsert(jDl, NuiDrawListRect(
        JsonBool(TRUE),
        NuiRect(fBobX - fLineW / 2.0, 0.0, fLineW, fBobY),
        JsonBool(TRUE),
        JsonFloat(0.0),
        NuiColor(180, 160, 110),
        NUI_DRAW_LIST_ITEM_ORDER_BEFORE,
        NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));

    // Bobber top (red)
    float fBR = GetNuiScaleDimension(oPC, 7.0);
    jDl = JsonArrayInsert(jDl, NuiDrawListCircle(
        JsonBool(TRUE),
        NuiRect(fBobX - fBR, fBobY - fBR * 2.0, fBR * 2.0, fBR * 2.0),
        JsonBool(TRUE),
        JsonFloat(0.0),
        NuiColor(210, 30, 20),
        NUI_DRAW_LIST_ITEM_ORDER_BEFORE,
        NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));

    // Bobber bottom (white)
    jDl = JsonArrayInsert(jDl, NuiDrawListCircle(
        JsonBool(TRUE),
        NuiRect(fBobX - fBR, fBobY, fBR * 2.0, fBR * 2.0),
        JsonBool(TRUE),
        JsonFloat(0.0),
        NuiColor(230, 225, 210),
        NUI_DRAW_LIST_ITEM_ORDER_BEFORE,
        NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));

    if(nState == FISH_STATE_BITE)
    {
        // Ripple rings around bobber
        float fR1 = GetNuiScaleDimension(oPC, 20.0);
        float fR2 = GetNuiScaleDimension(oPC, 36.0);
        jDl = JsonArrayInsert(jDl, NuiDrawListCircle(
            JsonBool(TRUE),
            NuiRect(fBobX - fR1, fBobY + fBR - fR1 / 2.0, fR1 * 2.0, fR1),
            JsonBool(FALSE),
            JsonFloat(GetNuiScaleDimension(oPC, 2.0)),
            NuiColor(60, 140, 200),
            NUI_DRAW_LIST_ITEM_ORDER_BEFORE,
            NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));
        jDl = JsonArrayInsert(jDl, NuiDrawListCircle(
            JsonBool(TRUE),
            NuiRect(fBobX - fR2, fBobY + fBR - fR2 / 4.0, fR2 * 2.0, fR2 * 0.6),
            JsonBool(FALSE),
            JsonFloat(GetNuiScaleDimension(oPC, 1.0)),
            NuiColor(40, 100, 160),
            NUI_DRAW_LIST_ITEM_ORDER_BEFORE,
            NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));
    }

    if(nState == FISH_STATE_MISSED || nState == FISH_STATE_RESULT)
    {
        string sMsg = (nState == FISH_STATE_MISSED)
            ? "~ ryba uciekła... ~"
            : "~ zarzuć ponownie ~";
        jDl = JsonArrayInsert(jDl, NuiDrawListText(
            JsonBool(TRUE),
            NuiColor(100, 70, 50),
            NuiRect(0.0, fH * 0.75, fW, GetNuiScaleDimension(oPC, 18.0)),
            JsonString(sMsg),
            NUI_DRAW_LIST_ITEM_ORDER_BEFORE,
            NUI_DRAW_LIST_ITEM_RENDER_ALWAYS));
    }

    return jDl;
}

// ----------------------------------------------------------------
// Status text per state
// ----------------------------------------------------------------

string FishStateLabel(int nState)
{
    switch(nState)
    {
        case FISH_STATE_IDLE:   return "Czekaj na moment ciszy...";
        case FISH_STATE_CAST:   return "Spławik kołysze się w nurtcie...";
        case FISH_STATE_BITE:   return "!! ZACIĄGNIJ TERAZ !!";
        case FISH_STATE_MISSED: return "Ryba opadła w głębiny.";
        case FISH_STATE_REEL:   return "Ciągniesz...";
        case FISH_STATE_RESULT: return "Sprawdź ekwipunek.";
    }
    return "";
}

// ----------------------------------------------------------------
// Bind refresh
// ----------------------------------------------------------------

void FishRefreshBinds(object oPC, int nToken)
{
    int nState = GetLocalInt(oPC, FISH_LVAR_STATE);
    int nZone  = GetLocalInt(oPC, FISH_LVAR_ZONE);

    NuiSetBind(oPC, nToken, FISH_BIND_STATUS, JsonString(FishStateLabel(nState)));
    NuiSetBind(oPC, nToken, FISH_BIND_ZONE,   JsonString(FishZoneName(nZone)));
    NuiSetBind(oPC, nToken, FISH_BIND_SCENE,  FishBuildScene(oPC));

    int bCanCast   = (nState == FISH_STATE_IDLE || nState == FISH_STATE_MISSED || nState == FISH_STATE_RESULT);
    int bCanStrike = (nState == FISH_STATE_BITE);
    NuiSetBind(oPC, nToken, FISH_BIND_CAST_EN, JsonBool(bCanCast));
    NuiSetBind(oPC, nToken, FISH_BIND_STRK_EN, JsonBool(bCanStrike));

    int nTotal = FishGetTotalCaught(oPC);
    NuiSetBind(oPC, nToken, FISH_BIND_CAUGHT, JsonString("Złowiono: " + IntToString(nTotal)));

    json jBest = FishGetPersonalBest(oPC);
    if(JsonGetType(jBest) == JSON_TYPE_NULL)
        NuiSetBind(oPC, nToken, FISH_BIND_BEST, JsonString("Rekord: —"));
    else
    {
        string sBestName   = JsonGetString(JsonObjectGet(jBest, "fish_name"));
        int    nBestWeight = JsonGetInt(JsonObjectGet(jBest, "weight_g"));
        NuiSetBind(oPC, nToken, FISH_BIND_BEST,
            JsonString("Rekord: " + sBestName + " (" + FishFormatWeight(nBestWeight) + ")"));
    }
}

// ----------------------------------------------------------------
// State machine
// ----------------------------------------------------------------

void FishSetState(object oPC, int nToken, int nState)
{
    SetLocalInt(oPC, FISH_LVAR_STATE, nState);
    FishRefreshBinds(oPC, nToken);
}

void FishBiteMissed(object oPC, int nToken, int nTimerId)
{
    // Guard against stale delayed call after a strike already resolved this timer
    if(GetLocalInt(oPC, FISH_LVAR_TIMER) != nTimerId) return;
    if(GetLocalInt(oPC, FISH_LVAR_STATE) != FISH_STATE_BITE) return;

    FishSetState(oPC, nToken, FISH_STATE_MISSED);
    FloatingTextStringOnCreature("*Spławik zatonął... za wolno.*", oPC, FALSE);
}

void FishScheduleBite(object oPC, int nToken, int nTimerId)
{
    if(GetLocalInt(oPC, FISH_LVAR_TIMER) != nTimerId) return;
    if(GetLocalInt(oPC, FISH_LVAR_STATE) != FISH_STATE_CAST) return;

    FishSetState(oPC, nToken, FISH_STATE_BITE);
    FloatingTextStringOnCreature("*Spławik szarpie — ZACIĄGNIJ!*", oPC, FALSE);

    // 2.5 second window to click strike
    DelayCommand(2.5, FishBiteMissed(oPC, nToken, nTimerId));
}

// ----------------------------------------------------------------
// Fish selection
// ----------------------------------------------------------------

json FishRollCatch(int nZone, object oPC)
{
    json jTable = FishGetZoneTable(nZone);
    int nCount  = JsonGetLength(jTable);
    if(nCount == 0) return JsonNull();

    // Build weighted pool: common=8, uncommon=4, rare=2, legendary=1
    json jPool = JsonArray();
    int i;
    for(i = 0; i < nCount; i++)
    {
        json jF = JsonArrayGet(jTable, i);
        int nRarity = JsonGetInt(JsonObjectGet(jF, "rarity"));
        int nWeight;
        switch(nRarity)
        {
            case FISH_RARITY_COMMON:    nWeight = 8; break;
            case FISH_RARITY_UNCOMMON:  nWeight = 4; break;
            case FISH_RARITY_RARE:      nWeight = 2; break;
            default:                    nWeight = 1; break;
        }
        int w;
        for(w = 0; w < nWeight; w++)
            jPool = JsonArrayInsert(jPool, jF);
    }

    int nPoolSize = JsonGetLength(jPool);
    int nRoll     = Random(nPoolSize);
    return JsonArrayGet(jPool, nRoll);
}

void FishResolveReel(object oPC, int nToken)
{
    int nZone = GetLocalInt(oPC, FISH_LVAR_ZONE);
    json jFish = FishRollCatch(nZone, oPC);

    if(JsonGetType(jFish) == JSON_TYPE_NULL)
    {
        FloatingTextStringOnCreature("*Nic. Ciemna woda oddaje tylko ciszę.*", oPC, FALSE);
        FishSetState(oPC, nToken, FISH_STATE_RESULT);
        return;
    }

    int    nFishId   = JsonGetInt   (JsonObjectGet(jFish, "id"));
    string sFishName = JsonGetString(JsonObjectGet(jFish, "name"));
    string sFishDesc = JsonGetString(JsonObjectGet(jFish, "desc"));
    int    nMin      = JsonGetInt   (JsonObjectGet(jFish, "weight_min"));
    int    nMax      = JsonGetInt   (JsonObjectGet(jFish, "weight_max"));
    int    nFoodHp   = JsonGetInt   (JsonObjectGet(jFish, "food_hp"));
    int    nCorrupt  = JsonGetInt   (JsonObjectGet(jFish, "is_corrupted"));
    int    nRarity   = JsonGetInt   (JsonObjectGet(jFish, "rarity"));
    string sResRef   = JsonGetString(JsonObjectGet(jFish, "item_resref"));

    int nWeight = nMin + Random(nMax - nMin + 1);
    string sWeightStr = FishFormatWeight(nWeight);

    // Create physical item in PC inventory (rename vanilla food placeholder)
    object oItem = CreateItemOnObject(sResRef, oPC, 1);
    if(GetIsObjectValid(oItem))
    {
        SetName(oItem, sFishName + " (" + sWeightStr + ")");
        SetDescription(oItem, sFishDesc + "\n\nMasa: " + sWeightStr + ".");
        // Tag encodes food_hp so OnActivateItem scripts can read it
        SetLocalInt(oItem, "FISH_FOOD_HP",    nFoodHp);
        SetLocalInt(oItem, "FISH_CORRUPTED",  nCorrupt);
        SetLocalInt(oItem, "FISH_ID",         nFishId);
    }

    FishLogCatch(oPC, nFishId, sFishName, nWeight, nZone);
    FishSetState(oPC, nToken, FISH_STATE_RESULT);

    string sRarityTag;
    switch(nRarity)
    {
        case FISH_RARITY_UNCOMMON:  sRarityTag = " [rzadka]";   break;
        case FISH_RARITY_RARE:      sRarityTag = " [cenna!]";   break;
        case FISH_RARITY_LEGENDARY: sRarityTag = " [LEGENDA!]"; break;
        default:                    sRarityTag = "";             break;
    }

    if(nCorrupt)
        FloatingTextStringOnCreature("*" + sFishName + sRarityTag + " — " + sWeightStr + ". Nie jedz tego.*", oPC, FALSE);
    else
        FloatingTextStringOnCreature("*Złowiono: " + sFishName + sRarityTag + " — " + sWeightStr + ".*", oPC, FALSE);
}

// ----------------------------------------------------------------
// Window construction
// ----------------------------------------------------------------

void FishOpenWindow(object oPC, int nZone)
{
    int nExist = NuiFindWindow(oPC, FISH_WINDOW);
    if(nExist != 0)
    {
        NuiDestroy(oPC, nExist);
    }

    SetLocalInt(oPC, FISH_LVAR_ZONE,  nZone);
    SetLocalInt(oPC, FISH_LVAR_STATE, FISH_STATE_IDLE);
    // Bump timer ID so any lingering delayed calls are silently dropped
    SetLocalInt(oPC, FISH_LVAR_TIMER, GetLocalInt(oPC, FISH_LVAR_TIMER) + 1);

    float fW  = GetNuiScaleDimension(oPC, FISH_WIN_W);
    float fH  = GetNuiScaleDimension(oPC, FISH_WIN_H);
    float fBH = GetNuiScaleDimension(oPC, 32.0);

    // Water canvas (placeholder group — draw list bound later via FISH_BIND_SCENE)
    json jCanvas = NuiGroup(NuiSpacer(), FALSE, NUI_SCROLLBARS_NONE);
    jCanvas = NuiHeight(jCanvas, GetNuiScaleDimension(oPC, FISH_CANVAS_H));
    jCanvas = NuiDrawList(jCanvas, JsonBool(FALSE), NuiBind(FISH_BIND_SCENE));

    // Status label (large)
    json jStatusLbl = NuiLabel(NuiBind(FISH_BIND_STATUS), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jStatusLbl = NuiHeight(jStatusLbl, GetNuiScaleDimension(oPC, 36.0));

    // Strike button (prominent, normally disabled)
    json jStrikeBtn = NuiButton(JsonString("ZACIĄGNIJ!"));
    jStrikeBtn = NuiId(jStrikeBtn, FISH_BTN_STRIKE);
    jStrikeBtn = NuiEnabled(jStrikeBtn, NuiBind(FISH_BIND_STRK_EN));
    jStrikeBtn = NuiHeight(jStrikeBtn, GetNuiScaleDimension(oPC, 42.0));

    // Cast button
    json jCastBtn = NuiButton(JsonString("Zarzuć wędkę"));
    jCastBtn = NuiId(jCastBtn, FISH_BTN_CAST);
    jCastBtn = NuiEnabled(jCastBtn, NuiBind(FISH_BIND_CAST_EN));
    jCastBtn = NuiWidth(jCastBtn, GetNuiScaleDimension(oPC, 160.0));
    jCastBtn = NuiHeight(jCastBtn, fBH);

    // Close button
    json jCloseBtn = NuiButton(JsonString("Zamknij"));
    jCloseBtn = NuiId(jCloseBtn, FISH_BTN_CLOSE);
    jCloseBtn = NuiWidth(jCloseBtn, GetNuiScaleDimension(oPC, 100.0));
    jCloseBtn = NuiHeight(jCloseBtn, fBH);

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, jCastBtn);
    jBtnRow = JsonArrayInsert(jBtnRow, NuiSpacer());
    jBtnRow = JsonArrayInsert(jBtnRow, jCloseBtn);

    // Info strip (zone, total caught, record)
    json jZoneLbl = NuiLabel(NuiBind(FISH_BIND_ZONE), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jZoneLbl = NuiHeight(jZoneLbl, GetNuiScaleDimension(oPC, 20.0));

    json jCaughtLbl = NuiLabel(NuiBind(FISH_BIND_CAUGHT), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jCaughtLbl = NuiHeight(jCaughtLbl, GetNuiScaleDimension(oPC, 20.0));

    json jBestLbl = NuiLabel(NuiBind(FISH_BIND_BEST), JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jBestLbl = NuiHeight(jBestLbl, GetNuiScaleDimension(oPC, 20.0));

    json jInfoRow = JsonArray();
    jInfoRow = JsonArrayInsert(jInfoRow, jZoneLbl);
    jInfoRow = JsonArrayInsert(jInfoRow, NuiSpacer());
    jInfoRow = JsonArrayInsert(jInfoRow, jCaughtLbl);
    jInfoRow = JsonArrayInsert(jInfoRow, NuiSpacer());
    jInfoRow = JsonArrayInsert(jInfoRow, jBestLbl);

    // Assemble column
    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jCanvas);
    jCol = JsonArrayInsert(jCol, jStatusLbl);
    jCol = JsonArrayInsert(jCol, jStrikeBtn);
    jCol = JsonArrayInsert(jCol, NuiRow(jBtnRow));
    jCol = JsonArrayInsert(jCol, NuiRow(jInfoRow));

    json jRoot = NuiCol(jCol);

    json jWin = NuiWindow(
        jRoot,
        JsonString("Mroczne Wody"),
        NuiBind(FISH_WIN_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE),
        JsonBool(TRUE));

    int nToken = NuiCreate(oPC, jWin, FISH_WINDOW, FISH_EV_SCRIPT);

    NuiSetBind(oPC, nToken, FISH_WIN_GEOM, NuiRect(-1.0, -1.0, fW, fH));
    FishRefreshBinds(oPC, nToken);
}

// ----------------------------------------------------------------
// Called when player clicks "Zarzuć wędkę"
// ----------------------------------------------------------------

void FishDoCast(object oPC, int nToken)
{
    int nState = GetLocalInt(oPC, FISH_LVAR_STATE);
    if(nState != FISH_STATE_IDLE && nState != FISH_STATE_MISSED && nState != FISH_STATE_RESULT)
        return;

    // Bump timer so stale bites are silently dropped
    int nTimerId = GetLocalInt(oPC, FISH_LVAR_TIMER) + 1;
    SetLocalInt(oPC, FISH_LVAR_TIMER, nTimerId);

    FishSetState(oPC, nToken, FISH_STATE_CAST);

    // Bite delay: 5–20 seconds
    float fDelay = 5.0 + IntToFloat(Random(16));
    DelayCommand(fDelay, FishScheduleBite(oPC, nToken, nTimerId));
}

// ----------------------------------------------------------------
// Called when player clicks "ZACIĄGNIJ!"
// ----------------------------------------------------------------

void FishDoStrike(object oPC, int nToken)
{
    if(GetLocalInt(oPC, FISH_LVAR_STATE) != FISH_STATE_BITE)
        return;

    // Bump timer — this cancels the pending FishBiteMissed call
    SetLocalInt(oPC, FISH_LVAR_TIMER, GetLocalInt(oPC, FISH_LVAR_TIMER) + 1);

    FishSetState(oPC, nToken, FISH_STATE_REEL);
    DelayCommand(0.6, FishResolveReel(oPC, nToken));
}

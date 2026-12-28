#include "sql_alc"

void CreateAlcWindow(object oPC);
void CreateAlcBook(object oPC);
void AlcBrewTick(object oPC, int nTok, int nSession, int nTick);

// ----------------------------------------------------------------
// Helpers
// ----------------------------------------------------------------

void AlcMsg(object oPC, string sMsg)
{
    SendMessageToPC(oPC, "[Alchemia] " + sMsg);
}

int AlcAbs(int n)
{
    return n < 0 ? -n : n;
}

int AlcClamp(int n, int nMin, int nMax)
{
    if(n < nMin) return nMin;
    if(n > nMax) return nMax;
    return n;
}

string AlcQualityName(int nQuality)
{
    if(nQuality < ALC_MIN_QUALITY) return "Zepsuty";
    if(nQuality < 60) return "Mierny";
    if(nQuality < 85) return "Dobry";
    return "Mistrzowski";
}

int AlcQualityPotency(int nQuality)
{
    if(nQuality < 60) return 70;
    if(nQuality < 85) return 100;
    return 130;
}

string AlcPrettyIngredients(string sIngredients)
{
    string sOut = "";
    int nLen = GetStringLength(sIngredients);
    int i;
    for(i = 0; i < nLen; i++)
    {
        string sCh = GetSubString(sIngredients, i, 1);
        if(sCh == ",") continue;
        if(sOut != "") sOut += ", ";
        sOut += AlcIngName(StringToInt(sCh));
    }
    return sOut;
}

// ----------------------------------------------------------------
// Inventory
// ----------------------------------------------------------------

int AlcCountIngredient(object oPC, int nIng)
{
    string sTag = AlcIngTag(nIng);
    int nCount = 0;
    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem))
    {
        if(GetTag(oItem) == sTag) nCount += GetItemStackSize(oItem);
        oItem = GetNextItemInInventory(oPC);
    }
    return nCount;
}

void AlcConsumeIngredient(object oPC, int nIng)
{
    string sTag = AlcIngTag(nIng);
    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem))
    {
        if(GetTag(oItem) == sTag)
        {
            int nStack = GetItemStackSize(oItem);
            if(nStack > 1) SetItemStackSize(oItem, nStack - 1);
            else DestroyObject(oItem);
            return;
        }
        oItem = GetNextItemInInventory(oPC);
    }
}

// Public entry point for loot tables / gathering scripts.
void AlcGiveIngredient(object oPC, int nIng, int nQty = 1)
{
    int i;
    for(i = 0; i < nQty; i++)
    {
        object oItem = CreateItemOnObject(ALC_ING_RESREF, oPC, 1, AlcIngTag(nIng));
        if(GetIsObjectValid(oItem)) SetName(oItem, AlcIngName(nIng));
    }
}

// ----------------------------------------------------------------
// Window binds
// ----------------------------------------------------------------

void AlcFeedEntries(object oPC, int nTok)
{
    json jEntries = JsonArray();
    jEntries = JsonArrayInsert(jEntries, NuiComboEntry("— brak —", 0));
    int i;
    for(i = 0; i < ALC_ING_COUNT; i++)
    {
        string sText = AlcIngName(i) + " (x" + IntToString(AlcCountIngredient(oPC, i)) + ")";
        jEntries = JsonArrayInsert(jEntries, NuiComboEntry(sText, i + 1));
    }
    NuiSetBind(oPC, nTok, ALC_BIND_ENTRIES, jEntries);
}

void AlcFeedSkill(object oPC, int nTok)
{
    int nLvl = AlcGetSkillLevel(oPC);
    string sText = "Stopień sztuki: " + IntToString(nLvl) + "/" + IntToString(ALC_SKILL_MAX_LEVEL)
        + "   Uwarzone: " + IntToString(AlcGetBrewedCount(oPC))
        + "   Zmarnowane: " + IntToString(AlcGetRuinedCount(oPC));
    NuiSetBind(oPC, nTok, ALC_BIND_SKILL, JsonString(sText));
}

void AlcFeedWindow(object oPC, int nTok)
{
    AlcFeedEntries(oPC, nTok);
    AlcFeedSkill(oPC, nTok);
    NuiSetBind(oPC, nTok, ALC_BIND_SLOT1, JsonInt(0));
    NuiSetBind(oPC, nTok, ALC_BIND_SLOT2, JsonInt(0));
    NuiSetBind(oPC, nTok, ALC_BIND_SLOT3, JsonInt(0));
    NuiSetBind(oPC, nTok, ALC_BIND_HEAT, JsonInt(30));
    NuiSetBind(oPC, nTok, ALC_BIND_TEMP, JsonFloat(IntToFloat(ALC_START_TEMP) / 100.0));
    NuiSetBind(oPC, nTok, ALC_BIND_ENABLED, JsonBool(TRUE));
    NuiSetBind(oPC, nTok, ALC_BIND_STATUS,
        JsonString("Kociołek stygnie w ciszy. Wybierz dwa lub trzy składniki i rozpal ogień."));
}

void AlcSetStatus(object oPC, int nTok, string sText)
{
    if(NuiFindWindow(oPC, ALC_WINDOW) != nTok || nTok == 0) return;
    NuiSetBind(oPC, nTok, ALC_BIND_STATUS, JsonString(sText));
}

// ----------------------------------------------------------------
// Window layout
// ----------------------------------------------------------------

json AlcSlotRow(object oPC, string sLabel, string sBind)
{
    json jLbl = NuiLabel(JsonString(sLabel), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jLbl = NuiWidth(jLbl, GetNuiScaleDimension(oPC, 90.0));

    json jCombo = NuiCombo(NuiBind(ALC_BIND_ENTRIES), NuiBind(sBind));
    jCombo = NuiEnabled(jCombo, NuiBind(ALC_BIND_ENABLED));
    jCombo = NuiHeight(jCombo, GetNuiScaleDimension(oPC, 30.0));

    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, jLbl);
    jRow = JsonArrayInsert(jRow, jCombo);
    return NuiRow(jRow);
}

json AlcBuildLayout(object oPC)
{
    float fBtnH = GetNuiScaleDimension(oPC, 32.0);
    float fLblH = GetNuiScaleDimension(oPC, 26.0);

    json jTitle = NuiLabel(JsonString("Pracownia Alchemika"),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jTitle = NuiStyleForegroundColor(jTitle, GetNuiColorNwnGold());
    jTitle = NuiHeight(jTitle, GetNuiScaleDimension(oPC, 30.0));

    json jSkill = NuiLabel(NuiBind(ALC_BIND_SKILL),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jSkill = NuiHeight(jSkill, fLblH);

    json jFuelLbl = NuiLabel(JsonString("Ogień pod kociołkiem:"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jFuelLbl = NuiHeight(jFuelLbl, fLblH);

    json jFuel = NuiSlider(NuiBind(ALC_BIND_HEAT), JsonInt(0), JsonInt(100), JsonInt(1));
    jFuel = NuiHeight(jFuel, GetNuiScaleDimension(oPC, 30.0));

    json jTempLbl = NuiLabel(JsonString("Żar w kociołku:"),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jTempLbl = NuiHeight(jTempLbl, fLblH);

    json jTemp = NuiProgress(NuiBind(ALC_BIND_TEMP));
    jTemp = NuiStyleForegroundColor(jTemp, NuiColor(200, 90, 40));
    jTemp = NuiHeight(jTemp, GetNuiScaleDimension(oPC, 22.0));

    json jStatus = NuiLabel(NuiBind(ALC_BIND_STATUS),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jStatus = NuiHeight(jStatus, GetNuiScaleDimension(oPC, 80.0));

    json jBrew = NuiId(NuiButton(JsonString("Warz")), ALC_BTN_BREW);
    jBrew = NuiEnabled(jBrew, NuiBind(ALC_BIND_ENABLED));
    jBrew = NuiHeight(jBrew, fBtnH);
    json jBook = NuiId(NuiButton(JsonString("Księga Receptur")), ALC_BTN_BOOK);
    jBook = NuiHeight(jBook, fBtnH);

    json jBtnRow = JsonArray();
    jBtnRow = JsonArrayInsert(jBtnRow, jBrew);
    jBtnRow = JsonArrayInsert(jBtnRow, jBook);

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jTitle);
    jCol = JsonArrayInsert(jCol, jSkill);
    jCol = JsonArrayInsert(jCol, AlcSlotRow(oPC, "Składnik I:", ALC_BIND_SLOT1));
    jCol = JsonArrayInsert(jCol, AlcSlotRow(oPC, "Składnik II:", ALC_BIND_SLOT2));
    jCol = JsonArrayInsert(jCol, AlcSlotRow(oPC, "Składnik III:", ALC_BIND_SLOT3));
    jCol = JsonArrayInsert(jCol, jFuelLbl);
    jCol = JsonArrayInsert(jCol, jFuel);
    jCol = JsonArrayInsert(jCol, jTempLbl);
    jCol = JsonArrayInsert(jCol, jTemp);
    jCol = JsonArrayInsert(jCol, jStatus);
    jCol = JsonArrayInsert(jCol, NuiRow(jBtnRow));
    return NuiCol(jCol);
}

void CreateAlcWindow(object oPC)
{
    if(NuiFindWindow(oPC, ALC_WINDOW) != 0) return;

    float fW = GetNuiScaleDimension(oPC, ALC_W);
    float fH = GetNuiScaleDimension(oPC, ALC_H);
    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH)) - fW) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - fH) / 2.0;

    json jWin = NuiWindow(AlcBuildLayout(oPC),
        JsonString("Alchemia"),
        NuiBind(ALC_BIND_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE),
        JsonBool(TRUE));

    int nTok = NuiCreate(oPC, jWin, ALC_WINDOW, ALC_EV_SCRIPT);
    NuiSetBind(oPC, nTok, ALC_BIND_GEOM, NuiRect(fCX, fCY, fW, fH));
    AlcFeedWindow(oPC, nTok);
}

// ----------------------------------------------------------------
// Grimoire (known recipes)
// ----------------------------------------------------------------

json AlcBuildBookRow(object oPC)
{
    json jName = NuiLabel(NuiBind(ALC_BIND_BOOK_NAME),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));
    jName = NuiWidth(jName, GetNuiScaleDimension(oPC, 170.0));

    json jIng = NuiLabel(NuiBind(ALC_BIND_BOOK_ING),
        JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE));

    json jHeat = NuiLabel(NuiBind(ALC_BIND_BOOK_HEAT),
        JsonInt(NUI_HALIGN_RIGHT), JsonInt(NUI_VALIGN_MIDDLE));
    jHeat = NuiWidth(jHeat, GetNuiScaleDimension(oPC, 80.0));

    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, jName);
    jRow = JsonArrayInsert(jRow, jIng);
    jRow = JsonArrayInsert(jRow, jHeat);
    return NuiRow(jRow);
}

void AlcFeedBook(object oPC, int nTok)
{
    json jIds = AlcGetKnownIds(oPC);
    json jNames = JsonArray();
    json jIngs = JsonArray();
    json jHeats = JsonArray();
    int nLen = JsonGetLength(jIds);
    int i;
    for(i = 0; i < nLen; i++)
    {
        json jRec = AlcGetRecipe(JsonGetInt(JsonArrayGet(jIds, i)));
        if(JsonGetType(jRec) != JSON_TYPE_OBJECT) continue;
        jNames = JsonArrayInsert(jNames, JsonObjectGet(jRec, "name"));
        jIngs = JsonArrayInsert(jIngs,
            JsonString(AlcPrettyIngredients(JsonGetString(JsonObjectGet(jRec, "ingredients")))));
        jHeats = JsonArrayInsert(jHeats,
            JsonString("żar " + IntToString(JsonGetInt(JsonObjectGet(jRec, "heat")))));
    }
    NuiSetBind(oPC, nTok, ALC_BIND_BOOK_LEN, JsonInt(JsonGetLength(jNames)));
    NuiSetBind(oPC, nTok, ALC_BIND_BOOK_NAME, jNames);
    NuiSetBind(oPC, nTok, ALC_BIND_BOOK_ING, jIngs);
    NuiSetBind(oPC, nTok, ALC_BIND_BOOK_HEAT, jHeats);
    NuiSetBind(oPC, nTok, ALC_BIND_BOOK_SUM,
        JsonString("Odkryte receptury: " + IntToString(JsonGetLength(jNames))
            + " / " + IntToString(AlcCountRecipes())
            + ". Reszta stron pozostaje pusta — dopóki jej nie wypalisz w kociołku."));
}

void CreateAlcBook(object oPC)
{
    if(NuiFindWindow(oPC, ALC_WIN_BOOK) != 0) return;

    json jTmpl = JsonArrayInsert(JsonArray(),
        NuiListTemplateCell(AlcBuildBookRow(oPC), 0.0, TRUE));
    json jList = NuiList(jTmpl, NuiBind(ALC_BIND_BOOK_LEN),
        GetNuiScaleDimension(oPC, 32.0), TRUE, NUI_SCROLLBARS_Y);
    jList = NuiHeight(jList, GetNuiScaleDimension(oPC, ALC_BOOK_H - 130.0));

    json jSum = NuiLabel(NuiBind(ALC_BIND_BOOK_SUM),
        JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    jSum = NuiHeight(jSum, GetNuiScaleDimension(oPC, 44.0));

    json jClose = NuiId(NuiButton(JsonString("Zamknij księgę")), ALC_BTN_BOOK_CLOSE);
    jClose = NuiHeight(jClose, GetNuiScaleDimension(oPC, 32.0));

    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, jList);
    jCol = JsonArrayInsert(jCol, jSum);
    jCol = JsonArrayInsert(jCol, jClose);

    float fW = GetNuiScaleDimension(oPC, ALC_BOOK_W);
    float fH = GetNuiScaleDimension(oPC, ALC_BOOK_H);
    float fCX = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH)) - fW) / 2.0;
    float fCY = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - fH) / 2.0;

    json jWin = NuiWindow(NuiCol(jCol),
        JsonString("Księga Receptur"),
        NuiBind(ALC_BIND_BOOK_GEOM),
        JsonBool(FALSE),
        JsonBool(FALSE),
        JsonBool(TRUE),
        JsonBool(FALSE),
        JsonBool(TRUE));

    int nTok = NuiCreate(oPC, jWin, ALC_WIN_BOOK, ALC_EV_SCRIPT);
    NuiSetBind(oPC, nTok, ALC_BIND_BOOK_GEOM, NuiRect(fCX, fCY, fW, fH));
    AlcFeedBook(oPC, nTok);
}

// ----------------------------------------------------------------
// Brewing
// ----------------------------------------------------------------

// Closing the window or overheating invalidates pending ticks via the session counter.
void AlcEndBrew(object oPC, int nTok, string sStatus)
{
    SetLocalInt(oPC, ALC_LVAR_SESSION, GetLocalInt(oPC, ALC_LVAR_SESSION) + 1);
    DeleteLocalInt(oPC, ALC_LVAR_BREWING);
    if(NuiFindWindow(oPC, ALC_WINDOW) != nTok || nTok == 0) return;
    NuiSetBind(oPC, nTok, ALC_BIND_ENABLED, JsonBool(TRUE));
    NuiSetBind(oPC, nTok, ALC_BIND_STATUS, JsonString(sStatus));
    AlcFeedEntries(oPC, nTok);
    AlcFeedSkill(oPC, nTok);
}

void AlcExplode(object oPC, int nTok)
{
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_FIREBALL), GetLocation(oPC));
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(d6(2), DAMAGE_TYPE_FIRE), oPC);
    AlcAddSkill(oPC, 1, FALSE);
    AlcMsg(oPC, "Kociołek pęka z hukiem! Gorąca breja chlusta ci w twarz.");
    AlcEndBrew(oPC, nTok, "Za dużo żaru. Kociołek eksplodował, a reagenty przepadły w płomieniach.");
}

void AlcFinishBrew(object oPC, int nTok, int nRecipe, int nQuality)
{
    json jRec = AlcGetRecipe(nRecipe);
    if(nRecipe == 0 || JsonGetType(jRec) != JSON_TYPE_OBJECT || nQuality < ALC_MIN_QUALITY)
    {
        AlcAddSkill(oPC, 1, FALSE);
        AlcMsg(oPC, "Z kociołka wylewa się śmierdząca, szara breja. Składniki przepadły.");
        AlcEndBrew(oPC, nTok, "Wywar zwarzył się w bezkształtną maź. Nic z tego nie będzie.");
        return;
    }

    string sName = JsonGetString(JsonObjectGet(jRec, "name"));
    string sTier = AlcQualityName(nQuality);
    object oVial = CreateItemOnObject(ALC_VIAL_RESREF, oPC, 1, ALC_POT_TAG_PREFIX + IntToString(nRecipe));
    if(GetIsObjectValid(oVial))
    {
        SetName(oVial, sName + " [" + sTier + "]");
        SetDescription(oVial, JsonGetString(JsonObjectGet(jRec, "lore")));
        SetLocalInt(oVial, ALC_LVAR_POT_RECIPE, nRecipe);
        SetLocalInt(oVial, ALC_LVAR_POT_POTENCY, AlcQualityPotency(nQuality));
    }

    int nXp = nQuality >= 85 ? 4 : (nQuality >= 60 ? 3 : 2);
    AlcAddSkill(oPC, nXp, TRUE);
    if(AlcLearnRecipe(oPC, nRecipe))
        AlcMsg(oPC, "Księga Receptur: dopisujesz nową recepturę — " + sName + ".");
    AlcMsg(oPC, "Uwarzono: " + sName + " (" + sTier + ", " + IntToString(nQuality) + "%).");
    AlcEndBrew(oPC, nTok, "Fiolka stygnie w dłoni. " + sName + " — jakość: " + sTier + ".");
}

string AlcBrewFeedback(int nTemp, int nIdeal, int nTol)
{
    int nDist = AlcAbs(nTemp - nIdeal);
    if(nDist <= nTol) return "Wywar bulgocze równo, a opar pachnie dokładnie tak, jak trzeba.";
    if(nDist <= nTol + 15)
        return nTemp > nIdeal ? "Płyn syczy niespokojnie, brzegi kociołka zaczynają dymić."
                              : "Płyn leniwie się marszczy, jakby czegoś mu brakowało.";
    return nTemp > nIdeal ? "Kociołek czernieje i trzeszczy — to wszystko się spali!"
                          : "Zimna breja osiada na dnie, zbijając się w szare grudy.";
}

void AlcBrewTick(object oPC, int nTok, int nSession, int nTick)
{
    if(!GetIsObjectValid(oPC)) return;
    if(GetLocalInt(oPC, ALC_LVAR_SESSION) != nSession) return;
    if(NuiFindWindow(oPC, ALC_WINDOW) != nTok || nTok == 0)
    {
        AlcEndBrew(oPC, nTok, "");
        AlcMsg(oPC, "Porzuciłeś kociołek. Wywar wykipiał na palenisko.");
        return;
    }

    int nFuel = JsonGetInt(NuiGetBind(oPC, nTok, ALC_BIND_HEAT));
    int nTemp = GetLocalInt(oPC, ALC_LVAR_TEMP);
    nTemp = AlcClamp(nTemp + (nFuel - nTemp) / 3 + Random(7) - 3, 0, 100);
    SetLocalInt(oPC, ALC_LVAR_TEMP, nTemp);

    int nIdeal = GetLocalInt(oPC, ALC_LVAR_IDEAL);
    int nTol = GetLocalInt(oPC, ALC_LVAR_TOL);
    int nOver = AlcAbs(nTemp - nIdeal) - nTol;
    int nScore = nOver <= 0 ? 100 : AlcClamp(100 - nOver * 5, 0, 100);
    SetLocalInt(oPC, ALC_LVAR_SCORE, GetLocalInt(oPC, ALC_LVAR_SCORE) + nScore);

    NuiSetBind(oPC, nTok, ALC_BIND_TEMP, JsonFloat(IntToFloat(nTemp) / 100.0));

    int nHot = nTemp >= ALC_OVERHEAT_TEMP ? GetLocalInt(oPC, ALC_LVAR_HOT) + 1 : 0;
    SetLocalInt(oPC, ALC_LVAR_HOT, nHot);
    if(nHot >= ALC_OVERHEAT_TICKS)
    {
        AlcExplode(oPC, nTok);
        return;
    }

    string sHint = "";
    if(GetLocalInt(oPC, ALC_LVAR_KNOWN))
        sHint = "Znana receptura — pożądany żar: " + IntToString(nIdeal) + ".\n";
    AlcSetStatus(oPC, nTok, sHint + AlcBrewFeedback(nTemp, nIdeal, nTol));

    if(nTick + 1 >= ALC_BREW_TICKS)
    {
        int nQuality = GetLocalInt(oPC, ALC_LVAR_SCORE) / ALC_BREW_TICKS;
        nQuality = AlcClamp(nQuality + AlcGetSkillLevel(oPC), 0, 100);
        AlcFinishBrew(oPC, nTok, GetLocalInt(oPC, ALC_LVAR_RECIPE), nQuality);
        return;
    }
    DelayCommand(ALC_TICK_SECONDS, AlcBrewTick(oPC, nTok, nSession, nTick + 1));
}

void AlcStartBrew(object oPC, int nTok)
{
    if(GetLocalInt(oPC, ALC_LVAR_BREWING)) return;

    int nA = JsonGetInt(NuiGetBind(oPC, nTok, ALC_BIND_SLOT1));
    int nB = JsonGetInt(NuiGetBind(oPC, nTok, ALC_BIND_SLOT2));
    int nC = JsonGetInt(NuiGetBind(oPC, nTok, ALC_BIND_SLOT3));

    int nPicked = (nA > 0 ? 1 : 0) + (nB > 0 ? 1 : 0) + (nC > 0 ? 1 : 0);
    if(nPicked < 2)
    {
        AlcSetStatus(oPC, nTok, "Jeden składnik to za mało na wywar. Dodaj kolejny.");
        return;
    }
    if((nA > 0 && (nA == nB || nA == nC)) || (nB > 0 && nB == nC))
    {
        AlcSetStatus(oPC, nTok, "Ten sam składnik dwa razy? Kociołek nie jest tak głodny.");
        return;
    }

    string sKey = "";
    json jUsed = JsonArray();
    int nIng;
    for(nIng = 0; nIng < ALC_ING_COUNT; nIng++)
    {
        if(nIng != nA - 1 && nIng != nB - 1 && nIng != nC - 1) continue;
        if(AlcCountIngredient(oPC, nIng) < 1)
        {
            AlcSetStatus(oPC, nTok, "Brakuje ci składnika: " + AlcIngName(nIng) + ".");
            return;
        }
        sKey += (sKey != "" ? "," : "") + IntToString(nIng);
        jUsed = JsonArrayInsert(jUsed, JsonInt(nIng));
    }

    int i;
    for(i = 0; i < nPicked; i++)
        AlcConsumeIngredient(oPC, JsonGetInt(JsonArrayGet(jUsed, i)));

    int nRecipe = AlcFindRecipeId(sKey);
    json jRec = AlcGetRecipe(nRecipe);
    int nIdeal = 35 + (nA * 13 + nB * 7 + nC * 5) % 45;
    int nTol = 10;
    if(nRecipe > 0 && JsonGetType(jRec) == JSON_TYPE_OBJECT)
    {
        nIdeal = JsonGetInt(JsonObjectGet(jRec, "heat"));
        nTol = JsonGetInt(JsonObjectGet(jRec, "tolerance"));
    }
    nTol += AlcGetSkillLevel(oPC) / 2;

    int nSession = GetLocalInt(oPC, ALC_LVAR_SESSION) + 1;
    SetLocalInt(oPC, ALC_LVAR_SESSION, nSession);
    SetLocalInt(oPC, ALC_LVAR_BREWING, TRUE);
    SetLocalInt(oPC, ALC_LVAR_RECIPE, nRecipe);
    SetLocalInt(oPC, ALC_LVAR_IDEAL, nIdeal);
    SetLocalInt(oPC, ALC_LVAR_TOL, nTol);
    SetLocalInt(oPC, ALC_LVAR_TEMP, ALC_START_TEMP);
    SetLocalInt(oPC, ALC_LVAR_SCORE, 0);
    SetLocalInt(oPC, ALC_LVAR_HOT, 0);
    SetLocalInt(oPC, ALC_LVAR_KNOWN, nRecipe > 0 && AlcIsKnown(oPC, nRecipe));

    NuiSetBind(oPC, nTok, ALC_BIND_ENABLED, JsonBool(FALSE));
    NuiSetBind(oPC, nTok, ALC_BIND_TEMP, JsonFloat(IntToFloat(ALC_START_TEMP) / 100.0));
    AlcSetStatus(oPC, nTok, "Składniki toną w kociołku. Pilnuj ognia — wywar nie wybacza pośpiechu.");
    DelayCommand(ALC_TICK_SECONDS, AlcBrewTick(oPC, nTok, nSession, 0));
}

void AlcAbortOnClose(object oPC)
{
    if(!GetLocalInt(oPC, ALC_LVAR_BREWING)) return;
    AlcEndBrew(oPC, 0, "");
    AlcMsg(oPC, "Porzuciłeś kociołek. Wywar wykipiał na palenisko.");
}

// ----------------------------------------------------------------
// Potion use
// ----------------------------------------------------------------

void AlcDecayToxicity(object oPC)
{
    if(!GetIsObjectValid(oPC)) return;
    int nTox = GetLocalInt(oPC, ALC_LVAR_TOXICITY);
    if(nTox > 0) SetLocalInt(oPC, ALC_LVAR_TOXICITY, nTox - 1);
}

void AlcApplyToxicity(object oPC)
{
    int nTox = GetLocalInt(oPC, ALC_LVAR_TOXICITY) + 1;
    SetLocalInt(oPC, ALC_LVAR_TOXICITY, nTox);
    DelayCommand(ALC_TOX_DECAY_S, AlcDecayToxicity(oPC));
    if(nTox < ALC_TOX_LIMIT) return;

    SetLocalInt(oPC, ALC_LVAR_TOXICITY, 1);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectAbilityDecrease(ABILITY_CONSTITUTION, 2), oPC, 120.0);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(d6(2), DAMAGE_TYPE_MAGICAL), oPC);
    AlcMsg(oPC, "Żołądek skręca się od nadmiaru trucizn. Świat chwieje się w oczach.");
}

void AlcCureAfflictions(object oPC)
{
    effect eEff = GetFirstEffect(oPC);
    while(GetIsEffectValid(eEff))
    {
        int nType = GetEffectType(eEff);
        if(nType == EFFECT_TYPE_POISON || nType == EFFECT_TYPE_DISEASE)
            RemoveEffect(oPC, eEff);
        eEff = GetNextEffect(oPC);
    }
}

void AlcThrowFire(object oPC, int nDice, int nPotency)
{
    location lLoc = GetLocation(oPC);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_FIREBALL), lLoc);
    object oTarget = GetFirstObjectInShape(SHAPE_SPHERE, RADIUS_SIZE_LARGE, lLoc, TRUE, OBJECT_TYPE_CREATURE);
    while(GetIsObjectValid(oTarget))
    {
        if(GetIsEnemy(oTarget, oPC))
        {
            int nDmg = (d6(nDice) * nPotency) / 100;
            nDmg = GetReflexAdjustedDamage(nDmg, oTarget, 14, SAVING_THROW_TYPE_FIRE);
            if(nDmg > 0)
                ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(nDmg, DAMAGE_TYPE_FIRE), oTarget);
        }
        oTarget = GetNextObjectInShape(SHAPE_SPHERE, RADIUS_SIZE_LARGE, lLoc, TRUE, OBJECT_TYPE_CREATURE);
    }
}

void AlcOnPotionActivated(object oPC, object oItem)
{
    if(GetStringLeft(GetTag(oItem), GetStringLength(ALC_POT_TAG_PREFIX)) != ALC_POT_TAG_PREFIX) return;

    json jRec = AlcGetRecipe(GetLocalInt(oItem, ALC_LVAR_POT_RECIPE));
    if(JsonGetType(jRec) != JSON_TYPE_OBJECT) return;

    int nPotency = GetLocalInt(oItem, ALC_LVAR_POT_POTENCY);
    if(nPotency <= 0) nPotency = 100;
    int nBase = JsonGetInt(JsonObjectGet(jRec, "potency"));
    float fDur = IntToFloat(JsonGetInt(JsonObjectGet(jRec, "duration")) * nPotency) / 100.0;
    int nAc;

    switch(JsonGetInt(JsonObjectGet(jRec, "effect")))
    {
        case ALC_EFFECT_IRON_SKIN:
            nAc = nBase * nPotency / 100;
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectACIncrease(nAc > 0 ? nAc : 1), oPC, fDur);
            AlcMsg(oPC, "Skóra twardnieje, a ból cichnie w kamiennym odrętwieniu.");
            break;
        case ALC_EFFECT_NIGHT_EYE:
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectUltravision(), oPC, fDur);
            AlcMsg(oPC, "Mrok rozstępuje się przed twoim wzrokiem.");
            break;
        case ALC_EFFECT_BLOOD:
            ApplyEffectToObject(DURATION_TYPE_INSTANT,
                EffectHeal(GetMaxHitPoints(oPC) * nBase * nPotency / 10000), oPC);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_HEALING_M), oPC);
            AlcMsg(oPC, "Gorąca fala zalewa żyły. Rany zasklepiają się z sykiem.");
            break;
        case ALC_EFFECT_ANTIDOTE:
            AlcCureAfflictions(oPC);
            AlcMsg(oPC, "Gorycz wypłukuje jad i zarazę z twojej krwi.");
            break;
        case ALC_EFFECT_FIRE:
            AlcThrowFire(oPC, nBase, nPotency);
            AlcMsg(oPC, "Fiolka pęka u twoich stóp. Płomienie ryczą!");
            break;
        case ALC_EFFECT_GRAVE_FURY:
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                EffectAbilityIncrease(ABILITY_STRENGTH, nBase), oPC, fDur);
            ApplyEffectToObject(DURATION_TYPE_TEMPORARY,
                EffectAbilityDecrease(ABILITY_WISDOM, 2), oPC, fDur);
            AlcMsg(oPC, "Siła umarłych rozpiera mięśnie. Myśli stają się lepkie i ciemne.");
            break;
    }

    AlcApplyToxicity(oPC);
    DestroyObject(oItem);
}

// lib_track_ui.nss - the window of Track Creature: every creature of the area, the nearest first; pick one and confirm.
// The picture under the window (trk_window.png: frame, banner, panel lines) comes from tools/window.py; the sizes here and there are the same.

#include "lib_track"
#include "nw_inc_nui"

float TrackGui(object oPC) { return IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_SCALE)) / 100.0; }
json TrackSize(json j, float w, float h) { return NuiMargin(NuiHeight(NuiWidth(j, w), h), 0.0); }
json TrackFont(json j, float k, int n)   // n = pixels on the screen; nui_skin.tml has read_10, read_11 ... read_30
{
    n = FloatToInt(IntToFloat(n) * k + 0.5);
    return NuiStyleFont(j, JsonString("read_" + IntToString(n < 10 ? 10 : (n > 30 ? 30 : n))));
}
json TrackCream() { return NuiColor(236, 214, 160); }
json TrackAmber() { return NuiColor(214, 172, 88); }
json TrackDim() { return NuiColor(178, 164, 134); }
json TrackAdd(json jList, json j) { return JsonArrayInsert(jList, j); }
json TrackGap(json jList, float w, float h) { return JsonArrayInsert(jList, TrackSize(NuiSpacer(), w, h)); }
json TrackCol(json jList) { return NuiPadding(NuiMargin(NuiCol(jList), 0.0), 0.0); }
json TrackRow(json jList, float h) { return NuiPadding(NuiMargin(NuiHeight(NuiRow(jList), h), 0.0), 0.0); }
json TrackLabel(json jText, float k, int nFont, json jColor, int nAlign, float w, float h)
{
    return TrackSize(NuiStyleForegroundColor(TrackFont(NuiLabel(jText, JsonInt(nAlign), JsonInt(NUI_VALIGN_MIDDLE)), k, nFont), jColor), w * k, h * k);
}
json TrackIcon(string sImage, string sId, int nTip, float f)
{
    return TrackSize(NuiTooltip(NuiId(NuiImage(JsonString(sImage), JsonInt(NUI_ASPECT_FIT), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE)), sId), NuiStrRef(nTip)), f, f);
}
json TrackImage(json jShow, json jImage, float k, float x, float y, float w, float h, int nOrder = NUI_DRAW_LIST_ITEM_ORDER_AFTER)
{
    return NuiDrawListImage(jShow, jImage, NuiRect(x * k, y * k, w * k, h * k), JsonInt(NUI_ASPECT_STRETCH), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_TOP), nOrder);
}

// A window of w x h pixels at any UI scale on its picture, with the title, "?" (only the list has it) and X at x, y; jBody goes under them at x = fBody.
int TrackWindow(object oPC, string sWindow, string sImage, float w, float h, float x, float y, int nTitle, float fBody, json jBody, json jDraw, int bHelp)
{
    float k = 1.0 / TrackGui(oPC), f = 32.0;
    jDraw = JsonArrayInsert(jDraw, TrackImage(JsonBool(TRUE), JsonString(sImage), k, 0.0, 0.0, w, h, NUI_DRAW_LIST_ITEM_ORDER_BEFORE), 0);
    json jHead = TrackGap(JsonArray(), x * k, f * k);
    jHead = TrackAdd(jHead, TrackLabel(NuiStrRef(nTitle), k, 28, TrackAmber(), NUI_HALIGN_LEFT, w - 2.0 * x + 14.0 - 2.0 * f - 6.0, f));
    jHead = bHelp ? TrackAdd(jHead, TrackIcon("nui_info_disc", "help", TXT_TIP_HELP, f * k)) : TrackGap(jHead, f * k, f * k);
    jHead = TrackGap(jHead, 6.0 * k, f * k);
    jHead = TrackAdd(jHead, TrackIcon("nui_close_disc", "close", TXT_TIP_CLOSE, f * k));
    json jRow = TrackAdd(TrackGap(JsonArray(), fBody * k, 10.0 * k), jBody);
    json jCol = TrackAdd(TrackGap(JsonArray(), 10.0 * k, y * k), TrackRow(jHead, f * k));
    jCol = TrackAdd(jCol, NuiPadding(NuiMargin(NuiRow(jRow), 0.0), 0.0));
    json jWindow = NuiWindow(NuiDrawList(TrackCol(jCol), JsonBool(FALSE), jDraw), JsonBool(FALSE), NuiBind("geometry"),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(FALSE), JsonBool(TRUE), JsonBool(FALSE));   // transparent: else groups paint over the picture
    int nToken = NuiCreate(oPC, jWindow, sWindow, TRACK_EVENTS);
    if(nToken > 0)
        NuiSetBind(oPC, nToken, "geometry", NuiRect((IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH)) - w) / 2.0,   // the place is in pixels, the size in units
            (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - h) / 2.0, w * k + 10.0, h * k + 10.0));
    return nToken;
}

void TrackHelp(object oPC)
{
    int nOld = NuiFindWindow(oPC, TRACK_HELP);
    if(nOld) { NuiDestroy(oPC, nOld); return; }
    float k = 1.0 / TrackGui(oPC);
    json jText = TrackSize(NuiStyleForegroundColor(TrackFont(NuiText(NuiStrRef(TXT_HELP_TEXT), FALSE, NUI_SCROLLBARS_NONE), k, 20), TrackCream()), 372.0 * k, 480.0 * k);
    TrackWindow(oPC, TRACK_HELP, "trk_frame", 460.0, 620.0, 48.0, 42.0, TXT_HELP_TITLE, 44.0, TrackCol(TrackAdd(TrackGap(JsonArray(), 10.0, 12.0 * k), jText)), JsonArray(), FALSE);
}

// 1 animals, 2 people, 3 monsters: the buttons over the list (0 = all).
int TrackKind(object oTarget)
{
    int n = GetRacialType(oTarget);
    return n <= RACIAL_TYPE_HUMAN ? 2 : (n == RACIAL_TYPE_ANIMAL || n == RACIAL_TYPE_BEAST || n == RACIAL_TYPE_VERMIN ? 1 : 3);
}

// 0 east, 1 north-east ... 7 south-east: the texts TXT_EAST + n and the pictures trk_dir0 ... trk_dir7.
int TrackSide(object oPC, object oTarget)
{
    vector a = GetPosition(oPC), b = GetPosition(oTarget);
    return FloatToInt(VectorToAngle(Vector(b.x - a.x, b.y - a.y)) / 45.0 + 0.5) % 8;
}
string TrackFar(object oPC, object oTarget) { return IntToString(FloatToInt(GetDistanceBetween(oPC, oTarget))) + " m"; }

// The living creatures of the area without players and their companions, the nearest first: strings of 6 digits (distance in cm) + object id.
json TrackRead(object oPC, int nKind)
{
    json j = JsonArray();
    object oArea = GetArea(oPC), o = GetFirstObjectInArea(oArea, OBJECT_TYPE_CREATURE);
    while(GetIsObjectValid(o))
    {
        if(!GetIsPC(o) && !GetIsDead(o) && !GetIsPC(GetMaster(o)) && (!nKind || TrackKind(o) == nKind))
            JsonArrayInsertInplace(j, JsonString(GetStringRight("00000" + IntToString(FloatToInt(GetDistanceBetween(oPC, o) * 100.0)), 6) + ObjectToString(o)));
        o = GetNextObjectInArea(oArea, OBJECT_TYPE_CREATURE);
    }
    return JsonArrayTransform(j, JSON_ARRAY_SORT_ASCENDING);
}
int TrackHere(object oPC, object o) { return GetIsObjectValid(o) && !GetIsDead(o) && GetArea(o) == GetArea(oPC); }

// What the window lists: "groups" = arrays of creatures (object ids) with the same name, the nearest first; "rows" = what each row shows:
// 10000 * group + 0 for the group itself, + 1, 2 ... for one creature of an opened group.
json TrackGroups(json jSorted)
{
    json jGroups = JsonArray(), jRows = JsonArray(), jSeen = JsonObject();
    int i, n = JsonGetLength(jSorted);
    for(i = 0; i < n; i++)
    {
        json jId = JsonString(GetSubString(JsonGetString(JsonArrayGet(jSorted, i)), 6, 20));
        string sKey = "n" + GetName(StringToObject(JsonGetString(jId)));
        json jOld = JsonObjectGet(jSeen, sKey);
        if(JsonGetType(jOld) == JSON_TYPE_INTEGER) { JsonArraySetInplace(jGroups, JsonGetInt(jOld), JsonArrayInsert(JsonArrayGet(jGroups, JsonGetInt(jOld)), jId)); continue; }
        int nGroup = JsonGetLength(jGroups);
        JsonObjectSetInplace(jSeen, sKey, JsonInt(nGroup));
        JsonArrayInsertInplace(jGroups, JsonArrayInsert(JsonArray(), jId));
        JsonArrayInsertInplace(jRows, JsonInt(nGroup * 10000));
    }
    return JsonObjectSet(JsonObjectSet(JsonObject(), "groups", jGroups), "rows", jRows);
}

// The creature of a row; for a group the one that is the nearest now.
object TrackOf(object oPC, json jRows, json jGroups, int nRow)   // the two lists come ready: taking them out of the window's data copies them
{
    json jRow = JsonArrayGet(jRows, nRow);
    if(JsonGetType(jRow) != JSON_TYPE_INTEGER) return OBJECT_INVALID;
    int nRef = JsonGetInt(jRow), i;
    json jGroup = JsonArrayGet(jGroups, nRef / 10000);
    if(nRef % 10000) return StringToObject(JsonGetString(JsonArrayGet(jGroup, nRef % 10000 - 1)));
    object oBest;
    float fBest = 9999.0;
    for(i = 0; i < JsonGetLength(jGroup); i++)
    {
        object o = StringToObject(JsonGetString(JsonArrayGet(jGroup, i)));
        if(TrackHere(oPC, o) && GetDistanceBetween(oPC, o) < fBest) { oBest = o; fBest = GetDistanceBetween(oPC, o); }
    }
    return oBest;
}
object TrackAt(object oPC, int nToken, int nRow) 
{
    json jData = NuiGetUserData(oPC, nToken);
    return TrackOf(oPC, JsonObjectGet(jData, "rows"), JsonObjectGet(jData, "groups"), nRow);
}

// Names, portraits and arrows of the rows. One creature of an opened group: a number and a smaller portrait, moved to the right.
void TrackRows(object oPC, int nToken)
{
    json jData = NuiGetUserData(oPC, nToken), jRows = JsonObjectGet(jData, "rows"), jGroups = JsonObjectGet(jData, "groups");
    json jNames = JsonArray(), jFaces = JsonArray(), jSmall = JsonArray(), jArrows = JsonArray(), jNone = JsonString("trk_none");
    int i, n = JsonGetLength(jRows);
    for(i = 0; i < n; i++)
    {
        int nRef = JsonGetInt(JsonArrayGet(jRows, i)), nOne = nRef % 10000;
        json jGroup = JsonArrayGet(jGroups, nRef / 10000);
        int nSize = JsonGetLength(jGroup);
        object o = StringToObject(JsonGetString(JsonArrayGet(jGroup, nOne ? nOne - 1 : 0)));
        json jFace = JsonString(GetPortraitResRef(o) + "m");
        JsonArrayInsertInplace(jNames, JsonString(GetName(o) + (nOne ? " " + IntToString(nOne) : nSize > 1 ? " (" + IntToString(nSize) + ")" : "")));
        JsonArrayInsertInplace(jFaces, nOne ? jNone : jFace);
        JsonArrayInsertInplace(jSmall, nOne ? jFace : jNone);
        JsonArrayInsertInplace(jArrows, nOne || nSize < 2 ? jNone : JsonString(JsonGetInt(JsonArrayGet(jRows, i + 1)) == nRef + 1 ? "trk_open" : "trk_shut"));
    }
    NuiSetBind(oPC, nToken, "names", jNames);
    NuiSetBind(oPC, nToken, "faces", jFaces);
    NuiSetBind(oPC, nToken, "small", jSmall);
    NuiSetBind(oPC, nToken, "arrows", jArrows);
    NuiSetBind(oPC, nToken, "rows", JsonInt(n));
}

// Opens or closes a group of two or more under its row; other rows do nothing.
void TrackFold(object oPC, int nToken, int nRow)
{
    json jData = NuiGetUserData(oPC, nToken), jRows = JsonObjectGet(jData, "rows");
    int nRef = JsonGetInt(JsonArrayGet(jRows, nRow)), n = JsonGetLength(JsonArrayGet(JsonObjectGet(jData, "groups"), nRef / 10000)), i;
    if(nRef % 10000 || n < 2) return;
    int bOpen = JsonGetInt(JsonArrayGet(jRows, nRow + 1)) == nRef + 1;
    for(i = 1; i <= n; i++)
    {
        if(bOpen) JsonArrayDelInplace(jRows, nRow + 1);
        else JsonArrayInsertInplace(jRows, JsonInt(nRef + i), nRow + i);
    }
    NuiSetUserData(oPC, nToken, JsonObjectSet(jData, "rows", jRows));
    TrackRows(oPC, nToken);
}

// Marks a row and shows its creature on the right. The way to every creature is measured again: they walk about.
void TrackPick(object oPC, int nToken, int nRow)
{
    json jData = NuiGetUserData(oPC, nToken), jRows = JsonObjectGet(jData, "rows"), jGroups = JsonObjectGet(jData, "groups");
    int i, n = JsonGetLength(jRows);
    object o = TrackOf(oPC, jRows, jGroups, nRow);
    int bOk = TrackHere(oPC, o);
    json jFill = JsonArray(), jFars = JsonArray(), jSides = JsonArray();
    for(i = 0; i < n; i++)
    {
        object oRow = TrackOf(oPC, jRows, jGroups, i);
        int bHere = TrackHere(oPC, oRow);
        JsonArrayInsertInplace(jFill, i == nRow ? NuiColor(160, 118, 48, 80) : NuiColor(0, 0, 0, 0));
        JsonArrayInsertInplace(jFars, JsonString(bHere ? TrackFar(oPC, oRow) : ""));
        JsonArrayInsertInplace(jSides, NuiStrRef(bHere ? TXT_EAST + TrackSide(oPC, oRow) : TXT_LOST));
    }
    NuiSetBind(oPC, nToken, "fars", jFars);
    NuiSetBind(oPC, nToken, "sides", jSides);
    NuiSetBind(oPC, nToken, "fill", jFill);
    NuiSetBind(oPC, nToken, "ready", JsonBool(bOk));
    NuiSetBind(oPC, nToken, "name", bOk ? JsonString(GetName(o)) : NuiStrRef(n ? TXT_LOST : TXT_NO_KIND));
    NuiSetBind(oPC, nToken, "face", JsonString(GetPortraitResRef(o) + "h"));
    NuiSetBind(oPC, nToken, "side", JsonString("trk_dir" + IntToString(TrackSide(oPC, o))));
    NuiSetBind(oPC, nToken, "far", JsonString(bOk ? TrackFar(oPC, o) : ""));
    NuiSetBind(oPC, nToken, "where", bOk ? NuiStrRef(TXT_EAST + TrackSide(oPC, o)) : JsonString(""));
    NuiSetBind(oPC, nToken, "print", bOk ? NuiStrRef(TrackAnimal(o) ? TXT_PAWS : TXT_BOOTS) : JsonString(""));
    SetLocalInt(oPC, "TRK_ROW", nRow);
}

// Keeps the dial and the distances right while the window is open. A list built again has its own nGen, so only one of these runs.
void TrackLive(object oPC, int nToken, int nGen)
{
    if(!GetIsObjectValid(oPC) || GetLocalInt(oPC, "TRK_LIVE") != nGen || NuiFindWindow(oPC, TRACK_WINDOW) != nToken) return;
    TrackPick(oPC, nToken, GetLocalInt(oPC, "TRK_ROW"));
    DelayCommand(TRACK_TICK, TrackLive(oPC, nToken, nGen));
}

// Opens the list or builds it again for another kind; without a kind it closes an open one.
void TrackList(object oPC, int nKind = -1)
{
    int nOld = NuiFindWindow(oPC, TRACK_WINDOW), i;
    if(nOld && nKind < 0) { NuiDestroy(oPC, nOld); return; }
    if(nKind < 0) nKind = 0;
    json jIds = TrackRead(oPC, nKind);
    int n = JsonGetLength(jIds);
    if(!n && !nKind) { TrackSay(oPC, TXT_NO_CREATURE); return; }
    json jData = TrackGroups(jIds);
    int nGroups = JsonGetLength(JsonObjectGet(jData, "rows")), nMost = nGroups == n ? n : nGroups + n;   // the scrollbar is fixed when the window is built, so for all groups open

    float k = 1.0 / TrackGui(oPC);
    json jYes = JsonBool(TRUE), jShow = NuiBind("ready");
    // left: the kinds and the list
    json jTabs = JsonArray();
    for(i = 0; i < 4; i++)
    {   // the chosen one has a golden ground (the skin's own colour for a pressed button is blue)
        json jTab = NuiId(NuiStyleForegroundColor(TrackFont(NuiButton(NuiStrRef(TXT_KIND_ALL + i)), k, 18), TrackCream()), "kind" + IntToString(i));
        jTab = NuiDrawList(jTab, JsonBool(FALSE), JsonArrayInsert(JsonArray(), NuiDrawListRect(JsonBool(i == nKind), NuiColor(190, 140, 56, 110), jYes, JsonFloat(0.0),
            NuiRect(3.0 * k, 3.0 * k, 91.0 * k, 27.0 * k), NUI_DRAW_LIST_ITEM_ORDER_AFTER)));
        jTabs = TrackGap(TrackAdd(jTabs, TrackSize(jTab, 97.0 * k, 33.0 * k)), 4.0 * k, 33.0 * k);
    }
    json jTwo = TrackAdd(JsonArray(), TrackLabel(NuiBind("names"), k, 20, TrackCream(), NUI_HALIGN_LEFT, 230.0, 26.0));
    jTwo = TrackAdd(jTwo, TrackLabel(NuiBind("sides"), k, 16, TrackDim(), NUI_HALIGN_LEFT, 230.0, 22.0));
    json jCell = TrackAdd(TrackGap(JsonArray(), 50.0 * k, 48.0 * k), TrackCol(jTwo));
    jCell = TrackAdd(jCell, TrackLabel(NuiBind("fars"), k, 20, TrackAmber(), NUI_HALIGN_RIGHT, 58.0, 48.0));
    json jMark = JsonArrayInsert(JsonArray(), NuiDrawListRect(jYes, NuiBind("fill"), jYes, JsonFloat(0.0), NuiRect(0.0, 0.0, 376.0 * k, 57.0 * k), NUI_DRAW_LIST_ITEM_ORDER_AFTER));
    jMark = JsonArrayInsert(jMark, NuiDrawListImageRegion(TrackImage(jYes, NuiBind("faces"), k, 4.0, 2.0, 34.0, 53.0), NuiRect(0.0, 0.0, 64.0, 100.0)));
    jMark = JsonArrayInsert(jMark, NuiDrawListImageRegion(TrackImage(jYes, NuiBind("small"), k, 16.0, 9.0, 25.0, 39.0), NuiRect(0.0, 0.0, 64.0, 100.0)));
    jMark = JsonArrayInsert(jMark, TrackImage(jYes, NuiBind("arrows"), k, 342.0, 21.0, 15.0, 15.0));
    json jGroup = NuiDrawList(NuiId(NuiMargin(NuiGroup(TrackRow(jCell, 50.0 * k), FALSE, NUI_SCROLLBARS_NONE), 0.0), "pick"), JsonBool(FALSE), jMark);
    json jList = TrackSize(NuiList(JsonArrayInsert(JsonArray(), NuiListTemplateCell(jGroup, 0.0, TRUE)), NuiBind("rows"), 57.0 * k, FALSE, nMost > 6 ? NUI_SCROLLBARS_Y : NUI_SCROLLBARS_NONE), 396.0 * k, 368.0 * k);
    json jLeft = TrackAdd(TrackGap(TrackAdd(JsonArray(), TrackRow(jTabs, 33.0 * k)), 10.0, 9.0 * k), jList);
    // right: the picked creature
    json jFacts = TrackAdd(JsonArray(), TrackLabel(NuiBind("far"), k, 28, TrackAmber(), NUI_HALIGN_CENTER, 140.0, 32.0));
    jFacts = TrackAdd(jFacts, TrackLabel(NuiBind("where"), k, 18, TrackCream(), NUI_HALIGN_CENTER, 140.0, 26.0));
    jFacts = TrackAdd(jFacts, TrackLabel(NuiBind("print"), k, 18, TrackDim(), NUI_HALIGN_CENTER, 140.0, 26.0));
    json jRight = TrackGap(JsonArray(), 10.0, 160.0 * k);
    jRight = TrackAdd(jRight, TrackRow(TrackAdd(TrackGap(JsonArray(), 168.0 * k, 84.0 * k), TrackCol(jFacts)), 84.0 * k));
    jRight = TrackGap(jRight, 10.0, 24.0 * k);
    jRight = TrackAdd(jRight, TrackSize(NuiStyleForegroundColor(TrackFont(NuiText(NuiBind("name"), FALSE, NUI_SCROLLBARS_NONE), k, 24), TrackAmber()), 304.0 * k, 58.0 * k));
    jRight = TrackGap(jRight, 10.0, 32.0 * k);
    jRight = TrackAdd(jRight, TrackSize(NuiEnabled(NuiId(NuiStyleForegroundColor(TrackFont(NuiButton(NuiStrRef(TXT_GO)), k, 22), TrackCream()), "go"), jShow), 300.0 * k, 44.0 * k));

    json jBody = TrackAdd(TrackGap(TrackAdd(JsonArray(), TrackCol(jLeft)), 24.0 * k, 10.0), TrackCol(jRight));
    jBody = TrackAdd(TrackGap(JsonArray(), 10.0, 160.0 * k), TrackRow(jBody, 412.0 * k));
    json jDraw = JsonArrayInsert(JsonArray(), NuiDrawListImageRegion(TrackImage(jShow, NuiBind("face"), k, 486.0, 252.0, 160.0, 250.0), NuiRect(0.0, 0.0, 256.0, 400.0)));
    jDraw = JsonArrayInsert(jDraw, TrackImage(jShow, NuiBind("side"), k, 660.0, 256.0, 130.0, 130.0));
    int nToken = TrackWindow(oPC, TRACK_WINDOW, "trk_window", 860.0, 700.0, 92.0, 46.0, TXT_LIST_TITLE, 62.0, TrackCol(jBody), jDraw, TRUE);
    if(nToken <= 0) return;
    NuiSetUserData(oPC, nToken, jData);
    TrackRows(oPC, nToken);
    TrackPick(oPC, nToken, 0);
    int nGen = GetLocalInt(oPC, "TRK_LIVE") + 1;
    SetLocalInt(oPC, "TRK_LIVE", nGen);
    DelayCommand(TRACK_TICK, TrackLive(oPC, nToken, nGen));
}

// Window events. Images and groups with an id send "mousedown", buttons "click".
void TrackEvent(object oPC, int nToken, string sEvent, string sId, int nRow)
{
    if(sEvent == "mousedown" && sId == "help") TrackHelp(oPC);
    else if(sEvent == "mousedown" && sId == "close")
    {
        int nHelp = NuiFindWindow(oPC, TRACK_HELP);
        if(nHelp) NuiDestroy(oPC, nHelp);
        if(nToken != nHelp) NuiDestroy(oPC, nToken);
    }
    else if(sEvent == "mousedown" && sId == "pick") { TrackFold(oPC, nToken, nRow); TrackPick(oPC, nToken, nRow); }
    else if(sEvent == "click" && GetStringLeft(sId, 4) == "kind") TrackList(oPC, StringToInt(GetSubString(sId, 4, 1)));
    else if(sEvent == "click" && sId == "go")
    {
        object oTarget = TrackAt(oPC, nToken, GetLocalInt(oPC, "TRK_ROW"));
        int nHelp = NuiFindWindow(oPC, TRACK_HELP);
        if(nHelp) NuiDestroy(oPC, nHelp);
        NuiDestroy(oPC, nToken);
        if(TrackHere(oPC, oTarget)) TrackOn(oPC, TRACK_HUNT, oTarget);
        else TrackSay(oPC, TXT_LOST);
    }
}

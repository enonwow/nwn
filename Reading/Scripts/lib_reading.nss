// lib_reading.nss
// Books that can be read only as well as the character can read (feats Reading I, II, III).
//
// Every text is five rows of reading.tlk, one after another: no feat, Reading I, II, III, runes. The build writes the
// scrambled rows (tools/letters.py), so a script only adds the reading level to the row number and the client shows its own
// language. A book is an item with the local ints READ_TITLE and READ_FIRST (StrRef of the first row of the title and of
// page 1), READ_PAGES (number of pages), READ_LANG (0 or missing = common, 1 = dwarven) and the item property "Unique Power, Self Only".
// lib_read_learn.nss: feats, languages, learning. lib_read_anim.nss: writing and turning. cfg_reading.nss: every setting.

#include "lib_read_learn"
#include "lib_read_anim"

// ===== Window =====
json ReadingSize(json j, float w, float h) { return NuiHeight(NuiWidth(j, w), h); }
json ReadingInk(json j, int nFont, json jColor) { return NuiStyleForegroundColor(NuiStyleFont(j, JsonString("read_" + IntToString(nFont))), jColor); }
json ReadingLabel(json jText, int nFont, json jColor)
{
    return ReadingInk(NuiLabel(jText, JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE)), nFont, jColor);
}
json ReadingIcon(string sImage, string sId, int nTip, float f)
{
    json j = NuiImage(JsonString(sImage), JsonInt(NUI_ASPECT_FIT), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE));
    return ReadingSize(NuiTooltip(NuiId(j, sId), NuiStrRef(nTip)), f, f);
}
json ReadingPicture(json jImage, json jRect, int nOrder = NUI_DRAW_LIST_ITEM_ORDER_BEFORE)
{
    return NuiDrawListImage(JsonBool(TRUE), jImage, jRect, JsonInt(NUI_ASPECT_STRETCH), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE), nOrder);
}

json ReadingCentre(object oPC, float w, float h)
{
    float s = ReadingGui(oPC);
    return NuiRect((IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH)) - w * s) / 2.0,
                   (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) - h * s) / 2.0, w, h);
}

// One page: title (first page only), text, page number with the arrow on the outer side. NUI puts 4 units round an element.
json ReadingPage(json jState, int nPage, int bLeft, float m)
{
    int nLevel = ReadingInt(jState, "level"), nFont = ReadingInt(jState, "font"), nPages = ReadingInt(jState, "pages");
    int bTitle = nPage == 1 && ReadingInt(jState, "title") > 0;
    float w = READ_PAGE_W * m, h = READ_TEXT_H * m;
    json jCol = JsonArray();
    if(bTitle)
    {
        h -= READ_TITLE_H * m;
        jCol = JsonArrayInsert(jCol, ReadingSize(ReadingLabel(NuiStrRef(ReadingInt(jState, "title") + nLevel), nFont + READ_TITLE_ADD, NuiBind("red_l")), w, READ_TITLE_H * m - 4.0));
    }
    json jText = NuiSpacer(), jInk = NuiBind(bLeft ? "ink_l" : "ink_r");   // bound: the text fades while a page turns
    if(nPage <= nPages)
        jText = ReadingInk(NuiText(NuiStrRef(ReadingRow(jState, nPage)), FALSE, NUI_SCROLLBARS_NONE), nFont, jInk);
    jCol = JsonArrayInsert(jCol, ReadingSize(jText, w, h));
    float a = 44.0 * m;
    json jNo = nLevel == READ_RUNES ? NuiStrRef(TXT_RUNE_NO + nPage - 1) : JsonString(IntToString(nPage));
    jNo = nPage <= nPages ? ReadingLabel(jNo, nFont, jInk) : NuiSpacer();
    json jArrow = NuiSpacer();
    if(bLeft && nPage > 1)
        jArrow = NuiVisible(ReadingIcon("read_prev", READ_ID_PREV, TXT_PREV, a), NuiBind("arrows"));
    if(!bLeft && nPage < nPages)
        jArrow = NuiVisible(ReadingIcon("read_next", READ_ID_NEXT, TXT_NEXT, a), NuiBind("arrows"));
    json jFoot = JsonArray();
    jFoot = JsonArrayInsert(jFoot, ReadingSize(bLeft ? jArrow : NuiSpacer(), a, a));
    jFoot = JsonArrayInsert(jFoot, ReadingSize(jNo, w - 2.0 * a - 16.0, a));
    jFoot = JsonArrayInsert(jFoot, ReadingSize(bLeft ? NuiSpacer() : jArrow, a, a));
    jCol = JsonArrayInsert(jCol, NuiHeight(NuiRow(jFoot), a + 8.0));
    return NuiWidth(NuiCol(jCol), w + 8.0);
}

json ReadingSpread(json jState, float m)
{
    int nPage = 2 * ReadingInt(jState, "view") + 1;
    json jRow = JsonArray();
    jRow = JsonArrayInsert(jRow, NuiWidth(NuiSpacer(), READ_PAGE_X * m - 12.0));
    jRow = JsonArrayInsert(jRow, ReadingPage(jState, nPage, TRUE, m));
    jRow = JsonArrayInsert(jRow, NuiWidth(NuiSpacer(), (READ_PAGE_X2 - READ_PAGE_X - READ_PAGE_W) * m - 16.0));
    jRow = JsonArrayInsert(jRow, ReadingPage(jState, nPage + 1, FALSE, m));
    jRow = JsonArrayInsert(jRow, NuiSpacer());
    json jCol = JsonArrayInsert(JsonArray(), NuiHeight(NuiSpacer(), READ_PAGE_Y * m - 12.0));
    jCol = JsonArrayInsert(jCol, NuiRow(jRow));
    jCol = JsonArrayInsert(jCol, NuiSpacer());
    return NuiCol(jCol);
}

void ReadingSeen(object oPC, int nToken, int nView)
{
    json jState = NuiGetUserData(oPC, nToken);
    if(NuiFindWindow(oPC, READ_WINDOW) != nToken || ReadingInt(jState, "view") != nView || GetLocalInt(oPC, READ_LVAR_TURN)) return;
    int nOld = GetLocalInt(oPC, READ_LVAR_SEEN), nAll = (1 << ((ReadingInt(jState, "pages") + 1) / 2)) - 1;
    int nNew = nOld | (1 << nView);
    SetLocalInt(oPC, READ_LVAR_SEEN, nNew);
    if(nNew == nAll && nOld != nAll) ReadingFinish(oPC, JsonGetString(JsonObjectGet(jState, "book")));
}

void ReadingLayout(object oPC, int nToken, json jState)
{
    NuiSetGroupLayout(oPC, nToken, READ_ID_BODY, ReadingSpread(jState, JsonGetFloat(JsonObjectGet(jState, "m"))));
}

// nTitle, nFirst: StrRef of the first of the READ_ROWS rows. nLevel -1 = the reader's own level. sBook "" = does not count.
void ReadingOpen(object oPC, int nTitle, int nFirst, int nPages, string sBook, int nLevel = -1)
{
    if(nPages < 1 || nFirst < 1) { SendMessageToPCByStrRef(oPC, TXT_EMPTY); return; }
    int nOld = NuiFindWindow(oPC, READ_WINDOW);
    if(nOld) NuiDestroy(oPC, nOld);
    if(nLevel < 0) nLevel = ReadingLevel(oPC);

    float s = ReadingGui(oPC), f = READ_ICON / s, fTop = f + 12.0;
    float fW = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_WIDTH)) / s - 20.0) / READ_BOOK_W;
    float fH = (IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_HEIGHT)) / s - 20.0 - fTop) / READ_BOOK_H;
    int nFont = FloatToInt(28.0 * (fW < fH ? fW : fH)) / 2 * 2;
    if(nFont < READ_FONT_MIN) nFont = READ_FONT_MIN;
    if(nFont > READ_FONT_MAX) nFont = READ_FONT_MAX;
    float m = IntToFloat(nFont) / 28.0, w = READ_BOOK_W * m, h = READ_BOOK_H * m;

    json jState = JsonObject();
    jState = JsonObjectSet(jState, "title", JsonInt(nTitle));
    jState = JsonObjectSet(jState, "first", JsonInt(nFirst));
    jState = JsonObjectSet(jState, "pages", JsonInt(nPages));
    jState = JsonObjectSet(jState, "level", JsonInt(nLevel));
    jState = JsonObjectSet(jState, "book", JsonString(sBook));
    jState = JsonObjectSet(jState, "view", JsonInt(0));
    jState = JsonObjectSet(jState, "font", JsonInt(nFont));
    jState = JsonObjectSet(jState, "m", JsonFloat(m));
    float fBook = fTop - READ_BOOK_UP * m;
    jState = JsonObjectSet(jState, "y", JsonFloat(fBook));

    // Behind everything: the frames of the turning leaf (loaded now, hidden under the book), the book, the frame of the moment.
    json jDraw = JsonArray();
    int i;
    json jDot = NuiRect(w / 2.0, fBook + h / 2.0, 1.0, 1.0), jLeaf = NuiRect(0.0, fBook - READ_TURN_UP * m, w, h + READ_TURN_UP * m);
    for(i = 1; i <= READ_TURN_FRAMES; i++)
    {
        jDraw = JsonArrayInsert(jDraw, ReadingPicture(JsonString("read_turn_" + IntToString(i)), jDot));
        if(READ_TEXT_TURN) jDraw = JsonArrayInsert(jDraw, ReadingPicture(JsonString("read_cover_" + IntToString(i)), jDot));
    }
    jDraw = JsonArrayInsert(jDraw, ReadingPicture(JsonString("read_book"), NuiRect(0.0, fBook, w, h)));
    jDraw = JsonArrayInsert(jDraw, ReadingPicture(NuiBind("leaf"), jLeaf));
    jDraw = JsonArrayInsert(jDraw, ReadingPicture(NuiBind("cover"), jLeaf, NUI_DRAW_LIST_ITEM_ORDER_AFTER));   // over the text
    for(i = 0; i < 3; i++)   // blank paper: the rest of the line, the lines below, the other page
    {
        string sId = i == 0 ? "line" : (i == 1 ? "rest" : "page");
        json jPaper = NuiDrawListImage(NuiBind(sId + "_on"), JsonString("read_book"), NuiBind(sId + "_dst"),
            JsonInt(NUI_ASPECT_STRETCH), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE), NUI_DRAW_LIST_ITEM_ORDER_AFTER);
        jDraw = JsonArrayInsert(jDraw, NuiDrawListImageRegion(jPaper, NuiBind(sId + "_src")));
    }

    json jTop = JsonArray();   // "?" and X in the top right corner
    jTop = JsonArrayInsert(jTop, NuiWidth(NuiLabel(JsonString(""), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_TOP)), w - READ_BOOK_SIDE * m - 2.0 * f - 16.0));
    jTop = JsonArrayInsert(jTop, ReadingIcon("nui_info_disc", READ_ID_HELP, TXT_HELP, f));
    jTop = JsonArrayInsert(jTop, ReadingIcon("nui_close_disc", READ_ID_CLOSE, TXT_CLOSE, f));
    // The first spread is part of the window: a layout sent on its own got lost when a feat was given at the same moment.
    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiHeight(NuiRow(jTop), fTop - 4.0));
    jCol = JsonArrayInsert(jCol, ReadingSize(NuiId(NuiGroup(ReadingSpread(jState, m), FALSE, NUI_SCROLLBARS_NONE), READ_ID_BODY), w, h));

    json jWindow = NuiWindow(NuiDrawList(NuiCol(jCol), JsonBool(FALSE), jDraw), JsonBool(FALSE), NuiBind("geometry"),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(FALSE), JsonBool(TRUE), JsonBool(FALSE));   // transparent: else groups paint over the picture
    int nToken = NuiCreate(oPC, jWindow, READ_WINDOW, READ_EVENTS);
    if(nToken <= 0) return;
    NuiSetBind(oPC, nToken, "geometry", ReadingCentre(oPC, w + 10.0, fTop + h + 10.0));
    NuiSetUserData(oPC, nToken, jState);
    DeleteLocalInt(oPC, READ_LVAR_TURN);
    DeleteLocalInt(oPC, READ_LVAR_SEEN);
    DeleteLocalInt(oPC, READ_LVAR_WRITTEN);
    ReadingShow(oPC, nToken, jState);
    AssignCommand(oPC, PlaySound("it_paper"));
}

// A book in a language the reader does not know shows runes and teaches nothing.
void ReadingOpenItem(object oPC, object oBook)
{
    int bKnown = ReadingKnows(oPC, GetLocalInt(oBook, "READ_LANG"));
    ReadingOpen(oPC, GetLocalInt(oBook, "READ_TITLE"), GetLocalInt(oBook, "READ_FIRST"), GetLocalInt(oBook, "READ_PAGES"),
        bKnown ? GetTag(oBook) : "", bKnown ? -1 : READ_RUNES);
}

// ===== Help window ("?" opens it, "?" again or its X closes it) =====
void ReadingHelp(object oPC)
{
    int nOld = NuiFindWindow(oPC, READ_HELP);
    if(nOld) { NuiDestroy(oPC, nOld); return; }
    float k = 1.0 / ReadingGui(oPC), w = 620.0 * k, h = 540.0 * k, f = READ_ICON * k, r = 40.0 * k;   // read_help.png, rail 40
    int nFont = FloatToInt(20.0 * k) / 2 * 2;
    if(nFont < READ_FONT_MIN) nFont = READ_FONT_MIN;
    json jCream = NuiColor(236, 214, 160), jDraw = JsonArray();
    jDraw = JsonArrayInsert(jDraw, NuiDrawListImage(JsonBool(TRUE), JsonString("read_help"), NuiRect(0.0, 0.0, w, h),
        JsonInt(NUI_ASPECT_STRETCH), JsonInt(NUI_HALIGN_CENTER), JsonInt(NUI_VALIGN_MIDDLE), NUI_DRAW_LIST_ITEM_ORDER_BEFORE));
    json jHead = JsonArray();
    jHead = JsonArrayInsert(jHead, NuiWidth(NuiSpacer(), r + 4.0 * k));
    jHead = JsonArrayInsert(jHead, ReadingSize(ReadingInk(NuiLabel(NuiStrRef(TXT_HELP_TITLE), JsonInt(NUI_HALIGN_LEFT), JsonInt(NUI_VALIGN_MIDDLE)), nFont + 8, jCream), w - 2.0 * r - f - 28.0 * k, f));
    jHead = JsonArrayInsert(jHead, ReadingIcon("nui_close_disc", READ_ID_CLOSE, TXT_CLOSE, f));
    json jBody = JsonArray();
    jBody = JsonArrayInsert(jBody, NuiWidth(NuiSpacer(), r + 4.0 * k));
    jBody = JsonArrayInsert(jBody, ReadingSize(ReadingInk(NuiText(NuiStrRef(TXT_HELP_TEXT), FALSE, NUI_SCROLLBARS_NONE), nFont, jCream), w - 2.0 * r - 20.0 * k, h - 2.0 * r - f - 32.0));
    json jCol = JsonArray();
    jCol = JsonArrayInsert(jCol, NuiHeight(NuiSpacer(), r - 6.0));
    jCol = JsonArrayInsert(jCol, NuiHeight(NuiRow(jHead), f + 8.0));
    jCol = JsonArrayInsert(jCol, NuiRow(jBody));
    jCol = JsonArrayInsert(jCol, NuiSpacer());
    json jWindow = NuiWindow(NuiDrawList(NuiCol(jCol), JsonBool(FALSE), jDraw), JsonBool(FALSE), NuiBind("geometry"),
        JsonBool(FALSE), JsonBool(FALSE), JsonBool(FALSE), JsonBool(TRUE), JsonBool(FALSE));   // transparent: else groups paint over the picture
    int nToken = NuiCreate(oPC, jWindow, READ_HELP, READ_EVENTS);
    if(nToken > 0) NuiSetBind(oPC, nToken, "geometry", ReadingCentre(oPC, w + 10.0, h + 10.0));
}

// Window events. Images and labels with an id send "mousedown", not "click".
void ReadingEvent(object oPC, int nToken, string sEvent, string sId)
{
    if(sEvent != "mousedown") return;
    int nHelp = NuiFindWindow(oPC, READ_HELP);
    if(sId == READ_ID_CLOSE)
    {
        if(nHelp) NuiDestroy(oPC, nHelp);
        if(nToken != nHelp) NuiDestroy(oPC, nToken);
    }
    else if(sId == READ_ID_HELP) ReadingHelp(oPC);
    else if(sId == READ_ID_BODY) { if(!GetLocalInt(oPC, READ_LVAR_TURN)) ReadingWriteEnd(oPC, nToken); }
    else if(sId == READ_ID_PREV) ReadingTurn(oPC, nToken, -1);
    else if(sId == READ_ID_NEXT) ReadingTurn(oPC, nToken, 1);
}

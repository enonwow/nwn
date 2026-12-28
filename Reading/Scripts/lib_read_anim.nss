// lib_read_anim.nss - the open book in motion: the text that writes itself and the page that turns.

#include "nw_inc_nui"
#include "cfg_reading"

// In lib_reading.nss.
void ReadingLayout(object oPC, int nToken, json jState);
void ReadingSeen(object oPC, int nToken, int nView);

float ReadingGui(object oPC) { return IntToFloat(GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_SCALE)) / 100.0; }
int ReadingInt(json jState, string sKey) { return JsonGetInt(JsonObjectGet(jState, sKey)); }

// StrRef of a page as this reader sees it.
int ReadingRow(json jState, int nPage) { return ReadingInt(jState, "first") + READ_ROWS * (nPage - 1) + ReadingInt(jState, "level"); }

// ===== Writing the text =====
// The text is complete from the start; rectangles of the book's own blank paper lie over it and draw back behind the pen.
// So it works for every language and level. read_lines.2da has the length of each line (two digits, percent of the column, 00 = empty),
// made by the build; without a row there the pen crosses every line in full.

// Blank paper over a rectangle in the pixels of read_book.png.
void ReadingPaper(object oPC, int nToken, json jState, string sId, float x, float y, float w, float h)
{
    float m = JsonGetFloat(JsonObjectGet(jState, "m"));
    NuiSetBind(oPC, nToken, sId + "_on", JsonBool(w > 0.0 && h > 0.0));
    if(w <= 0.0 || h <= 0.0) return;
    NuiSetBind(oPC, nToken, sId + "_src", NuiRect(x, y, w, h));
    NuiSetBind(oPC, nToken, sId + "_dst", NuiRect(x * m, JsonGetFloat(JsonObjectGet(jState, "y")) + y * m, w * m, h * m));
}

// Stops the pen and shows the whole text.
void ReadingWriteEnd(object oPC, int nToken)
{
    SetLocalInt(oPC, READ_LVAR_RUN, GetLocalInt(oPC, READ_LVAR_RUN) + 1);
    NuiSetBind(oPC, nToken, "line_on", JsonBool(FALSE));
    NuiSetBind(oPC, nToken, "rest_on", JsonBool(FALSE));
    NuiSetBind(oPC, nToken, "page_on", JsonBool(FALSE));
}

string ReadingLines(object oPC, int nStrRef)
{
    string s = Get2DAString("read_lines", GetPlayerLanguage(oPC) == PLAYER_LANGUAGE_POLISH ? "PL" : "EN", nStrRef & 0xFFFFFF);
    return s == "" ? "99999999999999999999999999999999" : s;
}

// nPage counts from 1. nLine -1 = the title. fPen = percent of the column, below 0 = the line begins.
void ReadingWriteStep(object oPC, int nToken, int nRun, int nPage, int nLine, float fPen)
{
    if(NuiFindWindow(oPC, READ_WINDOW) != nToken || GetLocalInt(oPC, READ_LVAR_RUN) != nRun) return;
    json jState = NuiGetUserData(oPC, nToken);
    int bLeft = nPage % 2, nLevel = ReadingInt(jState, "level"), bTitle = nPage == 1 && ReadingInt(jState, "title") > 0;
    float m = JsonGetFloat(JsonObjectGet(jState, "m")), s = ReadingGui(oPC), x = bLeft ? READ_PAGE_X : READ_PAGE_X2;
    float fTop = READ_PAGE_Y + READ_BOOK_UP + (17.0 / s - 16.0) / m, fEnd = fTop + READ_PAPER_H;   // NUI pads by pixels, the layout by units
    float y = fTop, h = READ_TITLE_H, fFrom = 0.0, fTo;

    string sLines = nPage > ReadingInt(jState, "pages") ? "" : ReadingLines(oPC, ReadingRow(jState, nPage));
    if(nLine < 0)
    {
        fTo = StringToFloat(GetSubString(ReadingLines(oPC, ReadingInt(jState, "title") + nLevel), 0, 2));
        fFrom = 50.0 - fTo / 2.0;                       // centred
        fTo = 50.0 + fTo / 2.0;
    }
    else
    {
        while(GetSubString(sLines, 2 * nLine, 2) == "00") nLine++;
        h = (IntToFloat(ReadingInt(jState, "font")) + 4.0 / s) / m;
        y = fTop + (bTitle ? READ_TITLE_H : 0.0) + h * IntToFloat(nLine);
        if(2 * nLine >= GetStringLength(sLines) || y + h > fEnd)
        {
            if(!bLeft) { ReadingWriteEnd(oPC, nToken); return; }
            ReadingPaper(oPC, nToken, jState, "rest", 0.0, 0.0, 0.0, 0.0);
            ReadingWriteStep(oPC, nToken, nRun, nPage + 1, 0, -1.0);
            return;
        }
        fTo = StringToFloat(GetSubString(sLines, 2 * nLine, 2));
    }
    if(fPen < 0.0)
    {
        fPen = fFrom;
        ReadingPaper(oPC, nToken, jState, "rest", x - 12.0, y + h, READ_PAGE_W + 24.0, fEnd - y - h);
    }
    ReadingPaper(oPC, nToken, jState, "line", x - 4.0 + fPen * READ_PAGE_W / 100.0, y, READ_PAGE_W + 16.0 - fPen * READ_PAGE_W / 100.0, h);
    if(!bLeft) NuiSetBind(oPC, nToken, "page_on", JsonBool(FALSE));   // "rest" and "line" cover this page now
    fPen += 100.0 * READ_WRITE_TICK / READ_WRITE_LINE;
    if(fPen > fTo + 2.0) { nLine++; fPen = -1.0; }
    DelayCommand(READ_WRITE_TICK, ReadingWriteStep(oPC, nToken, nRun, nPage, nLine, fPen));
}

int ReadingWritten(object oPC, int nView) { return !READ_TEXT_ANIM || GetLocalInt(oPC, READ_LVAR_WRITTEN) & (1 << nView); }

// Covers both pages and starts the pen, once per spread and window.
void ReadingWrite(object oPC, int nToken, json jState)
{
    int nView = ReadingInt(jState, "view");
    ReadingWriteEnd(oPC, nToken);
    if(ReadingWritten(oPC, nView)) return;
    SetLocalInt(oPC, READ_LVAR_WRITTEN, GetLocalInt(oPC, READ_LVAR_WRITTEN) | (1 << nView));
    ReadingPaper(oPC, nToken, jState, "page", READ_PAGE_X2 - 12.0, READ_PAGE_Y, READ_PAGE_W + 24.0, READ_PAPER_H + 12.0);
    ReadingWriteStep(oPC, nToken, GetLocalInt(oPC, READ_LVAR_RUN), 2 * nView + 1, nView == 0 && ReadingInt(jState, "title") > 0 ? -1 : 0, -1.0);
}

// Text colours of one page, nAlpha 0 to 255.
void ReadingFade(object oPC, int nToken, int bLeft, int nAlpha)
{
    NuiSetBind(oPC, nToken, bLeft ? "ink_l" : "ink_r", NuiColor(43, 28, 15, nAlpha));
    if(bLeft) NuiSetBind(oPC, nToken, "red_l", NuiColor(120, 32, 22, nAlpha));
}

// The open book at rest: no leaf, full ink, arrows.
void ReadingShow(object oPC, int nToken, json jState)
{
    NuiSetBind(oPC, nToken, "leaf", JsonString("read_turn_0"));
    NuiSetBind(oPC, nToken, "cover", JsonString("read_turn_0"));
    NuiSetBind(oPC, nToken, "arrows", JsonBool(TRUE));
    ReadingWrite(oPC, nToken, jState);
    ReadingFade(oPC, nToken, TRUE, 255);
    ReadingFade(oPC, nToken, FALSE, 255);
    DelayCommand(READ_SECONDS, ReadingSeen(oPC, nToken, ReadingInt(jState, "view")));
}

// ===== Turning a page =====
// Step 1 to READ_TURN_FRAMES; the step after the last shows the new spread at rest. The leaf and the cover are whole pictures, so the
// client can never show half a frame. With READ_TEXT_TURN the old text stays up to the middle, then the new text takes its place:
// the page the leaf lies on is wiped by the cover, the other page fades. A spread still to be written stays blank until the pen starts.
void ReadingTurnStep(object oPC, int nToken, int nDir, int nStep)
{
    if(NuiFindWindow(oPC, READ_WINDOW) != nToken) return;
    json jState = NuiGetUserData(oPC, nToken);
    int bText = READ_TEXT_TURN && READ_TURN_FRAMES > 1, nHalf = READ_TURN_FRAMES / 2;
    if(nStep > READ_TURN_FRAMES)
    {
        DeleteLocalInt(oPC, READ_LVAR_TURN);
        ReadingShow(oPC, nToken, jState);
        if(!bText) ReadingLayout(oPC, nToken, jState);
        return;
    }
    string sFrame = IntToString(nDir > 0 ? nStep : READ_TURN_FRAMES + 1 - nStep);
    NuiSetBind(oPC, nToken, "leaf", JsonString("read_turn_" + sFrame));
    if(!bText) return;
    NuiSetBind(oPC, nToken, "cover", JsonString("read_cover_" + sFrame));
    int bOld = nStep <= nHalf, nAlpha = 64 * (bOld ? nHalf + 1 - nStep : nStep - nHalf);
    if(nStep == nHalf + 1) ReadingLayout(oPC, nToken, jState);
    int bLeft = bOld == (nDir > 0);                        // the page without the leaf
    int nMax = bOld || ReadingWritten(oPC, ReadingInt(jState, "view")) ? 255 : 0;
    ReadingFade(oPC, nToken, bLeft, nAlpha > nMax ? nMax : nAlpha);
    ReadingFade(oPC, nToken, !bLeft, nMax);
}

void ReadingTurn(object oPC, int nToken, int nDir)
{
    if(GetLocalInt(oPC, READ_LVAR_TURN)) return;   // one turn at a time
    json jState = NuiGetUserData(oPC, nToken);
    int v = ReadingInt(jState, "view") + nDir;
    if(v < 0 || v >= (ReadingInt(jState, "pages") + 1) / 2) return;
    SetLocalInt(oPC, READ_LVAR_TURN, TRUE);
    ReadingWriteEnd(oPC, nToken);
    NuiSetUserData(oPC, nToken, JsonObjectSet(jState, "view", JsonInt(v)));
    NuiSetBind(oPC, nToken, "arrows", JsonBool(FALSE));
    if(!READ_TEXT_TURN || READ_TURN_FRAMES < 2) NuiSetGroupLayout(oPC, nToken, READ_ID_BODY, NuiCol(JsonArrayInsert(JsonArray(), NuiSpacer())));
    AssignCommand(oPC, PlaySound("it_paper"));
    int i;
    for(i = 1; i <= READ_TURN_FRAMES + 1; i++) DelayCommand(READ_TURN_TICK * IntToFloat(i - 1), ReadingTurnStep(oPC, nToken, nDir, i));
}

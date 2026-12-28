#include "lib_alc"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();

    int nMain = NuiFindWindow(oPC, ALC_WINDOW);
    int nBook = NuiFindWindow(oPC, ALC_WIN_BOOK);

    if(nBook != 0 && nToken == nBook)
    {
        if(sEvent == EVENT_TYPE_CLICK && sElem == ALC_BTN_BOOK_CLOSE)
            NuiDestroy(oPC, nToken);
        return;
    }

    if(nMain == 0 || nToken != nMain) return;

    if(sEvent == EVENT_TYPE_CLOSE)
    {
        AlcAbortOnClose(oPC);
        return;
    }

    if(sEvent == EVENT_TYPE_CLICK)
    {
        if(sElem == ALC_BTN_BREW)
        {
            AlcStartBrew(oPC, nToken);
            return;
        }
        if(sElem == ALC_BTN_BOOK)
        {
            CreateAlcBook(oPC);
            return;
        }
    }
}

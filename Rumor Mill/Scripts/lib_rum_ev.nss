#include "lib_rum"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    if(nToken != NuiFindWindow(oPC, RUM_WINDOW)) return;

    if(sEvent == EVENT_TYPE_CLOSE)
    {
        DeleteLocalInt(oPC, RUM_LVAR_SEL_OFFER);
        DeleteLocalInt(oPC, RUM_LVAR_SEL_LEDGER);
        DeleteLocalJson(oPC, RUM_LVAR_OFFERS);
        DeleteLocalJson(oPC, RUM_LVAR_LEDGER);
        return;
    }

    if(sEvent == EVENT_TYPE_MOUSEDOWN)
    {
        if(sElem == RUM_BTN_OFFER_ROW)
            RumSelectOffer(oPC, nToken, nIdx);
        else if(sElem == RUM_BTN_LEDGER_ROW)
            RumSelectLedger(oPC, nToken, nIdx);
        return;
    }

    if(sEvent == EVENT_TYPE_CLICK)
    {
        if(sElem == RUM_BTN_CLOSE)
        {
            NuiDestroy(oPC, nToken);
            return;
        }
        if(sElem == RUM_BTN_BUY)
        {
            int nOffer = GetLocalInt(oPC, RUM_LVAR_SEL_OFFER);
            if(nOffer > 0) RumBuy(oPC, nToken, nOffer);
            return;
        }
        if(sElem == RUM_BTN_REPORT)
        {
            int nEntry = GetLocalInt(oPC, RUM_LVAR_SEL_LEDGER);
            if(nEntry > 0) RumReport(oPC, nToken, nEntry);
            return;
        }
    }
}

#include "lib_ldr"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    if(sEvent == EVENT_TYPE_CLOSE)
    {
        DeleteLocalObject(oPC, LDR_LVAR_SEL_ITEM);
        return;
    }

    if(sEvent != EVENT_TYPE_CLICK) return;

    if(sElem == LDR_BTN_CLOSE)
    {
        NuiDestroy(oPC, nToken);
        return;
    }

    if(sElem == LDR_BTN_ROW)
    {
        object oItem = GetLocalObject(oPC, LDR_LVAR_ROW_ITEMS + IntToString(nIdx));
        if(GetIsObjectValid(oItem) && GetItemPossessor(oItem) == oPC)
            SetLocalObject(oPC, LDR_LVAR_SEL_ITEM, oItem);
        LdrRefreshWindow(oPC);
        return;
    }

    if(sElem == LDR_BTN_LIGHT)
    {
        object oLit = LdrGetLitItem(oPC);
        object oSel = GetLocalObject(oPC, LDR_LVAR_SEL_ITEM);

        if(GetIsObjectValid(oLit) && (oSel == oLit || !GetIsObjectValid(oSel)))
            LdrExtinguish(oPC, "Gasisz płomień. Mrok natychmiast się przysuwa.");
        else if(GetIsObjectValid(oSel))
            LdrLight(oPC, oSel);

        LdrRefreshWindow(oPC);
        return;
    }

    if(sElem == LDR_BTN_REFUEL)
    {
        object oOil = GetItemPossessedBy(oPC, LDR_TAG_OIL);
        if(GetIsObjectValid(oOil)) LdrRefuel(oPC, oOil);
        else SendMessageToPC(oPC, "Nie masz ani kropli oleju.");

        LdrRefreshWindow(oPC);
        return;
    }
}

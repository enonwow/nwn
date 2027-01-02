#include "lib_mine"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();

    if(nToken != NuiFindWindow(oPC, MINE_WINDOW)) return;
    if(JsonGetType(MineGetState(oPC)) != JSON_TYPE_OBJECT) return;

    if(sEvent == MINE_EVENT_CLOSE)
    {
        MineRetreat(oPC, nToken);
        return;
    }

    if(sEvent != MINE_EVENT_CLICK) return;

    if(sElem == MINE_BTN_RETREAT)
    {
        MineRetreat(oPC, nToken);
        return;
    }

    if(sElem == MINE_BTN_MODE)
    {
        MineToggleMode(oPC, nToken);
        return;
    }

    int nPrefix = GetStringLength(MINE_BTN_CELL);
    if(GetStringLeft(sElem, nPrefix) == MINE_BTN_CELL)
    {
        int nIdx = StringToInt(GetSubString(sElem, nPrefix, GetStringLength(sElem) - nPrefix));
        if(nIdx < 0 || nIdx >= MINE_CELLS) return;

        if(JsonGetInt(JsonObjectGet(MineGetState(oPC), "mode")) == 0)
            MineStrike(oPC, nToken, nIdx);
        else
            MineShore(oPC, nToken, nIdx);
    }
}

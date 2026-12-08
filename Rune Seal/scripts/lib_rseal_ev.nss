#include "lib_rseal"

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();

    if(nToken != NuiFindWindow(oPC, RSEAL_WIN)) return;

    // ---- Window closed by OS/X button ----
    if(sEvent == EVENT_TYPE_CLOSE)
    {
        DeleteLocalObject(oPC, RSEAL_LVAR_SEAL);
        DeleteLocalJson  (oPC, RSEAL_LVAR_TILES);
        DeleteLocalInt   (oPC, RSEAL_LVAR_PUZZLE);
        return;
    }

    if(sEvent != EVENT_TYPE_CLICK) return;

    // ---- Close button ----
    if(sElem == RSEAL_BTN_CLOSE)
    {
        NuiDestroy(oPC, nToken);
        return;
    }

    // ---- Tile click: rotate tile CW and re-feed ----
    if(GetStringLeft(sElem, GetStringLength(RSEAL_BTN_TILE)) == RSEAL_BTN_TILE)
    {
        string sSuffix = GetStringRight(sElem,
            GetStringLength(sElem) - GetStringLength(RSEAL_BTN_TILE));
        int nIdx = StringToInt(sSuffix);
        if(nIdx < 0 || nIdx > 8) return;

        json jTiles = GetLocalJson(oPC, RSEAL_LVAR_TILES);
        int  nTile  = JsonGetInt(JsonArrayGet(jTiles, nIdx));
        int  nNew   = RsealRotateCW(nTile);

        // Rebuild array with updated tile (JsonArraySet may not exist in all EE versions)
        json jNew = JsonArray();
        int i;
        for(i = 0; i < 9; i++)
            jNew = JsonArrayInsert(jNew,
                i == nIdx ? JsonInt(nNew) : JsonArrayGet(jTiles, i));

        SetLocalJson(oPC, RSEAL_LVAR_TILES, jNew);
        RsealFeedGrid(oPC, nToken);
        RsealCheckWin(oPC, nToken);
        return;
    }
}

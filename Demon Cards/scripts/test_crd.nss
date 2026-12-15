// test_crd.nss — Zakrwawione Karty — OnUsed demo placeable script
// Place a placeable with this script set as OnUsed.
// Optional local variable on the placeable:
//   CRD_DIFF (int) : 0=easy, 1=medium, 2=hard NPC deck  (default 0)
//   CRD_OPP  (string): displayed opponent name            (default "Nieumarły Handlarz")

#include "lib_crd"

void main()
{
    object oPC  = GetLastUsedBy();
    object oObj = OBJECT_SELF;

    if(!GetIsPC(oPC)) return;

    CrdGrantStarterDeck(oPC);

    int    nDiff   = GetLocalInt(oObj, "CRD_DIFF");
    string sOppName = GetLocalString(oObj, "CRD_OPP");
    if(sOppName == "") sOppName = "Nieumarły Handlarz";

    // If a game is already open, close it first
    int nExisting = NuiFindWindow(oPC, CRD_WINDOW);
    if(nExisting != 0)
    {
        NuiDestroy(oPC, nExisting);
        DeleteLocalJson(oPC, CRD_LVAR_STATE);
    }

    CrdStartGame(oPC, nDiff, sOppName);
}

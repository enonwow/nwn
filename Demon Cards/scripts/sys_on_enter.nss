// sys_on_enter.nss — Zakrwawione Karty / Demon Cards — OnClientEnter hook

#include "lib_crd"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC) || GetIsDMPossessed(oPC)) return;

    CrdGrantStarterDeck(oPC);
}

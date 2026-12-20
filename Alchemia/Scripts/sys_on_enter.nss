#include "lib_alc"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;

    AlcCreateTables(oPC);

    int nTox = AlcGetTox(oPC);
    if(nTox >= ALC_TOX_SICK)
        AlcMsg(oPC, "W zylach wciaz krazy trucizna dawnych wywarow. Toksycznosc: " + IntToString(nTox) + ".");
}

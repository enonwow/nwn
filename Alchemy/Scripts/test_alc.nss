#include "lib_alc"

// First visit hands out a starter satchel so the cauldron is usable immediately.
void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    AlcCreateCharTables(oPC);

    if(!GetLocalInt(oPC, "ALC_STARTER_GIVEN") && AlcGetBrewsOk(oPC) == 0)
    {
        int i;
        for(i = 0; i < ALC_ING_COUNT; i++) AlcGiveIngredient(oPC, i, 3);
        SetLocalInt(oPC, "ALC_STARTER_GIVEN", TRUE);
        AlcFloat(oPC, "Stary alchemik zostawil tu sakwe z zielem. Bierzesz ja.");
    }

    CreateAlcWindow(oPC);
}

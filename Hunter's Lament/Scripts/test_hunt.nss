#include "lib_hunt"

// Demo OnUsed script for a placeable "Dziennik Łowów".
// Drop a placeable in the module, set its OnUsed to this script.
//
// Extended demo mode: if the placeable's local int HUNT_DEMO_MODE is set,
// it simulates a completed kill so you can test the harvest UI immediately.

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    object oSelf = OBJECT_SELF;
    int bDemoMode = GetLocalInt(oSelf, "HUNT_DEMO_MODE");

    if(bDemoMode)
    {
        // Force a pending kill for immediate harvest testing
        int nDemoAnimal = GetLocalInt(oSelf, "HUNT_DEMO_ANIMAL");
        if(nDemoAnimal == 0) nDemoAnimal = HUNT_ANIMAL_WOLF;

        SetLocalInt(oPC, HUNT_LVAR_STATE,       HUNT_STATE_HARVESTING);
        SetLocalInt(oPC, HUNT_LVAR_HARV_ANIMAL, nDemoAnimal);
        SetLocalJson(oPC, HUNT_LVAR_HARV_JSON,  JsonArray());
        SetLocalInt(oPC, HUNT_LVAR_TAB,         HUNT_TAB_SPOILS);

        SendMessageToPC(oPC, "[Łowy DEMO] Symulacja zabitego zwierzęcia: "
            + HuntAnimalName(nDemoAnimal) + ". Otwieranie interfejsu ćwiartowania.");
    }

    HuntOpenWindow(oPC);
}

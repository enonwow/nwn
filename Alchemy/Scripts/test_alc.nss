#include "lib_alc"

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    if(GetLocalInt(oPC, "ALC_DEMO_KIT") == 0)
    {
        SetLocalInt(oPC, "ALC_DEMO_KIT", 1);
        AlcCreateReagent(oPC, "ALC_R_BLOODWORT", 4);
        AlcCreateReagent(oPC, "ALC_R_BRIMSTONE", 3);
        AlcCreateReagent(oPC, "ALC_R_GRAVEMOSS", 2);
        AlcCreateReagent(oPC, "ALC_R_BATWING", 2);
        AlcCreateReagent(oPC, "ALC_R_BONEDUST", 2);
        AlcCreateReagent(oPC, "ALC_R_EMBERSCALE", 2);
        SendMessageToPC(oPC, "Znajdujesz przy kotle zawiniatko ze skladnikami.");
    }

    CreateAlcWindow(oPC, OBJECT_SELF);
}

#include "lib_alc"

// Demo blueprint reused for every ingredient; real modules should ship dedicated
// blueprints tagged alc_ing_<name> (see AlcIngTag in lib_alc_data).
const string ALC_DEMO_BLUEPRINT = "nw_it_msmlmisc22";

void AlcGiveStarterKit(object oPC)
{
    int i;
    for(i = 0; i < ALC_ING_COUNT; i++)
    {
        object oItem = CreateItemOnObject(ALC_DEMO_BLUEPRINT, oPC, 3);
        SetTag(oItem, AlcIngTag(i));
        SetName(oItem, AlcIngName(i));
        SetDescription(oItem, AlcIngFlavor(i));
        SetIdentified(oItem, TRUE);
    }
    SetLocalInt(oPC, "alc_demo_kit", TRUE);
    AlcMsg(oPC, "Stary alchemik wciska ci w dlonie worek zasuszonych skladnikow. 'Nie pytaj, skad.'");
}

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    if(!GetLocalInt(oPC, "alc_demo_kit"))
        AlcGiveStarterKit(oPC);

    CreateAlcWindow(oPC);
}

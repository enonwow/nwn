#include "lib_atl"

// Plain misc item used as a stand-in blueprint; swap for real inkwell / vial blueprints.
const string ATL_DEMO_BLUEPRINT = "nw_it_msmlmisc20";
const int    ATL_DEMO_INK       = 150;

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    if(!GetIsObjectValid(AtlGetInkwell(oPC)))
    {
        object oWell = CreateItemOnObject(ATL_DEMO_BLUEPRINT, oPC);
        SetTag(oWell, ATL_TAG_INKWELL);
        SetName(oWell, "Kalamarz Kartografa");
        SetLocalInt(oWell, ATL_VAR_INK, ATL_DEMO_INK);

        object oVial = CreateItemOnObject(ATL_DEMO_BLUEPRINT, oPC);
        SetTag(oVial, ATL_TAG_VIAL);
        SetName(oVial, "Flakonik Czarnego Atramentu");
        AtlMsg(oPC, "Stary kartograf wciska ci w dlon kalamarz i flakonik. \"Rysuj uczciwie. Ziemia pamieta klamstwa.\"");
    }

    AtlCreateTables(oPC);
    AtlStart(oPC);
    AtlOpen(oPC);
}

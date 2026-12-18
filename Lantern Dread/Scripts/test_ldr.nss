// Hook: placeable OnUsed. Hands out a starter kit once per use and opens the window.
// A DM can also tag the placeable's area darkness: set local int "ldr_test_dark" (0-2) on the placeable
// to persist a preset for the area it stands in.

#include "lib_ldr"

void GiveIfMissing(object oPC, string sResref, string sTag)
{
    if(!GetIsObjectValid(GetItemPossessedBy(oPC, sTag)))
        CreateItemOnObject(sResref, oPC);
}

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    if(GetLocalInt(OBJECT_SELF, "ldr_test_dark_set"))
    {
        object oArea = GetArea(OBJECT_SELF);
        int nLevel = GetLocalInt(OBJECT_SELF, "ldr_test_dark");
        LdrAreaDarkSave(GetTag(oArea), nLevel);
        SetLocalInt(oArea, LDR_LVAR_DARK_LOADED, TRUE);
        SetLocalInt(oArea, LDR_LVAR_DARK_SET, TRUE);
        SetLocalInt(oArea, LDR_LVAR_DARK, nLevel);
    }

    GiveIfMissing(oPC, "ldr_torch", LDR_TAG_TORCH);
    GiveIfMissing(oPC, "ldr_lamp", LDR_TAG_LAMP);
    GiveIfMissing(oPC, "ldr_oil", LDR_TAG_OIL);

    DelayCommand(0.5, LdrOpenWindow(oPC));
}

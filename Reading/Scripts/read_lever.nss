// Demo levers OnUsed: next character level, next reading feat, the Dwarven language, forget reading.
#include "lib_reading"

void main()
{
    object oPC = GetLastUsedBy();
    string sTag = GetTag(OBJECT_SELF);
    PlayAnimation(ANIMATION_PLACEABLE_ACTIVATE);
    DelayCommand(1.2, PlayAnimation(ANIMATION_PLACEABLE_DEACTIVATE));
    if(sTag == "read_lev_next") ReadingGrant(oPC);
    else if(sTag == "read_lev_lang" && !ReadingKnows(oPC, 1)) ReadingGive(oPC, READ_FEAT_LANG, TXT_LEARNED_LANG);
    else if(sTag == "read_lev_reset") ReadingForget(oPC);
    else if(sTag == "read_lev_xp")
    {
        int n = GetHitDice(oPC);
        if(GetXP(oPC) < n * (n + 1) * 500) SetXP(oPC, n * (n + 1) * 500);
    }
}

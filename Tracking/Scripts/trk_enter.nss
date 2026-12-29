// trk_enter.nss - DEMO ONLY. Module OnClientEnter: gives both feats and says how to begin.
#include "lib_track"
void TrackDemoGive(object oPC, int nFeat) { if(!GetHasFeat(nFeat, oPC)) ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(EffectBonusFeat(nFeat)), oPC); }
void main()
{
    object oPC = GetEnteringObject();
    if(GetIsPC(oPC))
    {
        TrackDemoGive(oPC, TRACK_FEAT_HUNT);
        TrackDemoGive(oPC, TRACK_FEAT_SENSE);
        SetShaderUniformFloat(oPC, SHADER_UNIFORM_1, 0.0);
        DelayCommand(4.0, SendMessageToPCByStrRef(oPC, TXT_WELCOME));
    }
    ExecuteScript("x3_mod_def_enter", OBJECT_SELF);
}

// Marrow & Fang — creature death hook.
//
// Attach to Module OnCreatureDeath, or via NWNX_Events:
//   NWNX_Events_SubscribeEvent("NWNX_ON_CREATURE_DEATH_BEFORE", "sys_on_death");
//
// When any non-PC creature dies, spawn a temporary "harvestable corpse"
// placeable at its location tagged with racial type and CR.
// The placeable's OnUsed calls test_mf.nss to open the harvest NUI.
//
// Corpse placeables are auto-destroyed after MF_CORPSE_LIFETIME seconds.

#include "lib_mf_def"

const float MF_CORPSE_LIFETIME = 300.0;   // 5 real minutes
const string MF_CORPSE_RESREF  = "plc_corpse";   // replace with custom HAK resref
const string MF_CORPSE_TAG     = "MF_CORPSE";

void main()
{
    object oCreature = OBJECT_SELF;

    // Only spawn for non-PC, non-companion creatures with CR >= 1
    if(GetIsPC(oCreature)) return;
    if(GetAssociate(ASSOCIATE_TYPE_HENCHMAN, GetMaster(oCreature)) == oCreature) return;

    int nCR         = FloatToInt(GetChallengeRating(oCreature));
    if(nCR < 1) return;

    int nRacialType = GetRacialType(oCreature);
    string sName    = GetName(oCreature);
    location lLoc   = GetLocation(oCreature);

    // Spawn corpse placeable
    object oCorpse = CreateObject(OBJECT_TYPE_PLACEABLE, MF_CORPSE_RESREF, lLoc, FALSE, MF_CORPSE_TAG);
    if(!GetIsObjectValid(oCorpse))
    {
        // Fallback to a known NWN placeable resref if custom one is missing
        oCorpse = CreateObject(OBJECT_TYPE_PLACEABLE, "plc_boneleg", lLoc, FALSE, MF_CORPSE_TAG);
    }
    if(!GetIsObjectValid(oCorpse)) return;

    SetName(oCorpse, "Truchło: " + sName);
    SetDescription(oCorpse,
        "Świeże truchło. Zbierz z niego użyteczne składniki, zanim się rozpadnie.",
        FALSE);

    // Store harvest metadata on the corpse
    SetLocalInt(oCorpse, MF_VAR_RACIAL_TYPE, nRacialType);
    SetLocalInt(oCorpse, MF_VAR_CR,          nCR);
    SetLocalJson(oCorpse, MF_VAR_HARVESTED,  JsonArray());

    // Wire OnUsed to open harvest NUI
    SetEventScript(oCorpse, EVENT_SCRIPT_PLACEABLE_ON_USED, "test_mf");

    // Auto-destroy corpse after lifetime expires
    DelayCommand(MF_CORPSE_LIFETIME, DestroyObject(oCorpse));
}

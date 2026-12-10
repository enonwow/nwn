// Module OnActivateItem script for the "Łańcuch Ducha" item (tag: WSP_CHAIN).
// If PC already has the cabinet open, re-focus it.
// Otherwise enters targeting mode to capture a spirit.

#include "lib_wsp"

void main()
{
    object oItem = GetItemActivated();
    object oPC   = GetItemActivator();

    if(!GetIsPC(oPC)) return;
    if(GetTag(oItem) != "WSP_CHAIN") return;

    int nToken = NuiFindWindow(oPC, WSP_WINDOW);

    // If targeting: cancel mode and open cabinet instead
    if(GetLocalInt(oPC, WSP_LVAR_TARGETING))
    {
        DeleteLocalInt(oPC, WSP_LVAR_TARGETING);
        // NWN doesn't have a direct cancel for targeting mode; just open cabinet
        WspOpenWindow(oPC);
        return;
    }

    object oTarget = GetItemActivatedTarget();

    if(GetIsObjectValid(oTarget))
    {
        // Direct-target activation from item radial (NWN EE feature)
        // Check type and attempt capture
        int bDead   = GetIsObjectValid(oTarget) && !GetIsAlive(oTarget) && !GetIsPC(oTarget);
        int bAnchor = (GetTag(oTarget) == "WSP_SPIRIT_ANCHOR");

        if(!bDead && !bAnchor)
        {
            WspOpenWindow(oPC);
            return;
        }

        // Delegate to target script logic
        SetLocalInt(oPC, WSP_LVAR_TARGETING, 1);
        AssignCommand(oPC, SetLocalInt(oPC, WSP_LVAR_TARGETING, 0));
        // Fall through to actual capture inline for direct-target case
        if(bAnchor)
        {
            if(GetLocalInt(oTarget, "WSP_ANCHOR_ONE_USE") && GetLocalInt(oTarget, "WSP_ANCHOR_USED"))
            {
                SendMessageToPC(oPC, "[Łańcuch Duchów] Duch tego miejsca już nie odpowiada.");
                return;
            }
            int nT    = GetLocalInt(oTarget, "WSP_SPIRIT_TYPE");
            string sN = GetLocalString(oTarget, "WSP_SPIRIT_NAME");
            if(sN == "") sN = "Bezimienne echo";
            if(nT < 0 || nT >= WSP_TYPES_TOTAL) nT = WSP_TYPE_DAMNED;
            if(GetLocalInt(oTarget, "WSP_ANCHOR_ONE_USE")) SetLocalInt(oTarget, "WSP_ANCHOR_USED", 1);
            WspCaptureSpirit(oPC, sN, nT);
        }
        else
        {
            int nST;
            int nStr = GetAbilityScore(oTarget, ABILITY_STRENGTH);
            int nInt = GetAbilityScore(oTarget, ABILITY_INTELLIGENCE);
            int nDex = GetAbilityScore(oTarget, ABILITY_DEXTERITY);
            int nWis = GetAbilityScore(oTarget, ABILITY_WISDOM);
            int nCon = GetAbilityScore(oTarget, ABILITY_CONSTITUTION);
            if(GetAlignmentGoodEvil(oTarget) == ALIGNMENT_EVIL && nWis >= 14)
                nST = WSP_TYPE_DAMNED;
            else if(nInt >= nStr && nInt >= nDex)
                nST = WSP_TYPE_MAGE;
            else if(nDex >= nStr && nDex >= nCon)
                nST = WSP_TYPE_ROGUE;
            else if(nWis >= 14)
                nST = WSP_TYPE_PRIEST;
            else if(nCon >= 16)
                nST = WSP_TYPE_BEAST;
            else
                nST = WSP_TYPE_WARRIOR;
            WspCaptureSpirit(oPC, GetName(oTarget), nST);
        }
    }
    else
    {
        // No direct target: enter targeting mode
        SetLocalInt(oPC, WSP_LVAR_TARGETING, 1);
        EnterTargetingMode(oPC, OBJECT_TYPE_CREATURE | OBJECT_TYPE_PLACEABLE);
        SendMessageToPC(oPC, "[Łańcuch Duchów] Wybierz zjawę lub naznaczone miejsce...");
    }
}

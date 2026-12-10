// Called from OnPlayerTarget when PC uses Łańcuch Ducha item
// and enters targeting mode (SetLocalInt WSP_LVAR_TARGETING = 1 before EnterTargetingMode).

#include "lib_wsp"

void main()
{
    object oPC = GetLastPlayerToSelectTarget();
    if(!GetIsPC(oPC)) return;

    if(!GetLocalInt(oPC, WSP_LVAR_TARGETING)) return;
    DeleteLocalInt(oPC, WSP_LVAR_TARGETING);

    object oTarget = GetTargetingModeSelectedObject();

    if(!GetIsObjectValid(oTarget))
    {
        SendMessageToPC(oPC, "[Łańcuch Duchów] Cel nieważny.");
        return;
    }

    int nType = GetObjectType(oTarget);
    if(nType != OBJECT_TYPE_CREATURE && nType != OBJECT_TYPE_PLACEABLE)
    {
        SendMessageToPC(oPC, "[Łańcuch Duchów] Łańcuch działa tylko na zjawy i naznaczone miejsca.");
        return;
    }

    if(nType == OBJECT_TYPE_CREATURE)
    {
        if(GetIsPC(oTarget))
        {
            SendMessageToPC(oPC, "[Łańcuch Duchów] Nie możesz schwytać żywej duszy.");
            return;
        }

        int bDead = !GetIsAlive(oTarget);
        int bSpirit = (GetCreatureSize(oTarget) == CREATURE_SIZE_TINY && GetRacialType(oTarget) == RACIAL_TYPE_UNDEAD);

        if(!bDead && !bSpirit)
        {
            SendMessageToPC(oPC, "[Łańcuch Duchów] Cel musi być martwy lub być zjawą.");
            return;
        }

        // Determine spirit type from creature stats
        int nSpiritType;
        int nStr  = GetAbilityScore(oTarget, ABILITY_STRENGTH);
        int nInt  = GetAbilityScore(oTarget, ABILITY_INTELLIGENCE);
        int nDex  = GetAbilityScore(oTarget, ABILITY_DEXTERITY);
        int nWis  = GetAbilityScore(oTarget, ABILITY_WISDOM);
        int nCon  = GetAbilityScore(oTarget, ABILITY_CONSTITUTION);

        if(GetAlignmentGoodEvil(oTarget) == ALIGNMENT_EVIL && nWis >= 14)
            nSpiritType = WSP_TYPE_DAMNED;
        else if(nInt >= nStr && nInt >= nDex)
            nSpiritType = WSP_TYPE_MAGE;
        else if(nDex >= nStr && nDex >= nCon)
            nSpiritType = WSP_TYPE_ROGUE;
        else if(nWis >= 14)
            nSpiritType = WSP_TYPE_PRIEST;
        else if(nCon >= 16)
            nSpiritType = WSP_TYPE_BEAST;
        else
            nSpiritType = WSP_TYPE_WARRIOR;

        string sName = GetName(oTarget);
        WspCaptureSpirit(oPC, sName, nSpiritType);
    }
    else // PLACEABLE tagged as spirit anchor
    {
        if(GetTag(oTarget) != "WSP_SPIRIT_ANCHOR")
        {
            SendMessageToPC(oPC, "[Łańcuch Duchów] To miejsce nie jest nawiedzone.");
            return;
        }

        int nSpiritType = GetLocalInt(oTarget, "WSP_SPIRIT_TYPE");
        string sName    = GetLocalString(oTarget, "WSP_SPIRIT_NAME");
        if(sName == "") sName = "Bezimienne echo";
        if(nSpiritType < 0 || nSpiritType >= WSP_TYPES_TOTAL) nSpiritType = WSP_TYPE_DAMNED;

        // Anchors may regenerate or be one-use
        int bOneUse = GetLocalInt(oTarget, "WSP_ANCHOR_ONE_USE");
        if(bOneUse)
        {
            if(GetLocalInt(oTarget, "WSP_ANCHOR_USED"))
            {
                SendMessageToPC(oPC, "[Łańcuch Duchów] Duch tego miejsca już nie odpowiada.");
                return;
            }
            SetLocalInt(oTarget, "WSP_ANCHOR_USED", 1);
        }

        WspCaptureSpirit(oPC, sName, nSpiritType);
    }
}

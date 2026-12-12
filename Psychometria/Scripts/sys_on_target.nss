// ================================================================
// sys_on_target.nss  —  Psychometria: wynik trybu celowania
// ================================================================
// Podpięcie: OnPlayerTarget → obsługa PSYCH_READ_ITEM i PSYCH_READ_CREATURE

#include "lib_psych"

void main()
{
    object oPC = GetLastPlayerToSelectTarget();
    if(!GetIsPC(oPC)) return;

    int nReadType = GetLocalInt(oPC, PSYCH_LVAR_READ_TYPE);
    if(nReadType != PSYCH_READ_ITEM && nReadType != PSYCH_READ_CREATURE) return;

    object oTarget = GetTargetingModeSelectedObject();

    if(!GetIsObjectValid(oTarget))
    {
        SendMessageToPC(oPC, "[Psychometria] Odczytanie przerwane.");
        DeleteLocalInt(oPC, PSYCH_LVAR_READ_TYPE);
        return;
    }

    if(nReadType == PSYCH_READ_ITEM)
    {
        // Wymagamy przedmiotu w posiadaniu gracza
        if(GetItemPossessor(oTarget) != oPC)
        {
            SendMessageToPC(oPC, "[Psychometria] Możesz odczytać tylko przedmiot ze swojego ekwipunku.");
            DeleteLocalInt(oPC, PSYCH_LVAR_READ_TYPE);
            return;
        }
        PsychDoReadItem(oPC, oTarget);
    }
    else if(nReadType == PSYCH_READ_CREATURE)
    {
        if(GetObjectType(oTarget) != OBJECT_TYPE_CREATURE)
        {
            SendMessageToPC(oPC, "[Psychometria] To nie jest istota.");
            DeleteLocalInt(oPC, PSYCH_LVAR_READ_TYPE);
            return;
        }
        // Odczyt istot wymaga bycia w pobliżu
        if(GetDistanceBetween(oPC, oTarget) > 5.0f)
        {
            SendMessageToPC(oPC, "[Psychometria] Musisz być bliżej, by wyczuć ślad duchowy.");
            DeleteLocalInt(oPC, PSYCH_LVAR_READ_TYPE);
            return;
        }
        PsychDoReadCreature(oPC, oTarget);
    }

    DeleteLocalInt(oPC, PSYCH_LVAR_READ_TYPE);
}

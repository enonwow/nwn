// ================================================================
// sys_on_enter.nss  —  Psychometria: rejestracja gracza przy wejściu
// ================================================================
// Podpięcie: OnClientEnter → PsychEnsureInsightRow(oPC)

#include "lib_psych_def"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC) || GetIsDMPossessed(oPC)) return;

    PsychEnsureInsightRow(oPC);
}

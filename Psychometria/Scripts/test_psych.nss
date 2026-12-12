// ================================================================
// test_psych.nss  —  OnUsed dla placeable demonstracyjnego
// ================================================================
// Ustaw ten skrypt jako OnUsed na dowolnym placeable (np. "Kamień Pamięci").
// Uruchamia okno Psychometrii dla gracza, który go używa.
//
// Aby dodać autorską wizję DM do konkretnego przedmiotu,
// ustaw zmienną lokalną PSYCH_NOTE (string) na tym przedmiocie w toolsecie.
// Przykład: SetLocalString(oItem, "PSYCH_NOTE", "Ten miecz zabił króla...");

#include "lib_psych"

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    PsychEnsureInsightRow(oPC);

    int nCharges = PsychGetCharges(oPC);
    SendMessageToPC(oPC, "[Psychometria] Aktywujesz zdolność dotyku przeszłości. " +
        "Wgląd: " + IntToString(nCharges) + "/" + IntToString(PSYCH_CHARGE_MAX) + ".");

    PsychOpen(oPC);
}

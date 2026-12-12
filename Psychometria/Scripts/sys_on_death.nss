// ================================================================
// sys_on_death.nss  —  Psychometria: imprint śmierci na wyposażeniu
// ================================================================
// Podpięcie: OnCreatureDeath (lub OnPlayerDeath dla graczy)
// Zapisuje imprint śmierci na każdym wypożyczonym przedmiocie ofiary,
// by późniejszy odczyt psychometryczny mógł go ujawnić.

#include "lib_psych_def"

void main()
{
    object oDead = GetLastPlayerDied();
    if(!GetIsObjectValid(oDead))
        oDead = OBJECT_SELF; // dla NPC hooka

    if(!GetIsObjectValid(oDead)) return;

    string sName  = GetName(oDead);
    string sArea  = GetName(GetArea(oDead));

    // Sprawdź ekwipunek — zapisuj imprint śmierci na wyposażonych slotach
    int nSlot;
    for(nSlot = 0; nSlot < NUM_INVENTORY_SLOTS; nSlot++)
    {
        object oItem = GetItemInSlot(nSlot, oDead);
        if(!GetIsObjectValid(oItem)) continue;
        string sUuid = GetObjectUUID(oItem);
        if(sUuid == "") continue;
        PsychAddDeathImprint(sUuid, sName, sArea);
    }
}

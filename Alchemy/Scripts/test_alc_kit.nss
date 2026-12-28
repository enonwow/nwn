// Debug: OnUsed of a "reagent crate" - fills the user's pouch so the cauldron can be tested at once.
#include "lib_alc"

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    AlcCreateCharTables(oPC);
    int i;
    for(i = 1; i <= 8; i++)
        AlcAddReagent(oPC, i, 4);
    SendMessageToPC(oPC, "[Alchemia] Skrzynia pelna ziol i prochow. Sakwa napelniona.");

    int nToken = NuiFindWindow(oPC, ALC_WINDOW);
    if(nToken != 0) AlcFeedAll(oPC, nToken);
}

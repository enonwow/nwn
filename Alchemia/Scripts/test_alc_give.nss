#include "lib_alc"

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    int i;
    for(i = 0; i < ALC_ING_COUNT; i++)
        AlcGiveIngredient(oPC, i, 3);
    SendMessageToPC(oPC, "[Alchemia] Zbierasz z półki garść ziół, popiołów i skrzepłej krwi.");
}

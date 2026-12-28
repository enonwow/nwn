#include "lib_alc"

// OnUsed on a "shelf" placeable: hands out two of every ingredient.
void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    int i;
    for(i = 0; i < ALC_ING_COUNT; i++)
        CreateItemOnObject(GetStringLowerCase(AlcIngTag(i)), oPC, 2);

    FloatingTextStringOnCreature("Zgarniasz z półki garść ziół, kości i bagiennego plugastwa.", oPC, FALSE);
}

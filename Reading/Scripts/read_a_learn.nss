// Scribe: the test is passed.
#include "lib_reading"

void main()
{
    object oPC = GetPCSpeaker();
    if(ReadingLevel(oPC) > 0 || GetGold(oPC) < READ_PRICE) return;
    TakeGoldFromCreature(READ_PRICE, oPC, TRUE);
    ReadingGrant(oPC);
}

#include "lib_rum"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;

    RumOnAreaEnter(oPC, GetArea(oPC));
}

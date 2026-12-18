// Hook: Module Properties -> Events -> OnClientEnter

#include "lib_ldr"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC) || GetIsDM(oPC)) return;

    LdrOnEnter(oPC);
}

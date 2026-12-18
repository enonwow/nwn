// Hook: Module Properties -> Events -> OnHeartbeat (6s)

#include "lib_ldr"

void main()
{
    object oPC = GetFirstPC();
    while(GetIsObjectValid(oPC))
    {
        if(!GetIsDM(oPC)) LdrTick(oPC);
        oPC = GetNextPC();
    }
}

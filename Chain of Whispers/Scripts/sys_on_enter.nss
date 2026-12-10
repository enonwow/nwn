#include "lib_wsp"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;

    int nCount = WspCountSpirits(oPC);
    if(nCount >= WSP_HAUNT_THRESHOLD)
    {
        WspApplyHauntEffects(oPC);
        SendMessageToPC(oPC, "[Łańcuch Duchów] Duchy w gabinecie szepczą natarczywie. Poczuj ich ciężar.");
    }
    else if(nCount > 0)
    {
        SendMessageToPC(oPC, "[Łańcuch Duchów] Masz " + IntToString(nCount) + " ducha(ów) w gabinecie.");
    }
}

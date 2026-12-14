// sys_on_enter.nss — Lunar Tides: wired to module OnClientEnter
// Checks for moon advancement, then applies current phase effects to the PC.

#include "lib_lun"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;

    // Advance moon if needed (handles server-down gaps)
    LunAdvanceMoon();

    // Apply phase effects (skips if already on correct phase)
    LunApplyEffects(oPC);

    // Greet the PC with current moon state
    int nDay   = LunGetMoonDay();
    int nPhase = LunDayToPhase(nDay);
    string sGreet = "[Lunarny] Noc " + IntToString(nDay) + " cyklu — "
                  + LunPhaseName(nPhase) + ".";
    DelayCommand(3.0, SendMessageToPC(oPC, sGreet));
}

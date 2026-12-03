// sys_on_enter.nss — player enter hook for Shadow Walk; wire to OnClientEnter

#include "lib_shw"

void main()
{
    object oPC = GetEnteringObject();
    if (!GetIsPC(oPC)) return;

    ShwInitPC(oPC);

    // Restore cached state from DB
    int nCor     = ShwDbGetCorruption(oPC);
    int nCharges = ShwDbGetCharges(oPC);

    SetLocalInt(oPC, SHW_LVAR_CORRUPTION, nCor);
    SetLocalInt(oPC, SHW_LVAR_CHARGES,    nCharges);

    // Re-apply passive effects for existing corruption
    if (nCor >= SHW_COR_TOUCHED)
        ShwApplyCorruptionEffects(oPC, nCor);

    // Notify player of their corruption status
    if (nCor >= SHW_COR_CONSUMED)
    {
        string sMsg = "[Umbra] Skażenie Mrokiem: " + IntToString(nCor) + "/100 — cień cię śledzi.";
        FloatingTextStringOnCreature(sMsg, oPC, FALSE);
        SendMessageToPC(oPC, sMsg);
    }
    else if (nCor >= SHW_COR_TOUCHED)
    {
        SendMessageToPC(oPC, "[Umbra] Skażenie Mrokiem: " + IntToString(nCor) + "/100.");
    }

    // Open panel only if the player is already corrupted (quality-of-life)
    if (nCor > 0)
        DelayCommand(2.0, ShwOpenPanel(oPC));
}

// sys_on_target.nss — player target selection handler for Shadow Walk
// Wire to OnPlayerTarget in the module's event properties.

#include "lib_shw"

void main()
{
    object oPC = GetLastPlayerToSelectTarget();
    if (!GetIsPC(oPC)) return;

    if (!GetLocalInt(oPC, SHW_LVAR_TARGETING)) return;
    DeleteLocalInt(oPC, SHW_LVAR_TARGETING);

    // Try position-based targeting first (NWN:EE supports ground tiles)
    location lTarget = GetTargetingModeSelectedPosition();
    vector   vPos    = GetPositionFromLocation(lTarget);

    // Fall back to object location if position is origin (no tile selected)
    if (vPos.x == 0.0 && vPos.y == 0.0 && vPos.z == 0.0)
    {
        object oTarget = GetTargetingModeSelectedObject();
        if (!GetIsObjectValid(oTarget))
        {
            SendMessageToPC(oPC, "[Umbra] Cel nieważny — wybierz inny.");
            return;
        }
        // Offset slightly away from the target object to avoid overlapping
        lTarget = GetLocation(oTarget);
    }

    ShwExecuteStep(oPC, lTarget);
}

// sys_on_enter.nss — module OnClientEnter hook for the Absolution system.
// Re-applies sin effects for the PC so they persist across sessions.

#include "lib_abs"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC)) return;

    string sUuid = GetObjectUUID(oPC);

    // Restore effects for any marks still on record.
    AbsRefreshAllEffects(oPC);

    // Remind the player of any active penance.
    int nPenId = AbsGetActivePenanceId(sUuid);
    if(nPenId > 0)
    {
        json jPen = AbsGetPenance(nPenId);
        if(JsonGetType(jPen) != JSON_TYPE_NULL)
        {
            string sMsg = "[Spowiedz] Masz aktywna pokute: " + AbsPenanceDesc(jPen);
            DelayCommand(5.0, SendMessageToPC(oPC, sMsg));
        }
    }
}

// test_shw.nss — demo/test script; attach as OnUsed to a placeable.
// Use in a module with the Shadow Walk hooks wired to verify functionality.

#include "lib_shw"

void main()
{
    object oPC = GetLastUsedBy();
    if (!GetIsPC(oPC)) return;

    // Ensure PC is initialized (in case OnClientEnter hook wasn't wired yet)
    ShwInitPC(oPC);
    int nCor = ShwDbGetCorruption(oPC);
    if (GetLocalInt(oPC, SHW_LVAR_CHARGES) == 0 && nCor == 0)
    {
        // Fresh state — seed charges from DB
        int nCharges = ShwDbGetCharges(oPC);
        SetLocalInt(oPC, SHW_LVAR_CHARGES,    nCharges);
        SetLocalInt(oPC, SHW_LVAR_CORRUPTION, nCor);
    }

    ShwOpenPanel(oPC);

    SendMessageToPC(oPC, "--- [Umbra] Krok przez Mrok ---");
    SendMessageToPC(oPC, "Panel otwarty. Użyj przycisku 'Krok przez Cień', aby wybrać cel teleportu.");
    SendMessageToPC(oPC, "Każdy skok dodaje " + IntToString(SHW_COR_PER_STEP) + " punktów Mroku.");
    SendMessageToPC(oPC, "Mrok maleje o " + IntToString(SHW_DECAY_PER_TICK) + " punkty na minutę.");
    SendMessageToPC(oPC, "Sanktuarium: umieść placeable z tagiem '" + SHW_SHRINE_TAG + "' w pobliżu, by oczyścić duszę.");
}

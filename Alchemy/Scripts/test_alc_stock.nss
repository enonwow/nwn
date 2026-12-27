#include "lib_alc"

// Demo chest: hands out 4 of each reagent so every recipe can be reproduced.
void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    string sList = "alc_grave_salt,alc_brimstone,alc_quicksilver,alc_bloodmoss,alc_nightshade,alc_ashroot,alc_wraith_dust,alc_ghoul_marrow";
    int nPos;
    while(sList != "")
    {
        nPos = FindSubString(sList, ",");
        string sRes = nPos == -1 ? sList : GetStringLeft(sList, nPos);
        sList = nPos == -1 ? "" : GetSubString(sList, nPos + 1, GetStringLength(sList));

        object oItem = CreateItemOnObject(sRes, oPC, 4);
        if(!GetIsObjectValid(oItem))
            SendMessageToPC(oPC, "[Alchemia] Brak blueprintu: " + sRes);
    }
    SendMessageToPC(oPC, "[Alchemia] W skrzyni znajdujesz zioła, sole i fiolki z mętnymi płynami.");
}

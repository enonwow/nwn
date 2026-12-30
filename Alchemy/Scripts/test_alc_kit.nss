#include "lib_alc"

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    CreateItemOnObject("alc_ing_bloodmoss", oPC, 4);
    CreateItemOnObject("alc_ing_silverleaf", oPC, 2);
    CreateItemOnObject("alc_ing_widowvenom", oPC, 3);
    CreateItemOnObject("alc_ing_gravedust", oPC, 4);
    CreateItemOnObject("alc_ing_ravenfeather", oPC, 2);
    CreateItemOnObject("alc_ing_emberroot", oPC, 4);
    CreateItemOnObject("alc_ing_sulfur", oPC, 3);
    CreateItemOnObject("alc_ing_ghoulfat", oPC, 2);
    SendMessageToPC(oPC, "Na ławie leży garść ziół, prochu i rzeczy, o które lepiej nie pytać.");
}

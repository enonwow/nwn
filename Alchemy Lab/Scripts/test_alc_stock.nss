#include "sql_alc"

void main()
{
    object oPC = GetLastUsedBy();
    if(!GetIsPC(oPC)) return;

    json jCache = GetLocalJson(GetModule(), ALC_LVAR_CACHE);
    json jTags = JsonObjectKeys(jCache);
    int nCount = JsonGetLength(jTags);
    int i;
    for(i = 0; i < nCount; i++)
    {
        string sTag = JsonGetString(JsonArrayGet(jTags, i));
        object oItem = CreateItemOnObject("nw_it_msmlmisc22", oPC, 3, sTag);
        SetName(oItem, JsonGetString(JsonObjectGet(JsonObjectGet(jCache, sTag), "name")));
    }

    SendMessageToPC(oPC, "Skrzynia skrzypi. Między zgniłymi szmatami znajdujesz garść podejrzanych składników.");
}

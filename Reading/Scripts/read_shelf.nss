// Bookshelf OnUsed: gives the demo books the reader does not carry yet.
#include "lib_reading"

void main()
{
    object oPC = GetLastUsedBy();
    int i, bAny;
    for(i = 1; i <= 6; i++)
    {
        string s = "read_book_" + IntToString(i);
        if(GetIsObjectValid(GetItemPossessedBy(oPC, s))) continue;
        CreateItemOnObject(s, oPC);
        bAny = TRUE;
    }
    if(!bAny) SendMessageToPCByStrRef(oPC, TXT_SHELF_FULL);
}

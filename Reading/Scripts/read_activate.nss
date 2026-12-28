// Module OnActivateItem: opens a book.
#include "lib_reading"

void main()
{
    object oBook = GetItemActivated();
    if(GetLocalInt(oBook, "READ_PAGES") > 0) ReadingOpenItem(GetItemActivator(), oBook);
    else ExecuteScript("x2_mod_def_act", OBJECT_SELF);
}

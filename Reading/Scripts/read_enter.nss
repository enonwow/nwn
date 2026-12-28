// read_enter.nss - module OnClientEnter: gives back the feats that a script granted earlier, then the game's own handler.

#include "lib_read_learn"

void main()
{
    if(GetIsPC(GetEnteringObject())) ReadingRestore(GetEnteringObject());
    ExecuteScript("x3_mod_def_enter", OBJECT_SELF);
}

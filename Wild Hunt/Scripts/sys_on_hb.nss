// sys_on_hb.nss — Wild Hunt: module OnHeartbeat hook (~6 seconds)
// Wire this to your module's OnHeartbeat event (or call it from your existing hook).
#include "lib_wh"

void main()
{
    WHTickHunt();
}

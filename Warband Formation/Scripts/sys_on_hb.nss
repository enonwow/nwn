#include "lib_wbf"

// Module OnHeartbeat — place this call in your existing heartbeat script.
// Runs every 6 seconds (default NWN module heartbeat interval).
void main()
{
    WbfOnModuleHeartbeat();
}

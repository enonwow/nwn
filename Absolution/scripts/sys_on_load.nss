// sys_on_load.nss — module OnLoad hook for the Absolution system.
// Attach to your module's OnModuleLoad event (or call from an existing handler).

#include "lib_abs_def"

void main()
{
    AbsCreateTables();
}

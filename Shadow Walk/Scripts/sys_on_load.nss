// sys_on_load.nss — module startup for Shadow Walk; wire to OnModuleLoad

#include "lib_shw"

void main()
{
    ShwCreateTables();
}

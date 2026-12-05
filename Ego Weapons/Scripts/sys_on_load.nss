// sys_on_load.nss — Ego Weapons: initialise SQLite tables on module load
#include "sql_egw"

void main()
{
    EgwCreateTables();
}

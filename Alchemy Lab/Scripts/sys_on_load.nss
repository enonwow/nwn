#include "sql_alc"

void main()
{
    AlcCreateTables();
    AlcSeedDefaults();
    SetLocalJson(GetModule(), ALC_LVAR_CACHE, AlcLoadReagentCache());
}

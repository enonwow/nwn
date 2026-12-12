// ================================================================
// sys_on_load.nss  —  Psychometria: inicjalizacja tabel przy starcie modułu
// ================================================================
// Podpięcie: OnModuleLoad → PsychCreateTables()

#include "lib_psych_def"

void main()
{
    PsychCreateTables();
}

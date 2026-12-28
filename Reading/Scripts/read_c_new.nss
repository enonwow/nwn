// Scribe: the visitor cannot read yet.
#include "lib_reading"

int StartingConditional()
{
    SetCustomToken(6100, IntToString(READ_PRICE));
    return ReadingLevel(GetPCSpeaker()) == 0;
}

// trk_used.nss - OnUsed of a clue.
#include "lib_track_task"
void main() { TrackExamine(GetLastUsedBy(), OBJECT_SELF); }

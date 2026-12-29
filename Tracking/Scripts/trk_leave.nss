// trk_leave.nss - module OnClientLeave: takes the trail and the clues of a leaving player off the ground.
#include "lib_track"
void main()
{
    TrackClear(GetExitingObject(), "S");
    TrackClear(GetExitingObject(), "C");
}

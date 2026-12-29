// trk_ev.nss - events of the list and help windows.
#include "lib_track_ui"
void main() { TrackEvent(NuiGetEventPlayer(), NuiGetEventWindow(), NuiGetEventType(), NuiGetEventElement(), NuiGetEventArrayIndex()); }

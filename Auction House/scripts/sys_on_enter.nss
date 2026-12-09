#include "lib_auc"

void main()
{
    object oPC = GetEnteringObject();
    if(!GetIsPC(oPC) || GetIsDMPossessed(oPC)) return;

    // Deliver pending gold/items from resolved auctions
    AucDeliverOutbox(oPC);
}

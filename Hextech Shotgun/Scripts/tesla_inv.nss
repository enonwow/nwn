// Module events OnPlayerEquipItem, OnPlayerUnEquipItem, OnAcquireItem, OnUnAcquireItem: the rifle follows the number and the kind of the cells, the hold follows the rifle.
#include "lib_tesla"
void main()
{
    object oPC = GetPCItemLastEquippedBy();
    if (GetCurrentlyRunningEvent() == EVENT_SCRIPT_MODULE_ON_ACQUIRE_ITEM) oPC = GetModuleItemAcquiredBy();
    else if (GetCurrentlyRunningEvent() == EVENT_SCRIPT_MODULE_ON_LOSE_ITEM) oPC = GetModuleItemLostBy();
    else if (GetCurrentlyRunningEvent() == EVENT_SCRIPT_MODULE_ON_UNEQUIP_ITEM) oPC = GetPCItemLastUnequippedBy();
    // not after cells were taken out of the slot by hand
    if (GetCurrentlyRunningEvent() != EVENT_SCRIPT_MODULE_ON_UNEQUIP_ITEM) AssignCommand(oPC, DelayCommand(0.0, TeslaLoad(oPC)));
    AssignCommand(oPC, DelayCommand(0.0, TeslaUnload(oPC)));
    AssignCommand(oPC, DelayCommand(0.0, TeslaPose(oPC)));   // after the inventory has changed
    AssignCommand(oPC, DelayCommand(0.0, TeslaRefresh(oPC)));
}

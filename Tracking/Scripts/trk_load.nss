// trk_load.nss - DEMO ONLY. Module OnModuleLoad: peaceful creatures at the waypoints TRK_MOB_1, 2 ..., each wandering about.
void main()
{
    ExecuteScript("x2_mod_def_load", OBJECT_SELF);
    string sAll = "nw_deer    nw_ox      nw_dog     nw_bearbrwnnw_chicken nw_boar    nw_badger  nw_beggmale";   // 11 characters each
    int i;
    for(i = 0; i < 8; i++)
    {
        string sName = GetSubString(sAll, i * 11, 11);
        int nEnd = FindSubString(sName, " ");
        if(nEnd > 0) sName = GetStringLeft(sName, nEnd);
        object o = CreateObject(OBJECT_TYPE_CREATURE, sName, GetLocation(GetWaypointByTag("TRK_MOB_" + IntToString(i + 1))));
        ChangeToStandardFaction(o, STANDARD_FACTION_COMMONER);
        AssignCommand(o, ActionRandomWalk());
    }
}

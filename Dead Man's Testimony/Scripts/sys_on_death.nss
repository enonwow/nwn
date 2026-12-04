// sys_on_death.nss — creature OnDeath: record death in the chronicle

#include "lib_dmt_def"

void main()
{
    object oVictim = OBJECT_SELF;
    if(GetObjectType(oVictim) != OBJECT_TYPE_CREATURE) return;

    // Skip player characters and DM-possessed creatures
    if(GetIsPC(oVictim) || GetIsDMPossessed(oVictim)) return;

    object oKiller   = GetLastKiller();
    string sKillUuid = "";
    string sKillName = "";
    int    nType     = DMT_DEATH_UNKNOWN;

    if(GetIsObjectValid(oKiller))
    {
        if(GetIsPC(oKiller))
        {
            sKillUuid = GetObjectUUID(oKiller);
            sKillName = GetName(oKiller);
            nType     = DMT_DEATH_PC_KILL;
        }
        else
        {
            // Summoned/familiar/companion acting for a PC still counts as PC kill
            object oMaster = GetMaster(oKiller);
            if(GetIsObjectValid(oMaster) && GetIsPC(oMaster))
            {
                sKillUuid = GetObjectUUID(oMaster);
                sKillName = GetName(oMaster) + " (przywolaniec)";
                nType     = DMT_DEATH_PC_KILL;
            }
            else
            {
                sKillName = GetName(oKiller);
                nType     = DMT_DEATH_NATURAL;
            }
        }
    }

    object oArea   = GetArea(oVictim);
    float  fCR     = GetChallengeRating(oVictim);

    DmtRecordDeath(
        GetName(oVictim),
        GetTag(oVictim),
        fCR,
        sKillUuid,
        sKillName,
        GetName(oArea),
        GetTag(oArea),
        nType,
        ""
    );

    // Keep the table bounded; purge runs only once per 100 deaths above limit
    int nTotal = DmtGetTotalCount();
    if(nTotal > DMT_MAX_RECORDS + 100)
        DmtPurgeOldRecords(DMT_MAX_RECORDS);
}

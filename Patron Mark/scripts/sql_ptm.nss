// SQL layer for Patron Mark module.
// Uses campaign DB "ptm" so data persists across restarts.

void PtmCreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign("ptm",
        "CREATE TABLE IF NOT EXISTS ptm_pledges ("
        "  char_uuid    TEXT PRIMARY KEY,"
        "  patron_id    INTEGER NOT NULL DEFAULT 0,"
        "  tier         INTEGER NOT NULL DEFAULT 0,"
        "  pledge_time  INTEGER NOT NULL DEFAULT 0,"
        "  ritual_time  INTEGER NOT NULL DEFAULT 0,"
        "  broken_count INTEGER NOT NULL DEFAULT 0"
        ")");
    SqlStep(q);
}

// Returns row as json object: {patron_id, tier, pledge_time, ritual_time, broken_count}
// Returns JsonNull() if the PC has no pledge.
json PtmGetPledge(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("ptm",
        "SELECT patron_id, tier, pledge_time, ritual_time, broken_count"
        " FROM ptm_pledges WHERE char_uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if(!SqlStep(q)) return JsonNull();

    json j = JsonObject();
    j = JsonObjectSet(j, "patron_id",    JsonInt(SqlGetInt(q, 0)));
    j = JsonObjectSet(j, "tier",         JsonInt(SqlGetInt(q, 1)));
    j = JsonObjectSet(j, "pledge_time",  JsonInt(SqlGetInt(q, 2)));
    j = JsonObjectSet(j, "ritual_time",  JsonInt(SqlGetInt(q, 3)));
    j = JsonObjectSet(j, "broken_count", JsonInt(SqlGetInt(q, 4)));
    return j;
}

// Insert or replace a pledge row.
void PtmUpsertPledge(object oPC, int nPatronId, int nTier)
{
    sqlquery q = SqlPrepareQueryCampaign("ptm",
        "INSERT INTO ptm_pledges (char_uuid, patron_id, tier, pledge_time, ritual_time, broken_count)"
        " VALUES (@uuid, @patron, @tier, strftime('%s','now'), strftime('%s','now'), 0)"
        " ON CONFLICT(char_uuid) DO UPDATE SET patron_id=@patron, tier=@tier");
    SqlBindString(q, "@uuid",   GetObjectUUID(oPC));
    SqlBindInt   (q, "@patron", nPatronId);
    SqlBindInt   (q, "@tier",   nTier);
    SqlStep(q);
}

// Advance tier and stamp the ritual timestamp.
void PtmAdvanceTier(object oPC, int nNewTier)
{
    sqlquery q = SqlPrepareQueryCampaign("ptm",
        "UPDATE ptm_pledges SET tier=@tier, ritual_time=strftime('%s','now')"
        " WHERE char_uuid=@uuid");
    SqlBindInt   (q, "@tier", nNewTier);
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlStep(q);
}

// Record a prohibition breach; demotes to tier 1.
void PtmRecordBreach(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("ptm",
        "UPDATE ptm_pledges SET tier=1, broken_count=broken_count+1"
        " WHERE char_uuid=@uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlStep(q);
}

// Delete the pledge entirely (forsake / clean slate).
void PtmDeletePledge(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("ptm",
        "DELETE FROM ptm_pledges WHERE char_uuid=@uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlStep(q);
}

// Returns hours elapsed since the last tier ritual (pledge_time for T1, ritual_time otherwise).
int PtmHoursSinceRitual(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("ptm",
        "SELECT CAST((strftime('%s','now') - ritual_time) / 3600 AS INTEGER)"
        " FROM ptm_pledges WHERE char_uuid=@uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

// Count how many base-item-type HEAL potions the PC carries.
int PtmCountPotions(object oPC)
{
    int nCount = 0;
    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem))
    {
        if(GetBaseItemType(oItem) == BASE_ITEM_HEALKIT ||
           GetBaseItemType(oItem) == BASE_ITEM_POTIONOFCURE)
            nCount += GetItemStackSize(oItem);
        oItem = GetNextItemInInventory(oPC);
    }
    return nCount;
}

// Destroy the first N healing potions found on the PC.
void PtmDestroyPotions(object oPC, int nCount)
{
    object oItem = GetFirstItemInInventory(oPC);
    while(GetIsObjectValid(oItem) && nCount > 0)
    {
        int nType = GetBaseItemType(oItem);
        if(nType == BASE_ITEM_HEALKIT || nType == BASE_ITEM_POTIONOFCURE)
        {
            int nStack = GetItemStackSize(oItem);
            if(nStack <= nCount)
            {
                nCount -= nStack;
                DestroyObject(oItem);
            }
            else
            {
                SetItemStackSize(oItem, nStack - nCount);
                nCount = 0;
            }
        }
        oItem = GetNextItemInInventory(oPC);
    }
}

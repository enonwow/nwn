// sql_egw.nss — Ego Weapons: SQLite schema and query helpers
// Campaign DB name: "egw"
// All weapon state lives in egw_weapons, keyed by item UUID.

void EgwCreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign("egw",
        "CREATE TABLE IF NOT EXISTS egw_weapons ("
        "item_uuid TEXT PRIMARY KEY, "
        "pc_uuid TEXT NOT NULL DEFAULT '', "
        "ego INTEGER DEFAULT 1, "
        "power_level INTEGER DEFAULT 1, "
        "demand_type INTEGER DEFAULT 1, "
        "demand_target INTEGER DEFAULT 5, "
        "demand_progress INTEGER DEFAULT 0, "
        "last_demand_met INTEGER DEFAULT 0, "
        "awaken_at INTEGER DEFAULT 0, "
        "weapon_name TEXT DEFAULT '')");
    SqlStep(q);
}

// Returns JSON object {item_uuid, pc_uuid, ego, power_level, demand_type, demand_target, demand_progress, last_demand_met, weapon_name}
// or JSON_TYPE_NULL if not found.
json EgwGetWeapon(string sItemUUID)
{
    sqlquery q = SqlPrepareQueryCampaign("egw",
        "SELECT item_uuid, pc_uuid, ego, power_level, demand_type, demand_target, demand_progress, last_demand_met, weapon_name "
        "FROM egw_weapons WHERE item_uuid = @uuid");
    SqlBindString(q, "@uuid", sItemUUID);
    if(!SqlStep(q)) return JsonNull();
    json j = JsonObject();
    j = JsonObjectSet(j, "item_uuid",        JsonString(SqlGetString(q, 0)));
    j = JsonObjectSet(j, "pc_uuid",          JsonString(SqlGetString(q, 1)));
    j = JsonObjectSet(j, "ego",              JsonInt   (SqlGetInt   (q, 2)));
    j = JsonObjectSet(j, "power_level",      JsonInt   (SqlGetInt   (q, 3)));
    j = JsonObjectSet(j, "demand_type",      JsonInt   (SqlGetInt   (q, 4)));
    j = JsonObjectSet(j, "demand_target",    JsonInt   (SqlGetInt   (q, 5)));
    j = JsonObjectSet(j, "demand_progress",  JsonInt   (SqlGetInt   (q, 6)));
    j = JsonObjectSet(j, "last_demand_met",  JsonInt   (SqlGetInt   (q, 7)));
    j = JsonObjectSet(j, "weapon_name",      JsonString(SqlGetString(q, 8)));
    return j;
}

// Returns JSON for the weapon bonded to this PC, or JSON_TYPE_NULL.
json EgwGetBondByPC(string sPCUUID)
{
    sqlquery q = SqlPrepareQueryCampaign("egw",
        "SELECT item_uuid, pc_uuid, ego, power_level, demand_type, demand_target, demand_progress, last_demand_met, weapon_name "
        "FROM egw_weapons WHERE pc_uuid = @pcu LIMIT 1");
    SqlBindString(q, "@pcu", sPCUUID);
    if(!SqlStep(q)) return JsonNull();
    json j = JsonObject();
    j = JsonObjectSet(j, "item_uuid",        JsonString(SqlGetString(q, 0)));
    j = JsonObjectSet(j, "pc_uuid",          JsonString(SqlGetString(q, 1)));
    j = JsonObjectSet(j, "ego",              JsonInt   (SqlGetInt   (q, 2)));
    j = JsonObjectSet(j, "power_level",      JsonInt   (SqlGetInt   (q, 3)));
    j = JsonObjectSet(j, "demand_type",      JsonInt   (SqlGetInt   (q, 4)));
    j = JsonObjectSet(j, "demand_target",    JsonInt   (SqlGetInt   (q, 5)));
    j = JsonObjectSet(j, "demand_progress",  JsonInt   (SqlGetInt   (q, 6)));
    j = JsonObjectSet(j, "last_demand_met",  JsonInt   (SqlGetInt   (q, 7)));
    j = JsonObjectSet(j, "weapon_name",      JsonString(SqlGetString(q, 8)));
    return j;
}

void EgwUpsertWeapon(string sItemUUID, string sPCUUID, string sWeaponName,
    int nEgo, int nPowerLevel,
    int nDemandType, int nDemandTarget, int nDemandProgress,
    int nLastDemandMet)
{
    sqlquery q = SqlPrepareQueryCampaign("egw",
        "INSERT INTO egw_weapons "
        "(item_uuid, pc_uuid, weapon_name, ego, power_level, demand_type, demand_target, demand_progress, last_demand_met, awaken_at) "
        "VALUES (@uuid, @pcu, @wname, @ego, @plvl, @dtype, @dtgt, @dprog, @ldm, strftime('%s','now')) "
        "ON CONFLICT(item_uuid) DO UPDATE SET "
        "pc_uuid=excluded.pc_uuid, weapon_name=excluded.weapon_name, ego=excluded.ego, "
        "power_level=excluded.power_level, demand_type=excluded.demand_type, "
        "demand_target=excluded.demand_target, demand_progress=excluded.demand_progress, "
        "last_demand_met=excluded.last_demand_met");
    SqlBindString(q, "@uuid",  sItemUUID);
    SqlBindString(q, "@pcu",   sPCUUID);
    SqlBindString(q, "@wname", sWeaponName);
    SqlBindInt   (q, "@ego",   nEgo);
    SqlBindInt   (q, "@plvl",  nPowerLevel);
    SqlBindInt   (q, "@dtype", nDemandType);
    SqlBindInt   (q, "@dtgt",  nDemandTarget);
    SqlBindInt   (q, "@dprog", nDemandProgress);
    SqlBindInt   (q, "@ldm",   nLastDemandMet);
    SqlStep(q);
}

void EgwDeleteWeapon(string sItemUUID)
{
    sqlquery q = SqlPrepareQueryCampaign("egw",
        "DELETE FROM egw_weapons WHERE item_uuid = @uuid");
    SqlBindString(q, "@uuid", sItemUUID);
    SqlStep(q);
}

int EgwIsAwakened(string sItemUUID)
{
    sqlquery q = SqlPrepareQueryCampaign("egw",
        "SELECT COUNT(*) FROM egw_weapons WHERE item_uuid = @uuid");
    SqlBindString(q, "@uuid", sItemUUID);
    if(SqlStep(q)) return SqlGetInt(q, 0) > 0;
    return FALSE;
}

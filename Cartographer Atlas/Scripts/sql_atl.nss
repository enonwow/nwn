#include "lib_atl_def"

// Per-character data lives in the character's own database, global area metadata in the campaign db.

void AtlCreateGlobalTables()
{
    sqlquery q = SqlPrepareQueryCampaign(ATL_DB_CAMPAIGN,
        "CREATE TABLE IF NOT EXISTS atl_areas (resref TEXT PRIMARY KEY, name TEXT DEFAULT '', w INTEGER DEFAULT 0, h INTEGER DEFAULT 0)");
    SqlStep(q);
}

void AtlRegisterArea(object oArea)
{
    sqlquery q = SqlPrepareQueryCampaign(ATL_DB_CAMPAIGN,
        "INSERT OR REPLACE INTO atl_areas (resref, name, w, h) VALUES (@r, @n, @w, @h)");
    SqlBindString(q, "@r", GetResRef(oArea));
    SqlBindString(q, "@n", GetName(oArea));
    SqlBindInt(q, "@w", GetAreaSize(AREA_WIDTH, oArea));
    SqlBindInt(q, "@h", GetAreaSize(AREA_HEIGHT, oArea));
    SqlStep(q);
}

void AtlRegisterAllAreas()
{
    object oArea = GetFirstArea();
    while(GetIsObjectValid(oArea))
    {
        AtlRegisterArea(oArea);
        oArea = GetNextArea();
    }
}

// Returns {name, w, h}; a null json when the area is unknown.
json AtlGetAreaMeta(string sResref)
{
    sqlquery q = SqlPrepareQueryCampaign(ATL_DB_CAMPAIGN,
        "SELECT name, w, h FROM atl_areas WHERE resref = @r");
    SqlBindString(q, "@r", sResref);
    if(!SqlStep(q)) return JsonNull();

    json jMeta = JsonObject();
    jMeta = JsonObjectSet(jMeta, "name", JsonString(SqlGetString(q, 0)));
    jMeta = JsonObjectSet(jMeta, "w", JsonInt(SqlGetInt(q, 1)));
    jMeta = JsonObjectSet(jMeta, "h", JsonInt(SqlGetInt(q, 2)));
    return jMeta;
}

void AtlCreateTables(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS atl_cells (area TEXT NOT NULL, cx INTEGER NOT NULL, cy INTEGER NOT NULL, seen INTEGER DEFAULT 0, PRIMARY KEY (area, cx, cy))");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS atl_pins (id INTEGER PRIMARY KEY AUTOINCREMENT, area TEXT NOT NULL, x REAL DEFAULT 0, y REAL DEFAULT 0, kind INTEGER DEFAULT 0, note TEXT DEFAULT '')");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS atl_meta (k TEXT PRIMARY KEY, v INTEGER DEFAULT 0)");
    SqlStep(q);

    int nVersion = 0;
    q = SqlPrepareQueryObject(oPC, "SELECT v FROM atl_meta WHERE k = 'schema'");
    if(SqlStep(q)) nVersion = SqlGetInt(q, 0);

    if(nVersion < 1)
    {
        q = SqlPrepareQueryObject(oPC, "ALTER TABLE atl_pins ADD COLUMN created INTEGER DEFAULT 0");
        SqlStep(q);
        q = SqlPrepareQueryObject(oPC, "CREATE INDEX IF NOT EXISTS atl_cells_area ON atl_cells (area)");
        SqlStep(q);
        q = SqlPrepareQueryObject(oPC, "INSERT OR REPLACE INTO atl_meta (k, v) VALUES ('schema', 1)");
        SqlStep(q);
    }
}

// Charting a new cell costs ink while refreshing a known one is free, so the tick checks
// existence first and only inserts what the quill can pay for.
int AtlHasCell(object oPC, string sArea, int nX, int nY)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT 1 FROM atl_cells WHERE area = @a AND cx = @x AND cy = @y");
    SqlBindString(q, "@a", sArea);
    SqlBindInt(q, "@x", nX);
    SqlBindInt(q, "@y", nY);
    return SqlStep(q);
}

void AtlInsertCell(object oPC, string sArea, int nX, int nY)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT OR REPLACE INTO atl_cells (area, cx, cy, seen) VALUES (@a, @x, @y, strftime('%s','now'))");
    SqlBindString(q, "@a", sArea);
    SqlBindInt(q, "@x", nX);
    SqlBindInt(q, "@y", nY);
    SqlStep(q);
}

// Returns 1 when the cell had faded and is now fresh again.
int AtlRefreshCell(object oPC, string sArea, int nX, int nY)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT strftime('%s','now') - seen > @stale FROM atl_cells WHERE area = @a AND cx = @x AND cy = @y");
    SqlBindInt(q, "@stale", ATL_STALE_SECS);
    SqlBindString(q, "@a", sArea);
    SqlBindInt(q, "@x", nX);
    SqlBindInt(q, "@y", nY);
    int bWasStale = SqlStep(q) && SqlGetInt(q, 0) == 1;

    q = SqlPrepareQueryObject(oPC,
        "UPDATE atl_cells SET seen = strftime('%s','now') WHERE area = @a AND cx = @x AND cy = @y");
    SqlBindString(q, "@a", sArea);
    SqlBindInt(q, "@x", nX);
    SqlBindInt(q, "@y", nY);
    SqlStep(q);
    return bWasStale;
}

int AtlCountFresh(object oPC, string sArea)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT COUNT(*) FROM atl_cells WHERE area = @a AND strftime('%s','now') - seen <= @stale");
    SqlBindString(q, "@a", sArea);
    SqlBindInt(q, "@stale", ATL_STALE_SECS);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

// Flat row-major grid (index = cy * w + cx): 0 unknown, 1 fresh, 2 faded.
json AtlGetGrid(object oPC, string sArea, int nW, int nH)
{
    json jGrid = JsonArray();
    int i;
    int nTotal = nW * nH;
    for(i = 0; i < nTotal; i++)
        jGrid = JsonArrayInsert(jGrid, JsonInt(0));

    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT cx, cy, strftime('%s','now') - seen > @stale FROM atl_cells WHERE area = @a");
    SqlBindInt(q, "@stale", ATL_STALE_SECS);
    SqlBindString(q, "@a", sArea);
    while(SqlStep(q))
    {
        int nX = SqlGetInt(q, 0);
        int nY = SqlGetInt(q, 1);
        if(nX < 0 || nX >= nW || nY < 0 || nY >= nH) continue;
        jGrid = JsonArraySet(jGrid, nY * nW + nX, JsonInt(SqlGetInt(q, 2) == 1 ? 2 : 1));
    }
    return jGrid;
}

json AtlListChartedAreas(object oPC)
{
    json jAreas = JsonArray();
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT area FROM atl_cells GROUP BY area ORDER BY MAX(seen) DESC");
    while(SqlStep(q))
        jAreas = JsonArrayInsert(jAreas, JsonString(SqlGetString(q, 0)));
    return jAreas;
}

int AtlCountPins(object oPC, string sArea)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT COUNT(*) FROM atl_pins WHERE area = @a");
    SqlBindString(q, "@a", sArea);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AtlAddPin(object oPC, string sArea, float fX, float fY, int nKind, string sNote)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO atl_pins (area, x, y, kind, note, created) VALUES (@a, @x, @y, @k, @n, strftime('%s','now'))");
    SqlBindString(q, "@a", sArea);
    SqlBindFloat(q, "@x", fX);
    SqlBindFloat(q, "@y", fY);
    SqlBindInt(q, "@k", nKind);
    SqlBindString(q, "@n", sNote);
    SqlStep(q);
}

// [{id, x, y, kind, note}, ...]
json AtlGetPins(object oPC, string sArea)
{
    json jPins = JsonArray();
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT id, x, y, kind, note FROM atl_pins WHERE area = @a ORDER BY id");
    SqlBindString(q, "@a", sArea);
    while(SqlStep(q))
    {
        json jPin = JsonObject();
        jPin = JsonObjectSet(jPin, "id", JsonInt(SqlGetInt(q, 0)));
        jPin = JsonObjectSet(jPin, "x", JsonFloat(SqlGetFloat(q, 1)));
        jPin = JsonObjectSet(jPin, "y", JsonFloat(SqlGetFloat(q, 2)));
        jPin = JsonObjectSet(jPin, "kind", JsonInt(SqlGetInt(q, 3)));
        jPin = JsonObjectSet(jPin, "note", JsonString(SqlGetString(q, 4)));
        jPins = JsonArrayInsert(jPins, jPin);
    }
    return jPins;
}

void AtlDeletePin(object oPC, int nId)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "DELETE FROM atl_pins WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    SqlStep(q);
}

// Gifted cells never overwrite the receiver's own knowledge and arrive already half-faded,
// because a copied map is somebody else's memory.
int AtlCopyCells(object oFrom, object oTo, string sArea)
{
    int nCopied = 0;
    sqlquery qRead = SqlPrepareQueryObject(oFrom,
        "SELECT cx, cy FROM atl_cells WHERE area = @a AND strftime('%s','now') - seen <= @stale");
    SqlBindString(qRead, "@a", sArea);
    SqlBindInt(qRead, "@stale", ATL_STALE_SECS);
    while(SqlStep(qRead))
    {
        sqlquery qWrite = SqlPrepareQueryObject(oTo,
            "INSERT OR IGNORE INTO atl_cells (area, cx, cy, seen) VALUES (@a, @x, @y, strftime('%s','now') - @age)");
        SqlBindString(qWrite, "@a", sArea);
        SqlBindInt(qWrite, "@x", SqlGetInt(qRead, 0));
        SqlBindInt(qWrite, "@y", SqlGetInt(qRead, 1));
        SqlBindInt(qWrite, "@age", ATL_SHARED_AGE_SECS);
        SqlStep(qWrite);
        nCopied++;
    }
    return nCopied;
}

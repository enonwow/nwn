// Global data (reagents, recipes) -> campaign DB "alchemy".
// Per-character data (pouch, flasks, known recipes, stats) -> PC object DB, saved with the .bic.

const string ALC_DB = "alchemy";

void AlcSeedReagent(int nId, string sName, int nV, int nI, int nM, int nU, string sSource, string sFlavor)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "INSERT OR REPLACE INTO alc_reagents (id, name, v, i, m, u, source, flavor) VALUES (@id, @name, @v, @i, @m, @u, @src, @fl)");
    SqlBindInt(q, "@id", nId);
    SqlBindString(q, "@name", sName);
    SqlBindInt(q, "@v", nV);
    SqlBindInt(q, "@i", nI);
    SqlBindInt(q, "@m", nM);
    SqlBindInt(q, "@u", nU);
    SqlBindString(q, "@src", sSource);
    SqlBindString(q, "@fl", sFlavor);
    SqlStep(q);
}

void AlcSeedRecipe(int nId, string sName, int nV, int nI, int nM, int nU, int nMinLvl, int nTox, string sEffect, string sFlavor)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "INSERT OR REPLACE INTO alc_recipes (id, name, v, i, m, u, min_level, tox, effect, flavor) VALUES (@id, @name, @v, @i, @m, @u, @lvl, @tox, @fx, @fl)");
    SqlBindInt(q, "@id", nId);
    SqlBindString(q, "@name", sName);
    SqlBindInt(q, "@v", nV);
    SqlBindInt(q, "@i", nI);
    SqlBindInt(q, "@m", nM);
    SqlBindInt(q, "@u", nU);
    SqlBindInt(q, "@lvl", nMinLvl);
    SqlBindInt(q, "@tox", nTox);
    SqlBindString(q, "@fx", sEffect);
    SqlBindString(q, "@fl", sFlavor);
    SqlStep(q);
}

void AlcCreateGlobalTables()
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "CREATE TABLE IF NOT EXISTS alc_reagents (id INTEGER PRIMARY KEY, name TEXT NOT NULL, v INTEGER DEFAULT 0, i INTEGER DEFAULT 0, m INTEGER DEFAULT 0, u INTEGER DEFAULT 0, source TEXT DEFAULT '', flavor TEXT DEFAULT '')");
    SqlStep(q);
    q = SqlPrepareQueryCampaign(ALC_DB,
        "CREATE TABLE IF NOT EXISTS alc_recipes (id INTEGER PRIMARY KEY, name TEXT NOT NULL, v INTEGER DEFAULT 0, i INTEGER DEFAULT 0, m INTEGER DEFAULT 0, u INTEGER DEFAULT 0, min_level INTEGER DEFAULT 1, tox INTEGER DEFAULT 10, effect TEXT DEFAULT '', flavor TEXT DEFAULT '')");
    SqlStep(q);

    // Essences: v = Vita (zycie), i = Ignis (ogien), m = Mors (smierc), u = Umbra (cien)
    AlcSeedReagent(1, "Krwawnik Polny",      3, 1, 0,  0, "herb",  "Platki barwy zakrzepnietej krwi. Pachna zelazem.");
    AlcSeedReagent(2, "Korzen Mandragory",   1, 0, 2,  2, "herb",  "Wykrzywiony jak twarz topielca. Podobno jeczy w nocy.");
    AlcSeedReagent(3, "Smoczy Popiol",       0, 4, 1,  0, "ember", "Szary proch, wciaz cieply w dotyku.");
    AlcSeedReagent(4, "Proch Kosci",         0, 0, 3,  1, "grave", "Starte na pyl koscie z zapomnianych krypt.");
    AlcSeedReagent(5, "Nocny Wilczomlecz",   0, 0, 1,  3, "grave", "Kwitnie tylko tam, gdzie nie siega swiatlo ksiezyca.");
    AlcSeedReagent(6, "Zywica Cierniowca",   2, 2, 0,  0, "ember", "Lepka, bursztynowa. Pali skore, gdy sie ja dotknie.");
    AlcSeedReagent(7, "Grobowa Plesn",      -1, 0, 3,  2, "grave", "Zielonkawy nalot z trumien. Lepiej nie wdychac.");
    AlcSeedReagent(8, "Piora Kruka",         1, 0, 0, -1, "herb",  "Czarne piora sciagniete z szubienicy. Kruk nie protestowal.");

    AlcSeedRecipe(1, "Wywar Krwawnika",        6, 2, 0, 0, 1, 12, "REGEN",    "Gesty, czerwony napar. Rany zasklepiaja sie same.");
    AlcSeedRecipe(2, "Eliksir Zelaznej Skory", 4, 4, 0, 0, 1, 18, "ACSKIN",   "Skora twardnieje jak wypalona glina.");
    AlcSeedRecipe(3, "Plomien Berserka",       3, 5, 1, 0, 2, 28, "BERSERK",  "Zyly pala zywym ogniem. Rozum ustepuje wscieklosci.");
    AlcSeedRecipe(4, "Kropla Nocnego Cienia",  0, 0, 4, 4, 2, 22, "SHADOW",   "Cienie same sciagaja sie wokol pijacego.");
    AlcSeedRecipe(5, "Antidotum Grobowe",      1, 0, 5, 3, 3, 0,  "ANTIDOTE", "Gorzkie jak zal. Wypedza trucizne, a z nia czesc nocnych dreszczy.");
    AlcSeedRecipe(6, "Esencja Wampira",        0, 0, 6, 2, 4, 40, "VAMPIRE",  "Smak zelaza na jezyku. Cos obcego patrzy twoimi oczami.");
    AlcSeedRecipe(7, "Eliksir Czujnosci",      4, 1, 2, 2, 3, 20, "VIGIL",    "Swiat wyostrza sie, a mrok przestaje miec tajemnice.");
}

void AlcCreateCharTables(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_pouch (reagent_id INTEGER PRIMARY KEY, qty INTEGER NOT NULL DEFAULT 0)");
    SqlStep(q);
    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_flasks (recipe_id INTEGER NOT NULL, quality INTEGER NOT NULL, qty INTEGER NOT NULL DEFAULT 0, PRIMARY KEY (recipe_id, quality))");
    SqlStep(q);
    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_known (recipe_id INTEGER PRIMARY KEY)");
    SqlStep(q);
    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_stats (k TEXT PRIMARY KEY, v INTEGER NOT NULL DEFAULT 0)");
    SqlStep(q);
    q = SqlPrepareQueryObject(oPC,
        "INSERT OR IGNORE INTO alc_stats (k, v) VALUES ('schema', 1)");
    SqlStep(q);
}

int AlcGetStat(object oPC, string sKey)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT v FROM alc_stats WHERE k = @k");
    SqlBindString(q, "@k", sKey);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcSetStat(object oPC, string sKey, int nValue)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "INSERT OR REPLACE INTO alc_stats (k, v) VALUES (@k, @v)");
    SqlBindString(q, "@k", sKey);
    SqlBindInt(q, "@v", nValue);
    SqlStep(q);
}

int AlcNow()
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB, "SELECT CAST(strftime('%s','now') AS INTEGER)");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

json AlcGetReagent(int nId)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB, "SELECT id, name, v, i, m, u, source, flavor FROM alc_reagents WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    if(!SqlStep(q)) return JsonNull();
    json j = JsonObject();
    j = JsonObjectSet(j, "id",     JsonInt(SqlGetInt(q, 0)));
    j = JsonObjectSet(j, "name",   JsonString(SqlGetString(q, 1)));
    j = JsonObjectSet(j, "v",      JsonInt(SqlGetInt(q, 2)));
    j = JsonObjectSet(j, "i",      JsonInt(SqlGetInt(q, 3)));
    j = JsonObjectSet(j, "m",      JsonInt(SqlGetInt(q, 4)));
    j = JsonObjectSet(j, "u",      JsonInt(SqlGetInt(q, 5)));
    j = JsonObjectSet(j, "source", JsonString(SqlGetString(q, 6)));
    j = JsonObjectSet(j, "flavor", JsonString(SqlGetString(q, 7)));
    return j;
}

json AlcGetRecipeRow(sqlquery q)
{
    json j = JsonObject();
    j = JsonObjectSet(j, "id",        JsonInt(SqlGetInt(q, 0)));
    j = JsonObjectSet(j, "name",      JsonString(SqlGetString(q, 1)));
    j = JsonObjectSet(j, "v",         JsonInt(SqlGetInt(q, 2)));
    j = JsonObjectSet(j, "i",         JsonInt(SqlGetInt(q, 3)));
    j = JsonObjectSet(j, "m",         JsonInt(SqlGetInt(q, 4)));
    j = JsonObjectSet(j, "u",         JsonInt(SqlGetInt(q, 5)));
    j = JsonObjectSet(j, "min_level", JsonInt(SqlGetInt(q, 6)));
    j = JsonObjectSet(j, "tox",       JsonInt(SqlGetInt(q, 7)));
    j = JsonObjectSet(j, "effect",    JsonString(SqlGetString(q, 8)));
    j = JsonObjectSet(j, "flavor",    JsonString(SqlGetString(q, 9)));
    return j;
}

json AlcGetRecipe(int nId)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "SELECT id, name, v, i, m, u, min_level, tox, effect, flavor FROM alc_recipes WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    if(!SqlStep(q)) return JsonNull();
    return AlcGetRecipeRow(q);
}

json AlcGetAllRecipes()
{
    json jRes = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "SELECT id, name, v, i, m, u, min_level, tox, effect, flavor FROM alc_recipes ORDER BY min_level, id");
    while(SqlStep(q))
        jRes = JsonArrayInsert(jRes, AlcGetRecipeRow(q));
    return jRes;
}

// Nearest recipe by L1 distance between essence sums; returns {recipe..., dist} or null beyond nMaxDist.
json AlcFindRecipe(int nV, int nI, int nM, int nU, int nMaxDist)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "SELECT id, name, v, i, m, u, min_level, tox, effect, flavor, abs(v - @v) + abs(i - @i) + abs(m - @m) + abs(u - @u) AS dist FROM alc_recipes ORDER BY dist LIMIT 1");
    SqlBindInt(q, "@v", nV);
    SqlBindInt(q, "@i", nI);
    SqlBindInt(q, "@m", nM);
    SqlBindInt(q, "@u", nU);
    if(!SqlStep(q)) return JsonNull();
    int nDist = SqlGetInt(q, 10);
    if(nDist > nMaxDist) return JsonNull();
    json j = AlcGetRecipeRow(q);
    return JsonObjectSet(j, "dist", JsonInt(nDist));
}

int AlcRandomReagentFromSource(string sSource)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB, "SELECT id FROM alc_reagents WHERE source = @s ORDER BY RANDOM() LIMIT 1");
    SqlBindString(q, "@s", sSource);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int AlcGetReagentQty(object oPC, int nId)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT qty FROM alc_pouch WHERE reagent_id = @id");
    SqlBindInt(q, "@id", nId);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcAddReagent(object oPC, int nId, int nQty)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO alc_pouch (reagent_id, qty) VALUES (@id, @n) ON CONFLICT(reagent_id) DO UPDATE SET qty = qty + @n");
    SqlBindInt(q, "@id", nId);
    SqlBindInt(q, "@n", nQty);
    SqlStep(q);
}

void AlcTakeReagent(object oPC, int nId, int nQty)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "UPDATE alc_pouch SET qty = qty - @n WHERE reagent_id = @id");
    SqlBindInt(q, "@id", nId);
    SqlBindInt(q, "@n", nQty);
    SqlStep(q);
    q = SqlPrepareQueryObject(oPC, "DELETE FROM alc_pouch WHERE qty <= 0");
    SqlStep(q);
}

// [{id, name, qty, v, i, m, u}, ...] for reagents the PC owns
json AlcGetPouch(object oPC)
{
    json jRes = JsonArray();
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT reagent_id, qty FROM alc_pouch WHERE qty > 0 ORDER BY reagent_id");
    while(SqlStep(q))
    {
        json jR = AlcGetReagent(SqlGetInt(q, 0));
        if(JsonGetType(jR) == JSON_TYPE_NULL) continue;
        jR = JsonObjectSet(jR, "qty", JsonInt(SqlGetInt(q, 1)));
        jRes = JsonArrayInsert(jRes, jR);
    }
    return jRes;
}

void AlcAddFlask(object oPC, int nRecipe, int nQuality)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO alc_flasks (recipe_id, quality, qty) VALUES (@r, @q, 1) ON CONFLICT(recipe_id, quality) DO UPDATE SET qty = qty + 1");
    SqlBindInt(q, "@r", nRecipe);
    SqlBindInt(q, "@q", nQuality);
    SqlStep(q);
}

int AlcTakeFlask(object oPC, int nRecipe, int nQuality)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT qty FROM alc_flasks WHERE recipe_id = @r AND quality = @q");
    SqlBindInt(q, "@r", nRecipe);
    SqlBindInt(q, "@q", nQuality);
    if(!SqlStep(q) || SqlGetInt(q, 0) <= 0) return FALSE;

    q = SqlPrepareQueryObject(oPC, "UPDATE alc_flasks SET qty = qty - 1 WHERE recipe_id = @r AND quality = @q");
    SqlBindInt(q, "@r", nRecipe);
    SqlBindInt(q, "@q", nQuality);
    SqlStep(q);
    q = SqlPrepareQueryObject(oPC, "DELETE FROM alc_flasks WHERE qty <= 0");
    SqlStep(q);
    return TRUE;
}

// [{recipe_id, quality, qty}, ...]
json AlcGetFlasks(object oPC)
{
    json jRes = JsonArray();
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT recipe_id, quality, qty FROM alc_flasks WHERE qty > 0 ORDER BY recipe_id, quality DESC");
    while(SqlStep(q))
    {
        json j = JsonObject();
        j = JsonObjectSet(j, "recipe_id", JsonInt(SqlGetInt(q, 0)));
        j = JsonObjectSet(j, "quality",   JsonInt(SqlGetInt(q, 1)));
        j = JsonObjectSet(j, "qty",       JsonInt(SqlGetInt(q, 2)));
        jRes = JsonArrayInsert(jRes, j);
    }
    return jRes;
}

int AlcIsKnown(object oPC, int nRecipe)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT 1 FROM alc_known WHERE recipe_id = @r");
    SqlBindInt(q, "@r", nRecipe);
    return SqlStep(q);
}

void AlcMarkKnown(object oPC, int nRecipe)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "INSERT OR IGNORE INTO alc_known (recipe_id) VALUES (@r)");
    SqlBindInt(q, "@r", nRecipe);
    SqlStep(q);
}

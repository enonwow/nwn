#include "lib_alc_def"

// alchemy campaign db: alc_recipes (global, seeded idempotently)
// per-character (.bic): alc_known, alc_state

void AlcSeedRecipe(int nId, string sName, int nS, int nF, int nM, int nB, int nTol, int nHeatMin, int nHeatMax, int nTox, string sEffect, int nPower, int nDuration, string sFlavor)
{
    sqlquery q = SqlPrepareQueryCampaign("alchemy",
        "INSERT OR IGNORE INTO alc_recipes (id, name, t_salt, t_sulfur, t_mercury, t_blood, tol, heat_min, heat_max, tox, effect, power, duration, flavor) " +
        "VALUES (@id, @name, @s, @f, @m, @b, @tol, @hmin, @hmax, @tox, @eff, @pow, @dur, @fl)");
    SqlBindInt(q, "@id", nId);
    SqlBindString(q, "@name", sName);
    SqlBindInt(q, "@s", nS);
    SqlBindInt(q, "@f", nF);
    SqlBindInt(q, "@m", nM);
    SqlBindInt(q, "@b", nB);
    SqlBindInt(q, "@tol", nTol);
    SqlBindInt(q, "@hmin", nHeatMin);
    SqlBindInt(q, "@hmax", nHeatMax);
    SqlBindInt(q, "@tox", nTox);
    SqlBindString(q, "@eff", sEffect);
    SqlBindInt(q, "@pow", nPower);
    SqlBindInt(q, "@dur", nDuration);
    SqlBindString(q, "@fl", sFlavor);
    SqlStep(q);
}

void AlcCreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign("alchemy",
        "CREATE TABLE IF NOT EXISTS alc_recipes (id INTEGER PRIMARY KEY, name TEXT NOT NULL, t_salt INTEGER DEFAULT 0, t_sulfur INTEGER DEFAULT 0, t_mercury INTEGER DEFAULT 0, t_blood INTEGER DEFAULT 0, tol INTEGER DEFAULT 1, heat_min INTEGER DEFAULT 0, heat_max INTEGER DEFAULT 100, tox INTEGER DEFAULT 0, effect TEXT DEFAULT '', power INTEGER DEFAULT 0, duration INTEGER DEFAULT 0, flavor TEXT DEFAULT '')");
    SqlStep(q);

    AlcSeedRecipe(1, "Eliksir Kamiennej Skóry", 8, 0, 2, 0, 1, 20, 50, 25, "ac", 3, 300,
        "Skóra twardnieje jak nagrobek, a w ustach czuć smak starej ziemi.");
    AlcSeedRecipe(2, "Wywar Żaru", 0, 8, 2, 0, 1, 60, 90, 30, "fire", 0, 180,
        "Płyn syczy w fiolce. Twoje ostrze zaczyna żarzyć się od środka.");
    AlcSeedRecipe(3, "Krew Łowcy", 0, 0, 2, 8, 1, 30, 60, 35, "regen", 2, 120,
        "Rany zasklepiają się z mokrym szelestem, jakby coś w tobie głodowało.");
    AlcSeedRecipe(4, "Srebrny Szept", 0, 2, 8, 0, 1, 10, 40, 45, "haste", 0, 60,
        "Świat zwalnia. Słyszysz własne serce jak odległy dzwon.");
    AlcSeedRecipe(5, "Całun Upiora", 6, 0, 6, 0, 2, 40, 70, 30, "conceal", 25, 240,
        "Kontury twojego ciała rozmywają się niczym dym nad cmentarzem.");
    AlcSeedRecipe(6, "Gorzka Nalewka Ghula", 2, 2, 1, 10, 2, 70, 95, 60, "str", 4, 180,
        "Mięśnie nabrzmiewają, lecz w gardle czujesz posmak padliny.");
    AlcSeedRecipe(7, "Antidotum Popiołu", 8, 6, 1, 0, 2, 25, 55, -40, "cleanse", 0, 0,
        "Gorzki popiół wypala truciznę i gorączkę. Zostaje tylko suchość w ustach.");
}

void AlcCreateCharTables(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_known (recipe_id INTEGER PRIMARY KEY, learned_at INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_state (k TEXT PRIMARY KEY, v INTEGER DEFAULT 0, updated_at INTEGER DEFAULT 0)");
    SqlStep(q);

    int bHas = FALSE;
    sqlquery qInfo = SqlPrepareQueryObject(oPC, "PRAGMA table_info(alc_known)");
    while(SqlStep(qInfo))
    {
        if(SqlGetString(qInfo, 1) == "brewed") { bHas = TRUE; break; }
    }
    if(!bHas)
    {
        sqlquery qAlt = SqlPrepareQueryObject(oPC,
            "ALTER TABLE alc_known ADD COLUMN brewed INTEGER DEFAULT 0");
        SqlStep(qAlt);
    }
}

int AlcIsKnown(object oPC, int nId)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT 1 FROM alc_known WHERE recipe_id = @id");
    SqlBindInt(q, "@id", nId);
    return SqlStep(q);
}

// returns TRUE when the recipe was newly discovered
int AlcRegisterBrew(object oPC, int nId)
{
    int bNew = !AlcIsKnown(oPC, nId);
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT OR IGNORE INTO alc_known (recipe_id, learned_at, brewed) VALUES (@id, strftime('%s','now'), 0)");
    SqlBindInt(q, "@id", nId);
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC, "UPDATE alc_known SET brewed = brewed + 1 WHERE recipe_id = @id");
    SqlBindInt(q, "@id", nId);
    SqlStep(q);
    return bNew;
}

// toxicity decays lazily so no heartbeat is needed
int AlcGetToxicity(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT MAX(0, v - (strftime('%s','now') - updated_at) / @secs) FROM alc_state WHERE k = 'tox'");
    SqlBindInt(q, "@secs", ALC_TOX_DECAY_SECS);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcSetToxicity(object oPC, int nValue)
{
    if(nValue < 0) nValue = 0;
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT OR REPLACE INTO alc_state (k, v, updated_at) VALUES ('tox', @v, strftime('%s','now'))");
    SqlBindInt(q, "@v", nValue);
    SqlStep(q);
}

// lib_read_learn.nss - what the character can read: the reading feats, the languages, learning from books.

#include "cfg_reading"

// ===== Feats =====
int ReadingFeat(int nLevel) { return nLevel == 1 ? READ_FEAT_1 : (nLevel == 2 ? READ_FEAT_2 : READ_FEAT_3); }

int ReadingLevel(object oPC)
{
    int n = 0;
    while(n < 3 && GetHasFeat(ReadingFeat(n + 1), oPC)) n++;
    return n;
}

// nLang: the item variable READ_LANG. 0 = the common tongue, everyone knows it.
int ReadingKnows(object oPC, int nLang) { return nLang < 1 || GetHasFeat(READ_FEAT_LANG + nLang - 1, oPC); }

sqlquery ReadingQuery(object oPC, string sSql) { return SqlPrepareQueryObject(oPC, sSql); }

void ReadingEnsure(object oPC)
{
    SqlStep(ReadingQuery(oPC, "CREATE TABLE IF NOT EXISTS reading_book (book TEXT PRIMARY KEY, level INTEGER NOT NULL, day INTEGER NOT NULL)"));
    SqlStep(ReadingQuery(oPC, "CREATE TABLE IF NOT EXISTS reading_feat (feat INTEGER PRIMARY KEY)"));
}

// The engine does not take such a feat as a prerequisite when a feat is chosen at level-up.
// With NWNX use NWNX_Creature_AddFeat(oPC, nFeat) instead.
void ReadingApply(object oPC, int nFeat)
{
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, TagEffect(SupernaturalEffect(EffectBonusFeat(nFeat)), READ_EFFECT), oPC);
}

void ReadingGive(object oPC, int nFeat, int nMessage)
{
    ReadingApply(oPC, nFeat);
    ReadingEnsure(oPC);
    sqlquery q = ReadingQuery(oPC, "INSERT OR IGNORE INTO reading_feat (feat) VALUES (@f)");
    SqlBindInt(q, "@f", nFeat);
    SqlStep(q);
    FloatingTextStrRefOnCreature(nMessage, oPC, FALSE);
}

// Call when the character enters the module: the effects do not survive the load of an exported character.
void ReadingRestore(object oPC)
{
    ReadingEnsure(oPC);
    sqlquery q = ReadingQuery(oPC, "SELECT feat FROM reading_feat");
    while(SqlStep(q)) if(!GetHasFeat(SqlGetInt(q, 0), oPC)) ReadingApply(oPC, SqlGetInt(q, 0));
}

// Gives the next reading feat.
void ReadingGrant(object oPC)
{
    int n = ReadingLevel(oPC) + 1;
    if(n > 3) { SendMessageToPCByStrRef(oPC, TXT_KNOWS_ALL); return; }
    ReadingGive(oPC, ReadingFeat(n), n == 1 ? TXT_LEARNED_1 : (n == 2 ? TXT_LEARNED_2 : TXT_LEARNED_3));
}

// ===== Books already read (SQLite on the character, saved with it) =====
int ReadingToday() { return (GetCalendarYear() * 12 + GetCalendarMonth()) * 28 + GetCalendarDay(); }

int ReadingCount(object oPC, string sWhere, int nValue)
{
    sqlquery q = ReadingQuery(oPC, "SELECT COUNT(*) FROM reading_book WHERE " + sWhere + " = @v");
    SqlBindInt(q, "@v", nValue);
    return SqlStep(q) ? SqlGetInt(q, 0) : 0;
}

// The whole book has been read once: it counts for the level the reader has now.
void ReadingFinish(object oPC, string sBook)
{
    int nLevel = ReadingLevel(oPC);
    if(sBook == "" || nLevel < 1 || nLevel > 2) return;
    ReadingEnsure(oPC);
    sqlquery q = ReadingQuery(oPC, "SELECT 1 FROM reading_book WHERE book = @b");
    SqlBindString(q, "@b", sBook);
    if(SqlStep(q)) return;
    if(ReadingCount(oPC, "day", ReadingToday()) >= READ_PER_DAY) { SendMessageToPCByStrRef(oPC, TXT_TIRED); return; }
    q = ReadingQuery(oPC, "INSERT INTO reading_book (book, level, day) VALUES (@b, @l, @d)");
    SqlBindString(q, "@b", sBook);
    SqlBindInt(q, "@l", nLevel);
    SqlBindInt(q, "@d", ReadingToday());
    SqlStep(q);
    if(ReadingCount(oPC, "level", nLevel) >= (nLevel == 1 ? READ_BOOKS_2 : READ_BOOKS_3)) ReadingGrant(oPC);
    else SendMessageToPCByStrRef(oPC, TXT_COUNTED);
}

void ReadingForget(object oPC)
{
    effect e = GetFirstEffect(oPC);
    while(GetIsEffectValid(e))
    {
        if(GetEffectTag(e) == READ_EFFECT) RemoveEffect(oPC, e);
        e = GetNextEffect(oPC);
    }
    ReadingEnsure(oPC);
    SqlStep(ReadingQuery(oPC, "DELETE FROM reading_book"));
    SqlStep(ReadingQuery(oPC, "DELETE FROM reading_feat"));
    SendMessageToPCByStrRef(oPC, TXT_RESET);
}

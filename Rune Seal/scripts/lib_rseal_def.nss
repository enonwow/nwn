#include "lib_nui"
#include "sql_rseal"

void RsealOpenWindow(object oPC, object oSeal);
void RsealFeedGrid(object oPC, int nToken);

// ---- Window / UI constants ----
const string RSEAL_WIN        = "RSEAL_WIN";
const string RSEAL_EV_SCRIPT  = "lib_rseal_ev";
const string RSEAL_GRP_GRID   = "rseal_grp_grid";
const string RSEAL_WIN_GEOM   = "rseal_win_geom";

// Bind prefixes — append cell index 0-8 (e.g. "rseal_ln3")
const string RSEAL_BIND_LINE_N = "rseal_ln";
const string RSEAL_BIND_LINE_E = "rseal_le";
const string RSEAL_BIND_LINE_S = "rseal_ls";
const string RSEAL_BIND_LINE_W = "rseal_lw";

// Buttons
const string RSEAL_BTN_TILE  = "rseal_t";     // + idx 0-8
const string RSEAL_BTN_CLOSE = "rseal_close";

// Status / description binds
const string RSEAL_BIND_STATUS    = "rseal_status";
const string RSEAL_BIND_STAT_COL  = "rseal_statcol";
const string RSEAL_BIND_DESC      = "rseal_desc";

// LVARs on PC
const string RSEAL_LVAR_SEAL   = "RSEAL_SEAL";
const string RSEAL_LVAR_TILES  = "RSEAL_TILES";
const string RSEAL_LVAR_PUZZLE = "RSEAL_PUZZLE_IDX";

// Dimensions (pre-scale)
const float RSEAL_CELL   = 100.0;
const float RSEAL_GRID   = 300.0;
const float RSEAL_WIN_W  = 450.0;
const float RSEAL_WIN_H  = 530.0;
const float RSEAL_LINE_W =   5.0;

// Puzzle parameters
const int   RSEAL_NUM_PUZZLES = 5;
const int   RSEAL_XP_REWARD   = 100;

// Edge bitmask bits (N=1, E=2, S=4, W=8)
const int RSEAL_N = 1;
const int RSEAL_E = 2;
const int RSEAL_S = 4;
const int RSEAL_W = 8;

// ---- Rotation helpers ----

// Single 90-degree clockwise rotation: N->E, E->S, S->W, W->N
int RsealRotateCW(int nTile)
{
    return ((nTile & RSEAL_W) >> 3)
         | ((nTile & RSEAL_N) << 1)
         | ((nTile & RSEAL_E) << 1)
         | ((nTile & RSEAL_S) << 1);
}

// Apply n clockwise rotations (0-3)
int RsealRotate(int nTile, int n)
{
    int i;
    for(i = 0; i < n; i++)
        nTile = RsealRotateCW(nTile);
    return nTile;
}

// Get edge open/closed (0 or 1) in direction dir (0=N, 1=E, 2=S, 3=W)
int RsealEdge(int nTile, int nDir)
{
    switch(nDir)
    {
        case 0: return (nTile & RSEAL_N) ? 1 : 0;
        case 1: return (nTile & RSEAL_E) ? 1 : 0;
        case 2: return (nTile & RSEAL_S) ? 1 : 0;
        case 3: return (nTile & RSEAL_W) ? 1 : 0;
    }
    return 0;
}

// Count how many of the 12 adjacencies are currently correct
int RsealCountCorrect(json jTiles)
{
    int nOK = 0;
    int r;
    int c;
    // 6 horizontal adjacencies (A.East == B.West)
    for(r = 0; r < 3; r++)
    {
        for(c = 0; c < 2; c++)
        {
            int nA = JsonGetInt(JsonArrayGet(jTiles, r*3 + c));
            int nB = JsonGetInt(JsonArrayGet(jTiles, r*3 + c + 1));
            if(RsealEdge(nA, 1) == RsealEdge(nB, 3)) nOK++;
        }
    }
    // 6 vertical adjacencies (A.South == B.North)
    for(r = 0; r < 2; r++)
    {
        for(c = 0; c < 3; c++)
        {
            int nA = JsonGetInt(JsonArrayGet(jTiles, r*3 + c));
            int nB = JsonGetInt(JsonArrayGet(jTiles, (r+1)*3 + c));
            if(RsealEdge(nA, 2) == RsealEdge(nB, 0)) nOK++;
        }
    }
    return nOK;
}

// ---- Puzzle data ----

// Returns solution edge bitmask for tile nIdx (0-8) of puzzle nPuzzle (0-4).
// All puzzles validated: all 12 adjacencies match, no open edge exits the grid.
int RsealSolutionTile(int nPuzzle, int nIdx)
{
    // Puzzle 0: closed rectangle frame  (toprow: corner-straight-corner, etc.)
    if(nPuzzle == 0)
    {
        switch(nIdx)
        {
            case 0: return  6;  // E+S
            case 1: return 10;  // E+W
            case 2: return 12;  // S+W
            case 3: return  5;  // N+S
            case 4: return  0;  // empty center
            case 5: return  5;  // N+S
            case 6: return  3;  // N+E
            case 7: return 10;  // E+W
            case 8: return  9;  // N+W
        }
    }
    // Puzzle 1: snake path  E-cap -> straight row -> corner -> straight row -> W-cap
    if(nPuzzle == 1)
    {
        switch(nIdx)
        {
            case 0: return  2;  // E cap
            case 1: return 10;  // E+W
            case 2: return 12;  // S+W corner
            case 3: return  6;  // E+S corner
            case 4: return 10;  // E+W
            case 5: return  9;  // N+W corner
            case 6: return  3;  // N+E corner
            case 7: return 10;  // E+W
            case 8: return  8;  // W cap
        }
    }
    // Puzzle 2: plus sign  (four caps pointing inward, cross center)
    if(nPuzzle == 2)
    {
        switch(nIdx)
        {
            case 0: return  0;  // empty corner
            case 1: return  4;  // S cap
            case 2: return  0;  // empty corner
            case 3: return  2;  // E cap
            case 4: return 15;  // all four directions
            case 5: return  8;  // W cap
            case 6: return  0;  // empty corner
            case 7: return  1;  // N cap
            case 8: return  0;  // empty corner
        }
    }
    // Puzzle 3: U-shape  (two parallel descending rails joined at the bottom)
    if(nPuzzle == 3)
    {
        switch(nIdx)
        {
            case 0: return  4;  // S cap
            case 1: return  0;  // empty
            case 2: return  4;  // S cap
            case 3: return  5;  // N+S
            case 4: return  0;  // empty
            case 5: return  5;  // N+S
            case 6: return  3;  // N+E
            case 7: return 10;  // E+W
            case 8: return  9;  // N+W
        }
    }
    // Puzzle 4: Z-path  (top-center to bottom-left, two corners)
    if(nPuzzle == 4)
    {
        switch(nIdx)
        {
            case 0: return  0;  // empty
            case 1: return  6;  // E+S corner
            case 2: return  8;  // W cap
            case 3: return  6;  // E+S corner
            case 4: return  9;  // N+W corner
            case 5: return  0;  // empty
            case 6: return  1;  // N cap
            case 7: return  0;  // empty
            case 8: return  0;  // empty
        }
    }
    return 0;
}

// Returns initial CW scramble count (1-3) per tile so no non-blank tile starts solved.
// Symmetric tiles (5 or 10) always use odd scrambles to avoid period-2 identity.
int RsealInitialScramble(int nPuzzle, int nIdx)
{
    if(nPuzzle == 0)
    {
        switch(nIdx)
        {
            case 0: return 1; case 1: return 3; case 2: return 2;
            case 3: return 3; case 4: return 0; case 5: return 3;
            case 6: return 2; case 7: return 1; case 8: return 2;
        }
    }
    if(nPuzzle == 1)
    {
        switch(nIdx)
        {
            case 0: return 3; case 1: return 1; case 2: return 3;
            case 3: return 1; case 4: return 3; case 5: return 1;
            case 6: return 3; case 7: return 1; case 8: return 3;
        }
    }
    if(nPuzzle == 2)
    {
        switch(nIdx)
        {
            case 0: return 0; case 1: return 1; case 2: return 0;
            case 3: return 1; case 4: return 0; case 5: return 1;
            case 6: return 0; case 7: return 1; case 8: return 0;
        }
    }
    if(nPuzzle == 3)
    {
        switch(nIdx)
        {
            case 0: return 1; case 1: return 0; case 2: return 1;
            case 3: return 3; case 4: return 0; case 5: return 3;
            case 6: return 2; case 7: return 3; case 8: return 2;
        }
    }
    if(nPuzzle == 4)
    {
        switch(nIdx)
        {
            case 0: return 0; case 1: return 1; case 2: return 3;
            case 3: return 3; case 4: return 2; case 5: return 0;
            case 6: return 1; case 7: return 0; case 8: return 0;
        }
    }
    return 1;
}

// Assign puzzle to this placeable (random on first use, then remembered).
// DMs can override via RSEAL_PUZZLE_OVERRIDE local int (1-5).
int RsealSelectPuzzle(object oPlaceable)
{
    int nStored = GetLocalInt(oPlaceable, "RSEAL_PUZZLE");
    if(nStored >= 1 && nStored <= RSEAL_NUM_PUZZLES)
        return nStored - 1;

    int nOverride = GetLocalInt(oPlaceable, "RSEAL_PUZZLE_OVERRIDE");
    if(nOverride >= 1 && nOverride <= RSEAL_NUM_PUZZLES)
    {
        SetLocalInt(oPlaceable, "RSEAL_PUZZLE", nOverride);
        return nOverride - 1;
    }

    int nNew = Random(RSEAL_NUM_PUZZLES);
    SetLocalInt(oPlaceable, "RSEAL_PUZZLE", nNew + 1);
    return nNew;
}

// Build the initial (scrambled) tile array for a puzzle
json RsealBuildInitialTiles(int nPuzzle)
{
    json jTiles = JsonArray();
    int i;
    for(i = 0; i < 9; i++)
    {
        int nSol     = RsealSolutionTile(nPuzzle, i);
        int nScramble = RsealInitialScramble(nPuzzle, i);
        jTiles = JsonArrayInsert(jTiles, JsonInt(RsealRotate(nSol, nScramble)));
    }
    return jTiles;
}

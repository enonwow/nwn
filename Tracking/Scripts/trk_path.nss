// trk_path.nss - finds a way for TrackPath over the walkable ground; OBJECT_SELF = the player.
// A breadth-first search on squares of TRACK_CELL metres, from the goal to the start. It works in pieces, so a large area does not
// reach the script limit: when little of the limit is left, the rest runs right after.
// shortcut: only the area's own ground counts, not placeables; add a line of sight test if trails cross large ones.

#include "lib_track"

object A;
int W, H;

int Solid(float x, float y) { return StringToInt(Get2DAString("surfacemat", "Walk", GetSurfaceMaterial(Location(A, Vector(x, y, 0.0), 0.0)))); }

int Walk(int cx, int cy)
{
    if(cx < 0 || cy < 0 || cx >= W || cy >= H) return FALSE;
    string s = "TRK_G" + IntToString(cy * W + cx);
    int n = GetLocalInt(A, s);   // kept on the area: 1 walkable, 2 not
    if(!n)
    {
        float x = (IntToFloat(cx) + 0.5) * TRACK_CELL, y = (IntToFloat(cy) + 0.5) * TRACK_CELL, r = TRACK_CELL * 0.35;
        n = Solid(x, y) && Solid(x - r, y) && Solid(x + r, y) && Solid(x, y - r) && Solid(x, y + r) ? 1 : 2;
        SetLocalInt(A, s, n);
    }
    return n == 1;
}

int Cell(float f) { return FloatToInt(f / TRACK_CELL); }

int Clear(float x0, float y0, float x1, float y1)
{
    float d = sqrt((x1 - x0) * (x1 - x0) + (y1 - y0) * (y1 - y0));
    int i, n = FloatToInt(d) + 1;
    for(i = 1; i < n; i++)
    {
        float t = IntToFloat(i) / IntToFloat(n);
        if(!Walk(Cell(x0 + (x1 - x0) * t), Cell(y0 + (y1 - y0) * t))) return FALSE;
    }
    return TRUE;
}

float GetX(string s, int i) { return GetLocalFloat(OBJECT_SELF, s + IntToString(i) + "X"); }
float GetY(string s, int i) { return GetLocalFloat(OBJECT_SELF, s + IntToString(i) + "Y"); }
void Put(string s, int i, float x, float y) { SetLocalFloat(OBJECT_SELF, s + IntToString(i) + "X", x); SetLocalFloat(OBJECT_SELF, s + IntToString(i) + "Y", y); }

// The squares become a line with few corners, then strides of equal length with soft turns.
void Finish()
{
    int nGen = GetLocalInt(OBJECT_SELF, "TRK_GEN") * 30000;
    string sPath = GetLocalString(OBJECT_SELF, "TRK_PATH");
    vector vFrom = GetPositionFromLocation(GetLocalLocation(OBJECT_SELF, "TRK_FROM")), vTo = GetPositionFromLocation(GetLocalLocation(OBJECT_SELF, "TRK_TO"));
    int c = Cell(vFrom.y) * W + Cell(vFrom.x), nGoal = Cell(vTo.y) * W + Cell(vTo.x), n = 1, i, j;
    Put("TRKA_", 0, vFrom.x, vFrom.y);
    while(c != nGoal)
    {
        c = GetLocalInt(OBJECT_SELF, "TRK_P" + IntToString(c)) - nGen - 1;
        Put("TRKA_", n++, (IntToFloat(c % W) + 0.5) * TRACK_CELL, (IntToFloat(c / W) + 0.5) * TRACK_CELL);
    }
    Put("TRKA_", n - 1, vTo.x, vTo.y);

    float x = vFrom.x, y = vFrom.y, fLeft;
    int k = 1;
    Put(sPath, 0, x, y);
    for(i = 0; i < n - 1 && k <= TRACK_STRIDES_MAX; i = j)
    {
        j = i + 1;
        while(j + 1 < n && j - i < 8 && Clear(GetX("TRKA_", i), GetY("TRKA_", i), GetX("TRKA_", j + 1), GetY("TRKA_", j + 1))) j++;
        float bx = GetX("TRKA_", j), by = GetY("TRKA_", j);
        fLeft = sqrt((bx - x) * (bx - x) + (by - y) * (by - y));
        while(fLeft >= TRACK_STRIDE && k <= TRACK_STRIDES_MAX)
        {
            x += (bx - x) * TRACK_STRIDE / fLeft;
            y += (by - y) * TRACK_STRIDE / fLeft;
            Put(sPath, k++, x, y);
            fLeft -= TRACK_STRIDE;
        }
    }
    int nPass;
    for(nPass = 0; nPass < 2; nPass++)
        for(i = 1; i < k - 1; i++)
            Put(sPath, i, (GetX(sPath, i - 1) + GetX(sPath, i) + GetX(sPath, i + 1)) / 3.0, (GetY(sPath, i - 1) + GetY(sPath, i) + GetY(sPath, i + 1)) / 3.0);
    for(i = 0; i < k - 1; i++)
        SetLocalFloat(OBJECT_SELF, sPath + IntToString(i) + "F", VectorToAngle(Vector(GetX(sPath, i + 1) - GetX(sPath, i), GetY(sPath, i + 1) - GetY(sPath, i))));
    // Close to a house the ground height may be that of its roof: more than 1 m up or down per stride is no ground one can walk.
    float z = vFrom.z, fNew;
    j = -1;
    for(i = 0; i < k; i++)
    {
        fNew = GetGroundHeight(Location(A, Vector(GetX(sPath, i), GetY(sPath, i), 0.0), 0.0));
        if(fabs(fNew - z) <= IntToFloat(i - j)) { z = fNew; j = i; }
        SetLocalFloat(OBJECT_SELF, sPath + IntToString(i) + "Z", z);
    }
    SetLocalInt(OBJECT_SELF, sPath + "N", k - 1);
    SetLocalObject(OBJECT_SELF, sPath + "AREA", A);
    DeleteLocalInt(OBJECT_SELF, "TRK_BUSY");
    ExecuteScript("trk_done", OBJECT_SELF);
}

void Search()
{
    int nGen = GetLocalInt(OBJECT_SELF, "TRK_GEN") * 30000, nHead = GetLocalInt(OBJECT_SELF, "TRK_HEAD"), nTail = GetLocalInt(OBJECT_SELF, "TRK_TAIL");
    vector vFrom = GetPositionFromLocation(GetLocalLocation(OBJECT_SELF, "TRK_FROM")), vTo = GetPositionFromLocation(GetLocalLocation(OBJECT_SELF, "TRK_TO"));
    int nStart = Cell(vFrom.y) * W + Cell(vFrom.x), nGoal = Cell(vTo.y) * W + Cell(vTo.x), d, c, cx, cy, nx, ny, bOpen;
    string sNext;
    if(!nTail)
    {
        SetLocalInt(OBJECT_SELF, "TRK_Q0", nGoal);
        SetLocalInt(OBJECT_SELF, "TRK_P" + IntToString(nGoal), nGen + nGoal + 1);
        nTail = 1;
    }
    while(nHead < nTail)
    {
        if(GetScriptInstructionsRemaining() < 100000)
        {
            SetLocalInt(OBJECT_SELF, "TRK_HEAD", nHead);
            SetLocalInt(OBJECT_SELF, "TRK_TAIL", nTail);
            DelayCommand(0.0, ExecuteScript("trk_path", OBJECT_SELF));
            return;
        }
        c = GetLocalInt(OBJECT_SELF, "TRK_Q" + IntToString(nHead++));
        if(c == nStart) { SetLocalInt(OBJECT_SELF, "TRK_BUSY", 2); DelayCommand(0.0, ExecuteScript("trk_path", OBJECT_SELF)); return; }
        cx = c % W;
        cy = c / W;
        for(d = 0; d < 8; d++)   // the four sides first, then the corners
        {
            nx = cx + (d == 0 || d == 4 || d == 5 ? 1 : (d == 1 || d == 6 || d == 7 ? -1 : 0));
            ny = cy + (d == 2 || d == 4 || d == 6 ? 1 : (d == 3 || d == 5 || d == 7 ? -1 : 0));
            sNext = "TRK_P" + IntToString(ny * W + nx);
            bOpen = nx >= 0 && ny >= 0 && nx < W && ny < H && GetLocalInt(OBJECT_SELF, sNext) <= nGen;
            // both ends count as walkable: a creature may stand close to a wall
            if(bOpen && (ny * W + nx == nStart || Walk(nx, ny)) && (d < 4 || (Walk(nx, cy) && Walk(cx, ny))))
            {
                SetLocalInt(OBJECT_SELF, sNext, nGen + c + 1);
                SetLocalInt(OBJECT_SELF, "TRK_Q" + IntToString(nTail++), ny * W + nx);
            }
        }
    }
    DeleteLocalInt(OBJECT_SELF, "TRK_BUSY");   // no way at all
    SetLocalInt(OBJECT_SELF, GetLocalString(OBJECT_SELF, "TRK_PATH") + "N", 0);
    ExecuteScript("trk_done", OBJECT_SELF);
}

void main()
{
    A = GetAreaFromLocation(GetLocalLocation(OBJECT_SELF, "TRK_FROM"));
    W = FloatToInt(IntToFloat(GetAreaSize(AREA_WIDTH, A)) * 10.0 / TRACK_CELL);
    H = FloatToInt(IntToFloat(GetAreaSize(AREA_HEIGHT, A)) * 10.0 / TRACK_CELL);
    if(GetLocalInt(OBJECT_SELF, "TRK_BUSY") == 2) Finish();
    else if(GetLocalInt(OBJECT_SELF, "TRK_BUSY")) Search();
}

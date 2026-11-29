#include "lib_nui"
#include "sql_wbf"

void WbfOpenWindow(object oPC);
void WbfFeedWindow(object oPC, int nToken);
void WbfFeedFormationList(object oPC, int nToken);
void WbfBreakFormation(object oLeader, int bAutoBreak);
void WbfOnModuleHeartbeat();

// ----------------------------------------------------------------
// Formation IDs
// ----------------------------------------------------------------

const int WBF_FORM_NONE     = 0;
const int WBF_FORM_IRON     = 1;   // Zelazna Linia  — 2+ z tarczami
const int WBF_FORM_WOLF     = 2;   // Szpica Wilkow  — 3+ dowolnych
const int WBF_FORM_TORTOISE = 3;   // Zolw           — 3+ wszyscy z tarczami
const int WBF_FORM_HUNT     = 4;   // Sfora Lowiecka — 4+ dowolnych
const int WBF_FORM_COUNT    = 4;

// ----------------------------------------------------------------
// NUI identifiers
// ----------------------------------------------------------------

const string WBF_WINDOW    = "WBF_WINDOW";
const string WBF_EV_SCRIPT = "lib_wbf_ev";
const string WBF_WIN_GEOM  = "wbf_win_geom";

// Formation list (NuiList, one entry per formation)
const string WBF_BIND_ROW_NAME   = "wbf_row_name";    // string array
const string WBF_BIND_ROW_REQ    = "wbf_row_req";     // string array
const string WBF_BIND_ROW_FX     = "wbf_row_fx";      // string array
const string WBF_BIND_ROW_BTN_ENA = "wbf_row_btnenable"; // bool array — activate button
const string WBF_BIND_ROW_BTNLBL = "wbf_row_btnlbl";  // string array — "Aktywuj" / "Aktywna"
const string WBF_BIND_ROW_ENC    = "wbf_row_enc";     // bool array — encourage active row

// Status panel
const string WBF_BIND_STATUS_LBL = "wbf_status";      // current formation name or "BRAK"
const string WBF_BIND_ROSTER_TXT = "wbf_roster";      // multiline roster string
const string WBF_BIND_NEARBY_CNT = "wbf_nearby_cnt";  // "W zasięgu: N graczy"
const string WBF_BIND_BREAK_ENA  = "wbf_break_ena";   // bool — Break button enabled

// Buttons
const string WBF_BTN_ROW_ACT = "wbf_btn_act";   // per-row activate (index = formation index 0..3)
const string WBF_BTN_BREAK   = "wbf_btn_break";
const string WBF_BTN_CLOSE   = "wbf_btn_close";

// ----------------------------------------------------------------
// Local variables on PCs
// ----------------------------------------------------------------

// On the formation LEADER
const string WBF_LVAR_FORM_ID      = "WBF_FORM_ID";       // int  — active formation ID, 0 = none
const string WBF_LVAR_MEMBERS      = "WBF_MEMBERS";        // json — array of member UUIDs (not leader)
const string WBF_LVAR_ACTIVATED_AT = "WBF_ACT_AT";         // int  — unix timestamp of activation

// On EVERY participant (including leader)
const string WBF_LVAR_IN_FORMATION = "WBF_IN_FORM";        // string — leader's UUID, "" = not in any

// ----------------------------------------------------------------
// Effect / range constants
// ----------------------------------------------------------------

const string WBF_EFFECT_TAG = "WBF_FX";
const float  WBF_RANGE      = 7.0;    // meters for formation cohesion

// ----------------------------------------------------------------
// Window geometry
// ----------------------------------------------------------------

const float WBF_W      = 500.0;
const float WBF_H      = 480.0;
const float WBF_ROW_H  = 70.0;
const float WBF_LIST_H = 310.0;

// ----------------------------------------------------------------
// Formation metadata helpers
// ----------------------------------------------------------------

string WbfGetName(int nFormId)
{
    switch(nFormId)
    {
        case WBF_FORM_IRON:     return "Zelazna Linia";
        case WBF_FORM_WOLF:     return "Szpica Wilkow";
        case WBF_FORM_TORTOISE: return "Zolw";
        case WBF_FORM_HUNT:     return "Sfora Lowiecka";
    }
    return "BRAK";
}

string WbfGetNamePL(int nFormId)
{
    switch(nFormId)
    {
        case WBF_FORM_IRON:     return "Zelazna Linia";
        case WBF_FORM_WOLF:     return "Szpica Wilkow";
        case WBF_FORM_TORTOISE: return "Zolw";
        case WBF_FORM_HUNT:     return "Sfora Lowiecka";
    }
    return "brak";
}

string WbfGetRequirementText(int nFormId)
{
    switch(nFormId)
    {
        case WBF_FORM_IRON:     return "Min. 2 graczy, min. 2 z tarcza";
        case WBF_FORM_WOLF:     return "Min. 3 graczy";
        case WBF_FORM_TORTOISE: return "Min. 3 graczy, wszyscy z tarcza";
        case WBF_FORM_HUNT:     return "Min. 4 graczy";
    }
    return "";
}

string WbfGetEffectsText(int nFormId)
{
    switch(nFormId)
    {
        case WBF_FORM_IRON:     return "+2 PZ pancerza (unik), -15% ruchu";
        case WBF_FORM_WOLF:     return "+2 do trafienia, +10% ruchu";
        case WBF_FORM_TORTOISE: return "+4 PZ pancerza (unik), odp. na oglusenie, -30% ruchu";
        case WBF_FORM_HUNT:     return "+3 do trafienia, odpornosc na strach";
    }
    return "";
}

int WbfGetMinMembers(int nFormId)
{
    switch(nFormId)
    {
        case WBF_FORM_IRON:     return 2;
        case WBF_FORM_WOLF:     return 3;
        case WBF_FORM_TORTOISE: return 3;
        case WBF_FORM_HUNT:     return 4;
    }
    return 99;
}

// Returns 1 if formation requires some/all members to carry shields.
int WbfRequiresShields(int nFormId)
{
    return (nFormId == WBF_FORM_IRON || nFormId == WBF_FORM_TORTOISE);
}

// Returns minimum shield carriers needed (0 = none, -1 = ALL must have shields).
int WbfGetMinShields(int nFormId)
{
    switch(nFormId)
    {
        case WBF_FORM_IRON:     return 2;
        case WBF_FORM_TORTOISE: return -1;  // -1 = ALL
    }
    return 0;
}

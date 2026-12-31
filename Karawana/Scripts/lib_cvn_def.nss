#include "lib_nui"
#include "sql_cvn"

const string CVN_WINDOW     = "CVN_WINDOW";
const string CVN_EV_SCRIPT  = "lib_cvn_ev";
const string CVN_GRP_SWAP   = "CVN_GRP_SWAP";
const string CVN_WIN_GEOM   = "cvn_win_geom";

// Main view binds
const string CVN_BIND_MARKET    = "cvn_market";
const string CVN_BIND_RANK      = "cvn_rank";
const string CVN_BIND_ROW_LBL   = "cvn_row_lbl";
const string CVN_BIND_ROWCOUNT  = "cvn_rowcount";
const string CVN_BIND_DETAIL    = "cvn_detail";
const string CVN_BIND_ACT_LBL   = "cvn_act_lbl";
const string CVN_BIND_ACT_ENA   = "cvn_act_ena";
const string CVN_BIND_NEW_ENA   = "cvn_new_ena";

// Dispatch view binds
const string CVN_BIND_CARGO_LBL = "cvn_cargo_lbl";   // + IntToString(i)
const string CVN_BIND_ROUTE_LBL = "cvn_route_lbl";   // + IntToString(i)
const string CVN_BIND_UNITS_LBL = "cvn_units_lbl";
const string CVN_BIND_GUARD_LBL = "cvn_guard_lbl";
const string CVN_BIND_SUMMARY   = "cvn_summary";
const string CVN_BIND_SEND_ENA  = "cvn_send_ena";

// Event view binds
const string CVN_BIND_EV_TEXT   = "cvn_ev_text";
const string CVN_BIND_EV_TIMER  = "cvn_ev_timer";
const string CVN_BIND_EV_OPT    = "cvn_ev_opt";      // + IntToString(i)

// Buttons
const string CVN_BTN_ROW        = "cvn_btn_row";
const string CVN_BTN_NEW        = "cvn_btn_new";
const string CVN_BTN_ACTION     = "cvn_btn_action";
const string CVN_BTN_CARGO      = "cvn_btn_cargo";   // + IntToString(i)
const string CVN_BTN_ROUTE      = "cvn_btn_route";   // + IntToString(i)
const string CVN_BTN_UNITS_DEC  = "cvn_btn_udec";
const string CVN_BTN_UNITS_INC  = "cvn_btn_uinc";
const string CVN_BTN_GUARD_DEC  = "cvn_btn_gdec";
const string CVN_BTN_GUARD_INC  = "cvn_btn_ginc";
const string CVN_BTN_SEND       = "cvn_btn_send";
const string CVN_BTN_BACK       = "cvn_btn_back";
const string CVN_BTN_OPT        = "cvn_btn_opt";     // + IntToString(i)

// LVARs on PC
const string CVN_LVAR_IDS       = "CVN_ROW_IDS";
const string CVN_LVAR_SEL       = "CVN_SEL_ID";
const string CVN_LVAR_CARGO     = "CVN_D_CARGO";
const string CVN_LVAR_ROUTE     = "CVN_D_ROUTE";
const string CVN_LVAR_UNITS     = "CVN_D_UNITS";
const string CVN_LVAR_GUARDS    = "CVN_D_GUARDS";
const string CVN_LVAR_EVENT_ID  = "CVN_EVENT_ID";

// Rules
const int CVN_MAX_UNITS      = 20;
const int CVN_MAX_GUARDS     = 3;
const int CVN_LEG_COUNT      = 3;
const int CVN_LEG_SECONDS    = 600;
const int CVN_GRACE_SECONDS  = 420;
const int CVN_GUARD_PRICE    = 120;
const int CVN_BASE_SLOTS     = 2;
const int CVN_MAX_RANK       = 5;
const int CVN_LOG_LINES      = 6;

const int CVN_STATE_TRAVEL   = 0;
const int CVN_STATE_ARRIVED  = 1;

const int CVN_CHOICE_FIGHT   = 0;
const int CVN_CHOICE_BRIBE   = 1;
const int CVN_CHOICE_FLEE    = 2;

// Layout
const float CVN_W = 720.0;
const float CVN_H = 520.0;

string CvnCargoName(int n)
{
    switch(n)
    {
        case 0: return "Sól kamienna";
        case 1: return "Łój i woski";
        case 2: return "Srebrna ruda";
        case 3: return "Relikwie klasztorne";
    }
    return "?";
}

int CvnCargoPrice(int n)
{
    switch(n)
    {
        case 0: return 20;
        case 1: return 35;
        case 2: return 80;
        case 3: return 150;
    }
    return 0;
}

string CvnRouteName(int n)
{
    switch(n)
    {
        case 0: return "Trakt Cesarski";
        case 1: return "Szlak Bagienny";
        case 2: return "Przełęcz Kości";
    }
    return "?";
}

int CvnRouteRisk(int n)
{
    switch(n)
    {
        case 0: return 20;
        case 1: return 40;
        case 2: return 65;
    }
    return 50;
}

// Percent of invested cargo value paid out at the destination before demand and losses
int CvnRouteMult(int n)
{
    switch(n)
    {
        case 0: return 125;
        case 1: return 165;
        case 2: return 240;
    }
    return 100;
}

string CvnEventName(int n)
{
    switch(n)
    {
        case 0: return "Zbóje na gościńcu";
        case 1: return "Wilcza wataha";
        case 2: return "Poborcy barona";
        case 3: return "Mgła znad cmentarzyska";
    }
    return "?";
}

string CvnEventText(int n)
{
    switch(n)
    {
        case 0: return "Z rowów przy drodze wyłaniają się zakapturzone postacie. Ktoś już przeciął popręgi pierwszego wozu, a łucznicy mierzą w woźniców.";
        case 1: return "Koła milkną w błocie. Z mroku błyskają ślepia, a woły zaczynają się szarpać w jarzmach. Wataha idzie za wozami od zmierzchu.";
        case 2: return "Szlaban z kłód i pięciu zbrojnych w barwach pana na zamku. „Cło za przejazd — a jeśli wolicie, rewizja do ostatniego worka.”";
        case 3: return "Mgła płynie z cmentarzyska, gęsta jak mleko. W niej coś szura i jęczy, a lampy na wozach gasną jedna po drugiej.";
    }
    return "";
}

int CvnEventFightMod(int n)
{
    switch(n)
    {
        case 0: return 10;
        case 1: return 5;
        case 2: return -15;
        case 3: return -10;
    }
    return 0;
}

int CvnEventBribeChance(int n)
{
    switch(n)
    {
        case 0: return 70;
        case 1: return 25;
        case 2: return 95;
        case 3: return 15;
    }
    return 0;
}

int CvnEventFleeLoss(int n)
{
    switch(n)
    {
        case 0: return 15;
        case 1: return 25;
        case 2: return 10;
        case 3: return 20;
    }
    return 20;
}

string CvnBribeLabel(int n)
{
    switch(n)
    {
        case 0: return "Opłać zbójów";
        case 1: return "Rzuć mięso wilkom";
        case 2: return "Zapłać cło";
        case 3: return "Złóż ofiarę zmarłym";
    }
    return "Przekup";
}

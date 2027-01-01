#include "lib_nui"

const string RUM_WINDOW       = "RUM_WINDOW";
const string RUM_EV_SCRIPT    = "lib_rum_ev";
const string RUM_WIN_GEOM     = "rum_win_geom";
const string RUM_DB           = "rumor_mill";

// Header binds
const string RUM_BIND_TITLE       = "rum_title";
const string RUM_BIND_STANDING    = "rum_standing";
const string RUM_BIND_GOLD        = "rum_gold";

// Offer list binds
const string RUM_BIND_OFF_TEXT    = "rum_off_text";
const string RUM_BIND_OFF_PRICE   = "rum_off_price";
const string RUM_BIND_OFF_COLOR   = "rum_off_color";
const string RUM_BIND_OFF_ENC     = "rum_off_enc";
const string RUM_BIND_OFF_COUNT   = "rum_rowcount_offers";

// Folder (ledger) list binds
const string RUM_BIND_LED_TEXT    = "rum_led_text";
const string RUM_BIND_LED_STATE   = "rum_led_state";
const string RUM_BIND_LED_COLOR   = "rum_led_color";
const string RUM_BIND_LED_ENC     = "rum_led_enc";
const string RUM_BIND_LED_COUNT   = "rum_rowcount_ledger";

// Detail pane and buttons
const string RUM_BIND_DETAIL      = "rum_detail";
const string RUM_BIND_BUY_ENA     = "rum_buy_ena";
const string RUM_BIND_BUY_LBL     = "rum_buy_lbl";
const string RUM_BIND_REPORT_ENA  = "rum_report_ena";
const string RUM_BIND_REPORT_LBL  = "rum_report_lbl";

const string RUM_BTN_OFFER_ROW    = "rum_btn_offer_row";
const string RUM_BTN_LEDGER_ROW   = "rum_btn_ledger_row";
const string RUM_BTN_BUY          = "rum_btn_buy";
const string RUM_BTN_REPORT       = "rum_btn_report";
const string RUM_BTN_CLOSE        = "rum_btn_close";

// LVARs on PC
const string RUM_LVAR_SEL_OFFER   = "RUM_SEL_OFFER";
const string RUM_LVAR_SEL_LEDGER  = "RUM_SEL_LEDGER";
const string RUM_LVAR_OFFERS      = "RUM_OFFERS_JSON";
const string RUM_LVAR_LEDGER      = "RUM_LEDGER_JSON";

// LVAR on area: set to 1 to keep the area out of the rumor pool
const string RUM_LVAR_NO_AREA     = "RUM_NO_AREA";

// Ledger states
const int RUM_STATE_HELD          = 0;
const int RUM_STATE_CONFIRMED     = 1;
const int RUM_STATE_REFUTED       = 2;
const int RUM_STATE_REPORTED      = 3;
const int RUM_STATE_FADED         = 4;

// Rumor kinds
const int RUM_KIND_TALE           = 0;
const int RUM_KIND_DEATH          = 1;

// Tuning
const int   RUM_MAX_OFFERS        = 8;
const int   RUM_MAX_OPEN          = 12;
const int   RUM_MAX_HELD          = 5;
const int   RUM_TTL_HOURS         = 48;
const float RUM_TICK_SECONDS      = 1200.0;
const int   RUM_REWARD_PCT        = 180;
const int   RUM_REFUND_PCT        = 60;
const int   RUM_REPORT_BONUS_PCT  = 25;
const int   RUM_LIST_TEXT_MAX     = 46;

// Layout
const float RUM_W                 = 800.0;
const float RUM_H                 = 580.0;

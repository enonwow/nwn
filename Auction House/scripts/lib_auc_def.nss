#include "lib_nui"
#include "sql_auc"

void AucOpenWindow(object oPC);
void SwapToBrowse(object oPC, int nToken);
void SwapToMyListings(object oPC, int nToken);
void SwapToMyBids(object oPC, int nToken);
void SwapToCompose(object oPC, int nToken);
void FeedBrowseList(object oPC, int nToken);
void FeedDetail(object oPC, int nToken, int nListingId);
void FeedMyListings(object oPC, int nToken);
void FeedMyBids(object oPC, int nToken);
void AucDeliverOutbox(object oPC);
void ClearDetailPanel(object oPC, int nToken);
void AucUpdateDurLabel(object oPC, int nToken);
void AucOnPlayerTarget(object oPC);

// ----------------------------------------------------------------
// Window / group IDs
// ----------------------------------------------------------------

const string AUC_WINDOW      = "AUC_WINDOW";
const string AUC_EV_SCRIPT   = "lib_auc_ev";
const string AUC_GRP_MAIN    = "AUC_GRP_MAIN";
const string AUC_WIN_GEOM    = "auc_win_geom";

// ----------------------------------------------------------------
// Browse view binds
// ----------------------------------------------------------------

const string AUC_BRW_NAMES      = "auc_brw_names";
const string AUC_BRW_SELLERS    = "auc_brw_sellers";
const string AUC_BRW_PRICES     = "auc_brw_prices";
const string AUC_BRW_TIMES      = "auc_brw_times";
const string AUC_BRW_ICONS      = "auc_brw_icons";
const string AUC_BRW_ENC        = "auc_brw_enc";
const string AUC_BRW_COUNT      = "auc_brw_count";

// Detail panel binds (shown in browse view, right column)
const string AUC_DET_ICON       = "auc_det_icon";
const string AUC_DET_NAME       = "auc_det_name";
const string AUC_DET_SELLER     = "auc_det_seller";
const string AUC_DET_BID        = "auc_det_bid";
const string AUC_DET_TIME       = "auc_det_time";
const string AUC_DET_BUYOUT_LBL = "auc_det_buyout_lbl";
const string AUC_DET_BUYOUT_ENA = "auc_det_buyout_ena";
const string AUC_DET_BID_ENA    = "auc_det_bid_ena";
const string AUC_DET_BID_TXT    = "auc_det_bid_txt";
const string AUC_DET_MINE_VIS   = "auc_det_mine_vis";

// ----------------------------------------------------------------
// My Listings view binds
// ----------------------------------------------------------------

const string AUC_LST_NAMES      = "auc_lst_names";
const string AUC_LST_PRICES     = "auc_lst_prices";
const string AUC_LST_BIDS       = "auc_lst_bids";
const string AUC_LST_TIMES      = "auc_lst_times";
const string AUC_LST_ENC        = "auc_lst_enc";
const string AUC_LST_COUNT      = "auc_lst_count";
const string AUC_LST_CANCEL_ENA = "auc_lst_cancel_ena";
const string AUC_LST_CANCEL_LBL = "auc_lst_cancel_lbl";

// ----------------------------------------------------------------
// My Bids view binds
// ----------------------------------------------------------------

const string AUC_BID_NAMES      = "auc_bid_names";
const string AUC_BID_SELLERS    = "auc_bid_sellers";
const string AUC_BID_PRICES     = "auc_bid_prices";
const string AUC_BID_TIMES      = "auc_bid_times";
const string AUC_BID_ENC        = "auc_bid_enc";
const string AUC_BID_COUNT      = "auc_bid_count";
const string AUC_BID_STATUS     = "auc_bid_status";

// ----------------------------------------------------------------
// Compose view binds
// ----------------------------------------------------------------

const string AUC_CMP_ITEM_NAME  = "auc_cmp_item_name";
const string AUC_CMP_START_TXT  = "auc_cmp_start_txt";
const string AUC_CMP_BUYOUT_TXT = "auc_cmp_buyout_txt";
const string AUC_CMP_DUR_LBL    = "auc_cmp_dur_lbl";
const string AUC_CMP_LIST_ENA   = "auc_cmp_list_ena";

// ----------------------------------------------------------------
// Buttons
// ----------------------------------------------------------------

const string AUC_BTN_CLOSE        = "auc_btn_close";
const string AUC_BTN_BROWSE       = "auc_btn_tab_browse";
const string AUC_BTN_MY_LISTINGS  = "auc_btn_tab_lst";
const string AUC_BTN_MY_BIDS      = "auc_btn_tab_bids";
const string AUC_BTN_LIST_ITEM    = "auc_btn_list";
const string AUC_BTN_BROWSE_ROW   = "auc_btn_brw_row";
const string AUC_BTN_LST_ROW      = "auc_btn_lst_row";
const string AUC_BTN_BID_ROW      = "auc_btn_bid_row";
const string AUC_BTN_PLACE_BID    = "auc_btn_bid";
const string AUC_BTN_BUYOUT       = "auc_btn_buyout";
const string AUC_BTN_CANCEL_LST   = "auc_btn_cancel_lst";
const string AUC_BTN_DUR_1        = "auc_btn_dur1";
const string AUC_BTN_DUR_3        = "auc_btn_dur3";
const string AUC_BTN_DUR_7        = "auc_btn_dur7";
const string AUC_BTN_CMP_LIST     = "auc_btn_cmp_list";
const string AUC_BTN_CMP_CANCEL   = "auc_btn_cmp_cancel";

// ----------------------------------------------------------------
// LVARs on PC
// ----------------------------------------------------------------

const string AUC_LVAR_SEL_ID      = "AUC_SEL_ID";
const string AUC_LVAR_SEL_NOBIDS  = "AUC_SEL_NOBIDS";
const string AUC_LVAR_SEL_MINE    = "AUC_SEL_MINE";
const string AUC_LVAR_CMP_ITEM    = "AUC_CMP_ITEM_JSON";
const string AUC_LVAR_CMP_NAME    = "AUC_CMP_ITEM_NAME";
const string AUC_LVAR_CMP_ICON    = "AUC_CMP_ITEM_ICON";
const string AUC_LVAR_CMP_DUR     = "AUC_CMP_DUR";
const string AUC_LVAR_LST_SEL_ID  = "AUC_LST_SEL_ID";
const string AUC_LVAR_VIEW        = "AUC_VIEW";

// ----------------------------------------------------------------
// Limits & Layout
// ----------------------------------------------------------------

const int   AUC_MAX_LISTINGS   = 5;
const int   AUC_FEE_PERCENT    = 5;    // seller fee on successful sale
const float AUC_W              = 860.0;
const float AUC_H              = 560.0;

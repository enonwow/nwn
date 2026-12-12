// ================================================================
// lib_psych_def.nss  —  Psychometria: stałe, ID bindów, ID okien
// ================================================================

#include "sql_psych"

void PsychOpen(object oPC);
void FeedVisionPanel(object oPC, int nToken);
void FeedJournalPanel(object oPC, int nToken);
void FeedInsightPanel(object oPC, int nToken);
void PsychStartRead(object oPC, int nReadType);

// ------------------------------------------------------------
// Okna
// ------------------------------------------------------------

const string PSYCH_WIN_MAIN     = "PSYCH_WIN_MAIN";
const string PSYCH_EV_SCRIPT    = "lib_psych_ev";
const string PSYCH_WIN_GEOM     = "psych_win_geom";

// ------------------------------------------------------------
// Zakładki (tabs)
// ------------------------------------------------------------

const int PSYCH_TAB_VISION      = 0;
const int PSYCH_TAB_JOURNAL     = 1;
const int PSYCH_TAB_INSIGHT     = 2;

const string PSYCH_LVAR_TAB     = "PSYCH_TAB";     // aktywna zakładka

// ------------------------------------------------------------
// Bindy — górny pasek / zakładki
// ------------------------------------------------------------

const string PSYCH_BIND_TAB_ENC = "psych_tab_enc"; // JsonArray bool[3]

// ------------------------------------------------------------
// Bindy — panel wizji
// ------------------------------------------------------------

const string PSYCH_BIND_VIS_TITLE   = "psych_vis_title";
const string PSYCH_BIND_VIS_PHASE   = "psych_vis_phase";   // "Faza 1 / 3"
const string PSYCH_BIND_VIS_TEXT    = "psych_vis_text";
const string PSYCH_BIND_VIS_ROLL    = "psych_vis_roll";    // "Rzut: 18 (Dobra jakość)"
const string PSYCH_BIND_VIS_NEXT_ENA= "psych_vis_nextena";
const string PSYCH_BIND_VIS_READ_ENA= "psych_vis_readena"; // przycisk „Odczytaj"
const string PSYCH_BIND_VIS_READ_LBL= "psych_vis_readlbl"; // etykieta przycisku odczytu

// ------------------------------------------------------------
// Bindy — panel dziennika
// ------------------------------------------------------------

const string PSYCH_BIND_JRN_SUBJ    = "psych_jrn_subj";
const string PSYCH_BIND_JRN_DATE    = "psych_jrn_date";
const string PSYCH_BIND_JRN_ENC     = "psych_jrn_enc";
const string PSYCH_BIND_JRN_BODY    = "psych_jrn_body";

// ------------------------------------------------------------
// Bindy — panel wglądu
// ------------------------------------------------------------

const string PSYCH_BIND_INS_CURRENT = "psych_ins_cur";
const string PSYCH_BIND_INS_MAX     = "psych_ins_max";
const string PSYCH_BIND_INS_BAR     = "psych_ins_bar";   // 0.0–1.0
const string PSYCH_BIND_INS_STATUS  = "psych_ins_status";
const string PSYCH_BIND_INS_MED_ENA = "psych_ins_medena";
const string PSYCH_BIND_INS_MED_TIP = "psych_ins_medtip";

// ------------------------------------------------------------
// Przyciski
// ------------------------------------------------------------

const string PSYCH_BTN_CLOSE        = "psych_btn_close";
const string PSYCH_BTN_TAB_VISION   = "psych_btn_tabvis";
const string PSYCH_BTN_TAB_JOURNAL  = "psych_btn_tabjrn";
const string PSYCH_BTN_TAB_INSIGHT  = "psych_btn_tabins";
const string PSYCH_BTN_NEXT_PHASE   = "psych_btn_next";
const string PSYCH_BTN_READ_ITEM    = "psych_btn_readitem";
const string PSYCH_BTN_READ_CREATURE= "psych_btn_readcr";
const string PSYCH_BTN_READ_AREA    = "psych_btn_readarea";
const string PSYCH_BTN_MEDITATE     = "psych_btn_med";
const string PSYCH_BTN_JRN_ROW      = "psych_btn_jrnrow";

// Named group ID for tab content swapping via NuiSetGroupLayout
const string PSYCH_GRP_CONTENT      = "psych_grp_content";

// ------------------------------------------------------------
// LVARy na postaci
// ------------------------------------------------------------

const string PSYCH_LVAR_VIS_PHASES  = "PSYCH_VIS_PHASES";  // JsonArray of strings
const string PSYCH_LVAR_VIS_IDX     = "PSYCH_VIS_IDX";     // current phase index
const string PSYCH_LVAR_VIS_ROLL    = "PSYCH_VIS_ROLL";    // last insight roll
const string PSYCH_LVAR_VIS_TITLE   = "PSYCH_VIS_TITLE";   // name of object/area
const string PSYCH_LVAR_READ_TYPE   = "PSYCH_READ_TYPE";   // 1=item 2=creature 3=area
const string PSYCH_LVAR_JRN_IDX     = "PSYCH_JRN_IDX";     // selected journal row
const string PSYCH_LVAR_MED_TIMER   = "PSYCH_MED_TIMER";   // last meditation timestamp

// LocalString na przedmiocie (DM-authored narration)
const string PSYCH_ITEM_LVAR_NOTE   = "PSYCH_NOTE";        // tekst wizji ustawiony przez DM w toolsecie

// ------------------------------------------------------------
// Parametry mechaniczne
// ------------------------------------------------------------

const int PSYCH_CHARGE_MAX          = 5;
const int PSYCH_CHARGE_REGEN_REST   = 2;   // ładunki oddawane po reszcie
const int PSYCH_MED_COOLDOWN        = 300; // sekund między medytacjami (5 min)
const int PSYCH_MED_COST_HP         = 5;   // HP kosztu medytacji (skupienie przez ból)
const int PSYCH_JOURNAL_MAX         = 30;  // max wpisów w dzienniku

// Typy odczytu
const int PSYCH_READ_ITEM           = 1;
const int PSYCH_READ_CREATURE       = 2;
const int PSYCH_READ_AREA           = 3;

// Jakość wizji na podstawie rzutu
const int PSYCH_QUALITY_POOR        = 0;   // fragmenty
const int PSYCH_QUALITY_GOOD        = 1;   // pełna scena
const int PSYCH_QUALITY_SUPERIOR    = 2;   // scena + sekret

// Próg rzutu (d20 + modyfikatory)
const int PSYCH_ROLL_GOOD_MIN       = 12;
const int PSYCH_ROLL_SUPERIOR_MIN   = 18;

// ------------------------------------------------------------
// Layout
// ------------------------------------------------------------

const float PSYCH_W                 = 560.0;
const float PSYCH_H                 = 480.0;
const float PSYCH_TAB_H             = 32.0;
const float PSYCH_BTN_H             = 30.0;
const float PSYCH_ROW_H             = 26.0;

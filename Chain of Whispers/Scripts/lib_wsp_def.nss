// ----------------------------------------------------------------
// Chain of Whispers - constants, bind IDs, button IDs
// ----------------------------------------------------------------

const string WSP_WINDOW          = "WSP_WINDOW";
const string WSP_EV_SCRIPT       = "lib_wsp_ev";
const string WSP_WIN_GEOM        = "wsp_win_geom";
const string WSP_WIN_RELEASE     = "WSP_WIN_REL";
const string WSP_WIN_BIND_POPUP  = "WSP_WIN_BIND";

// ----------------------------------------------------------------
// NUI bind names
// ----------------------------------------------------------------

const string WSP_BIND_TITLE        = "wsp_title";
const string WSP_BIND_ROW_NAME     = "wsp_row_name";
const string WSP_BIND_ROW_TYPE     = "wsp_row_type";
const string WSP_BIND_ROW_CHARGE   = "wsp_row_charge";
const string WSP_BIND_ROW_ENC      = "wsp_row_enc";
const string WSP_BIND_ROW_COLOR    = "wsp_row_color";
const string WSP_BIND_DETAIL_NAME  = "wsp_det_name";
const string WSP_BIND_DETAIL_LORE  = "wsp_det_lore";
const string WSP_BIND_DETAIL_EFF   = "wsp_det_eff";
const string WSP_BIND_BTN_QUERY_EN = "wsp_btn_qen";
const string WSP_BIND_BTN_BIND_EN  = "wsp_btn_ben";
const string WSP_BIND_BTN_FREE_EN  = "wsp_btn_fen";
const string WSP_BIND_HAUNT_LBL    = "wsp_haunt_lbl";
const string WSP_BIND_HAUNT_COLOR  = "wsp_haunt_col";
const string WSP_BIND_ROWCOUNT     = "wsp_rowcount";

// Bind item popup
const string WSP_BIND_BIND_TIP     = "wsp_bind_tip";

// ----------------------------------------------------------------
// NUI button IDs
// ----------------------------------------------------------------

const string WSP_BTN_CLOSE    = "wsp_btn_close";
const string WSP_BTN_ROW      = "wsp_btn_row";
const string WSP_BTN_QUERY    = "wsp_btn_query";
const string WSP_BTN_BIND_ITM = "wsp_btn_binditem";
const string WSP_BTN_FREE     = "wsp_btn_free";
const string WSP_BTN_FREE_OK  = "wsp_btn_free_ok";
const string WSP_BTN_FREE_NO  = "wsp_btn_free_no";

// ----------------------------------------------------------------
// Local variable names on PC
// ----------------------------------------------------------------

const string WSP_LVAR_SEL_IDX     = "WSP_SEL_IDX";
const string WSP_LVAR_SPIRITS     = "WSP_SPIRITS";     // JsonArray on PC
const string WSP_LVAR_TARGETING   = "WSP_TARGETING";   // 1 while in target mode

// ----------------------------------------------------------------
// Spirit types (index into WSP_SPIRIT_TYPES)
// ----------------------------------------------------------------

const int WSP_TYPE_WARRIOR   = 0;
const int WSP_TYPE_MAGE      = 1;
const int WSP_TYPE_ROGUE     = 2;
const int WSP_TYPE_PRIEST    = 3;
const int WSP_TYPE_BEAST     = 4;
const int WSP_TYPE_DAMNED    = 5;
const int WSP_TYPES_TOTAL    = 6;

// ----------------------------------------------------------------
// Gameplay limits
// ----------------------------------------------------------------

const int WSP_MAX_SPIRITS     = 7;    // cabinet capacity
const int WSP_HAUNT_THRESHOLD = 4;    // spirits >= this begin haunting
const int WSP_QUERY_COST_HP   = 5;    // HP paid to interrogate
const int WSP_BIND_HOURS      = 4;    // enchant duration (in-game hours)
const int WSP_FREE_XP         = 50;   // XP gained per released spirit

// ----------------------------------------------------------------
// Layout
// ----------------------------------------------------------------

const float WSP_W  = 720.0;
const float WSP_H  = 520.0;

// ----------------------------------------------------------------
// Spirit type display helpers (called with the int type constant)
// ----------------------------------------------------------------

string WspTypeName(int nType)
{
    if(nType == WSP_TYPE_WARRIOR) return "Duch Wojownika";
    if(nType == WSP_TYPE_MAGE)    return "Duch Maga";
    if(nType == WSP_TYPE_ROGUE)   return "Duch Skrytobójcy";
    if(nType == WSP_TYPE_PRIEST)  return "Duch Kapłana";
    if(nType == WSP_TYPE_BEAST)   return "Duch Zwierza";
    if(nType == WSP_TYPE_DAMNED)  return "Duch Przeklętego";
    return "Nieznany Duch";
}

string WspTypeEffect(int nType)
{
    if(nType == WSP_TYPE_WARRIOR) return "Pakt siły: +2 STR przez " + IntToString(WSP_BIND_HOURS) + " godz.";
    if(nType == WSP_TYPE_MAGE)    return "Pakt erudycji: +2 INT przez " + IntToString(WSP_BIND_HOURS) + " godz.";
    if(nType == WSP_TYPE_ROGUE)   return "Pakt cienia: +2 DEX przez " + IntToString(WSP_BIND_HOURS) + " godz.";
    if(nType == WSP_TYPE_PRIEST)  return "Pakt wiary: +2 WIS przez " + IntToString(WSP_BIND_HOURS) + " godz.";
    if(nType == WSP_TYPE_BEAST)   return "Pakt bestii: +2 CON przez " + IntToString(WSP_BIND_HOURS) + " godz.";
    if(nType == WSP_TYPE_DAMNED)  return "Pakt potępionych: odporność na strach przez " + IntToString(WSP_BIND_HOURS) + " godz.";
    return "Nieznany efekt";
}

string WspTypeLoreEntry(int nType, string sName)
{
    string sBase = "\"" + sName + "\" — ";
    if(nType == WSP_TYPE_WARRIOR) return sBase + "Duch wciąż ściska niewidzialne ostrze. Pamięć mięśni nie zna śmierci.";
    if(nType == WSP_TYPE_MAGE)    return sBase + "Widzisz oczami ducha sekwencje zaklęć, których nigdy nie zapamiętasz — zbyt szybkie, zbyt obce.";
    if(nType == WSP_TYPE_ROGUE)   return sBase + "Mówi cicho, nawet teraz. Szeptem opisuje ścieżki, które zna na pamięć, choć czas je dawno zatarł.";
    if(nType == WSP_TYPE_PRIEST)  return sBase + "Modlitwa wciąż drga na wargach, lecz żaden bóg nie odpowiada. Wiara bez słuchacza jest tylko echem.";
    if(nType == WSP_TYPE_BEAST)   return sBase + "Więcej instynktu niż świadomości. Warczy na wspomnienia, których nie rozumie.";
    if(nType == WSP_TYPE_DAMNED)  return sBase + "Coś ciągnie ten duch w dół, ku miejscom, których nie chcesz znać. Nie pyta o litość.";
    return sBase + "Milczy.";
}

// lib_dmt_def.nss — constants, forward declarations, small helpers

#include "lib_nui"
#include "sql_dmt"

// Forward declarations
void CreateDmtWindow(object oPC);
void DmtSwapToListView(object oPC, int nToken);
void DmtSwapToDetailView(object oPC, int nToken, int nId);
void DmtFeedList(object oPC, int nToken);
void DmtFeedDetail(object oPC, int nToken, int nId);
void DmtCreateSeekPopup(object oPC);
void DmtFeedSeekResults(object oPC, int nToken, json jResults);

// ----------------------------------------------------------------
// Window / event IDs
// ----------------------------------------------------------------

const string DMT_WINDOW         = "DMT_WINDOW";
const string DMT_EV_SCRIPT      = "lib_dmt_ev";
const string DMT_GRP_SWAP       = "DMT_GRP_SWAP";
const string DMT_WIN_GEOM       = "dmt_win_geom";
const string DMT_WIN_SEEK       = "DMT_WIN_SEEK";

// ----------------------------------------------------------------
// List view binds
// ----------------------------------------------------------------

const string DMT_BIND_TITLE        = "dmt_title";
const string DMT_BIND_ROW_NAME     = "dmt_row_name";
const string DMT_BIND_ROW_KILLER   = "dmt_row_killer";
const string DMT_BIND_ROW_AREA     = "dmt_row_area";
const string DMT_BIND_ROW_DATE     = "dmt_row_date";
const string DMT_BIND_ROW_TYPE_LBL = "dmt_row_typelbl";
const string DMT_BIND_ROW_ENC      = "dmt_row_enc";
const string DMT_BIND_ROW_COLOR    = "dmt_row_color";
const string DMT_BIND_ROW_TYPE_COL = "dmt_row_typecol";
const string DMT_BIND_PAGE_LBL     = "dmt_page_lbl";
const string DMT_BIND_PREV_ENA     = "dmt_prev_ena";
const string DMT_BIND_NEXT_ENA     = "dmt_next_ena";

// ----------------------------------------------------------------
// Detail view binds
// ----------------------------------------------------------------

const string DMT_BIND_DET_HDR      = "dmt_det_hdr";
const string DMT_BIND_DET_BODY     = "dmt_det_body";
const string DMT_BIND_TRANS_ENA    = "dmt_trans_ena";

// ----------------------------------------------------------------
// Seek popup binds
// ----------------------------------------------------------------

const string DMT_BIND_SEEK_TXT     = "dmt_seek_txt";
const string DMT_BIND_SEEK_NAME    = "dmt_seek_res_name";
const string DMT_BIND_SEEK_ENC     = "dmt_seek_res_enc";

// ----------------------------------------------------------------
// Buttons
// ----------------------------------------------------------------

const string DMT_BTN_CLOSE         = "dmt_btn_close";
const string DMT_BTN_SEEK          = "dmt_btn_seek";
const string DMT_BTN_ROW           = "dmt_btn_row";
const string DMT_BTN_BACK          = "dmt_btn_back";
const string DMT_BTN_TRANSCRIBE    = "dmt_btn_transcribe";
const string DMT_BTN_NEXT          = "dmt_btn_next";
const string DMT_BTN_PREV          = "dmt_btn_prev";
const string DMT_BTN_SEARCH_GO     = "dmt_btn_searchgo";
const string DMT_BTN_SEEK_ROW      = "dmt_btn_seek_row";

// ----------------------------------------------------------------
// Local vars on PC
// ----------------------------------------------------------------

const string DMT_LVAR_SEL_ID       = "DMT_SEL_ID";
const string DMT_LVAR_PAGE         = "DMT_PAGE";
const string DMT_LVAR_SEEK_RES     = "DMT_SEEK_RES";

// ----------------------------------------------------------------
// Layout constants
// ----------------------------------------------------------------

const float  DMT_W                 = 820.0;
const float  DMT_H                 = 560.0;
const int    DMT_PAGE_SIZE         = 50;
const int    DMT_MAX_RECORDS       = 500;

// ----------------------------------------------------------------
// Death type constants
// ----------------------------------------------------------------

const int    DMT_DEATH_UNKNOWN     = 0;
const int    DMT_DEATH_PC_KILL     = 1;
const int    DMT_DEATH_SPELL       = 2;
const int    DMT_DEATH_TRAP        = 3;
const int    DMT_DEATH_NATURAL     = 4;

// ----------------------------------------------------------------
// Small helpers
// ----------------------------------------------------------------

string DmtFormatDate(int nDay, int nMonth, int nYear, int nHour)
{
    string sD = nDay   < 10 ? "0" + IntToString(nDay)   : IntToString(nDay);
    string sM = nMonth < 10 ? "0" + IntToString(nMonth) : IntToString(nMonth);
    string sH = nHour  < 10 ? "0" + IntToString(nHour)  : IntToString(nHour);
    return sD + "." + sM + "." + IntToString(nYear) + " " + sH + ":00";
}

string DmtDeathTypeLabel(int nType)
{
    switch(nType)
    {
        case DMT_DEATH_PC_KILL: return "PvP";
        case DMT_DEATH_SPELL:   return "Czar";
        case DMT_DEATH_TRAP:    return "Pul.";
        case DMT_DEATH_NATURAL: return "Bestia";
        default:                return "?";
    }
}

json DmtDeathTypeColor(int nType)
{
    switch(nType)
    {
        case DMT_DEATH_PC_KILL: return NuiColor(220,  70,  70);
        case DMT_DEATH_SPELL:   return NuiColor(130,  70, 200);
        case DMT_DEATH_TRAP:    return NuiColor(210, 150,  40);
        case DMT_DEATH_NATURAL: return NuiColor( 70, 160,  70);
        default:                return NuiColor(130, 130, 130);
    }
}

// Generates atmospheric testimony flavor text based on death circumstances.
// nSeed is derived from victim CR so each creature gets a consistent variation.
string DmtGenerateFlavor(int nType, string sName, string sKiller, float fCR, string sWeapon)
{
    int nSeed = FloatToInt(fCR * 100.0) + GetStringLength(sName);

    if(nType == DMT_DEATH_PC_KILL)
    {
        switch(nSeed % 6)
        {
            case 0:
                return "Ostatni oddech " + sName + " byl westchnieniem — nie z bolu, lecz z ulgi, ze to juz koniec. Teraz ciemnosc.";
            case 1:
                return "Oczy " + sName + " szukaly twarzy, ktora to uczynila. Znalazly tylko mrok i krew na ziemi.";
            case 2:
                return "»" + sKiller + "...« — wiecej nie powiedziano. Krew wypelnila reszte zdania. Ziemia przyjela je w milczeniu.";
            case 3:
                return "W ostatniej chwili " + sName + " pragnol zemsty. Lecz pragnienia martwych sa jak dym — unosa sie i nikna.";
            case 4:
                return sName + " wiedzial, ze ten cios byl ostatni. Cialo zdradzielo go w chwili, gdy najbardziej potrzebowal woli.";
            default:
                return "»Pamietaj moje imie« — szeptaly usta " + sName + ". Lecz kto slucha martwych, skoro zywi maja wlasne klopoty?";
        }
    }

    if(nType == DMT_DEATH_SPELL)
    {
        switch(nSeed % 5)
        {
            case 0:
                return "Magia nie pyta o zgode. " + sName + " splonal — albo zamarzl — zanim zdazyl prosic o litosc.";
            case 1:
                return "Cialo " + sName + " trzeslo sie, nim upadlo. Zakleecie trwalo dluzej niz on sam.";
            case 2:
                return "Ostatnia mysla " + sName + " bylo zdziwienie: nie wiedzial, ze slowo moze tak skutecznie zabijac.";
            case 3:
                return "Moc przyszla bez ostrzezenia. " + sName + " nie zdazyl sie bac — to jedyne, za co mogl byc wdzieczny.";
            default:
                return "»Bogowie mi swiadkami...« Lecz gdy czar dosiegnal " + sName + ", bogowie patrzyli gdzie indziej.";
        }
    }

    if(nType == DMT_DEATH_TRAP)
    {
        switch(nSeed % 4)
        {
            case 0:
                return sName + " ufal podlodze. Pulapka jest cierplwsza niz kazdy lowca. Czekala lat. I sie doczekal.";
            case 1:
                return "Dzwiek sprezyny. Potem cisza. Potem nieobecnosc " + sName + " — jakby nigdy tu nie bylo.";
            case 2:
                return "»Widzialem takie juz wczesniej...« — ostatnie slowa " + sName + ". Tym razem nie zobaczyl dosc.";
            default:
                return "Zelazo ukryte w kamieniu czekalo od lat. " + sName + " dal mu w koncu powod, by przemowic.";
        }
    }

    // DMT_DEATH_NATURAL or DMT_DEATH_UNKNOWN
    switch(nSeed % 5)
    {
        case 0:
            return sName + " walczyl. W koncu przestal. Tak bywa z tymi, ktorzy schodza w mrok bez pochodni.";
        case 1:
            return "Bestia nie zna imion ofiar. Pamieta tylko cieplo i krew. " + sName + " dal jej jedno i drugie.";
        case 2:
            return "Ciemnosc na krawedzi swiadomosci. Potem nic. Tak opisalby " + sName + " swoj koniec — gdyby mogl.";
        case 3:
            return "Cos wiekszego niz " + sName + ". Cos glodniejszego. I to wystarczylo, by wszystko sie skonczylo.";
        default:
            return "»Nie powinienem byl...« — mysl urwala sie w polowie. " + sName + " zabral ja ze soba w ciemnosc.";
    }
}

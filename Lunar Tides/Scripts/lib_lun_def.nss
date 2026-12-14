// lib_lun_def.nss — Lunar Tides: constants, phase metadata, NUI identifiers

#include "lib_nui"
#include "sql_lun"

// ----------------------------------------------------------------
// Moon phases  (8 phases over a 28-day cycle)
// ----------------------------------------------------------------
// Phase is derived from moon_day: phase = (moon_day - 1) / 3
// but Full Moon is special: exactly day 14-15, and New Moon is day 1.
//
//   Phase 0  — Nów              days  1
//   Phase 1  — Sierp wschodni   days  2–6
//   Phase 2  — Pierwsza kwadra  days  7–8
//   Phase 3  — Wypukły wschodni days  9–13
//   Phase 4  — Pełnia           days 14–15
//   Phase 5  — Wypukły zachodni days 16–20
//   Phase 6  — Ostatnia kwadra  days 21–22
//   Phase 7  — Sierp zachodni   days 23–28

const int LUN_PHASE_NEW          = 0;
const int LUN_PHASE_WAXCRESCENT  = 1;
const int LUN_PHASE_FIRSTQUARTER = 2;
const int LUN_PHASE_WAXGIBBOUS   = 3;
const int LUN_PHASE_FULL         = 4;
const int LUN_PHASE_WANGIBBOUS   = 5;
const int LUN_PHASE_LASTQUARTER  = 6;
const int LUN_PHASE_WANCRESCENT  = 7;
const int LUN_PHASE_COUNT        = 8;

// Real-time hours per one moon day (tune per server)
const float LUN_HOURS_PER_DAY = 1.0;

// Campaign variable — phase visible to other systems
const string LUN_CVAR_PHASE = "LUN_CURRENT_PHASE";

// ----------------------------------------------------------------
// NUI identifiers
// ----------------------------------------------------------------

const string LUN_WINDOW         = "LUN_ALMANAC";
const string LUN_EV_SCRIPT      = "lib_lun_ev";

const string LUN_GRP_CONTENT    = "lun_grp_content";

// Tab buttons
const string LUN_BTN_TAB_NOW    = "lun_btn_tab_now";
const string LUN_BTN_TAB_CAL    = "lun_btn_tab_cal";
const string LUN_BTN_CLOSE      = "lun_btn_close";

// Current-phase view binds
const string LUN_BIND_PHASE_ICON = "lun_phase_icon";
const string LUN_BIND_PHASE_NAME = "lun_phase_name";
const string LUN_BIND_PHASE_DAY  = "lun_phase_day";
const string LUN_BIND_PHASE_DESC = "lun_phase_desc";
const string LUN_BIND_EFFECT_HDR = "lun_eff_hdr";
const string LUN_BIND_EFFECT_TXT = "lun_eff_txt";
const string LUN_BIND_NEXT_FULL  = "lun_next_full";
const string LUN_BIND_NEXT_NEW   = "lun_next_new";

// Calendar view binds
const string LUN_BIND_CAL_DAY    = "lun_cal_day";
const string LUN_BIND_CAL_ICON   = "lun_cal_icon";
const string LUN_BIND_CAL_COLOR  = "lun_cal_color";
const string LUN_BIND_CAL_ENC    = "lun_cal_enc";

// Window geometry
const string LUN_WIN_GEOM        = "lun_win_geom";
const float  LUN_W               = 580.0;
const float  LUN_H               = 480.0;

// LVAR on PC
const string LUN_LVAR_VIEW       = "LUN_VIEW"; // 0=current phase, 1=calendar

// ----------------------------------------------------------------
// Phase data helpers (NWScript has no const arrays, so use functions)
// ----------------------------------------------------------------

int LunDayToPhase(int nDay)
{
    if(nDay <= 1)  return LUN_PHASE_NEW;
    if(nDay <= 6)  return LUN_PHASE_WAXCRESCENT;
    if(nDay <= 8)  return LUN_PHASE_FIRSTQUARTER;
    if(nDay <= 13) return LUN_PHASE_WAXGIBBOUS;
    if(nDay <= 15) return LUN_PHASE_FULL;
    if(nDay <= 20) return LUN_PHASE_WANGIBBOUS;
    if(nDay <= 22) return LUN_PHASE_LASTQUARTER;
    return LUN_PHASE_WANCRESCENT;
}

string LunPhaseName(int nPhase)
{
    switch(nPhase)
    {
        case LUN_PHASE_NEW:          return "Nów";
        case LUN_PHASE_WAXCRESCENT:  return "Sierp Wschodni";
        case LUN_PHASE_FIRSTQUARTER: return "Pierwsza Kwadra";
        case LUN_PHASE_WAXGIBBOUS:   return "Wypukły Wschodni";
        case LUN_PHASE_FULL:         return "Pełnia";
        case LUN_PHASE_WANGIBBOUS:   return "Wypukły Zachodni";
        case LUN_PHASE_LASTQUARTER:  return "Ostatnia Kwadra";
        case LUN_PHASE_WANCRESCENT:  return "Sierp Zachodni";
    }
    return "Nieznana";
}

// Placeholder image resrefs — add matching TGA/DDS to HAK
string LunPhaseIcon(int nPhase)
{
    switch(nPhase)
    {
        case LUN_PHASE_NEW:          return "lun_phase_0";
        case LUN_PHASE_WAXCRESCENT:  return "lun_phase_1";
        case LUN_PHASE_FIRSTQUARTER: return "lun_phase_2";
        case LUN_PHASE_WAXGIBBOUS:   return "lun_phase_3";
        case LUN_PHASE_FULL:         return "lun_phase_4";
        case LUN_PHASE_WANGIBBOUS:   return "lun_phase_5";
        case LUN_PHASE_LASTQUARTER:  return "lun_phase_6";
        case LUN_PHASE_WANCRESCENT:  return "lun_phase_7";
    }
    return "lun_phase_0";
}

string LunPhaseDesc(int nPhase)
{
    switch(nPhase)
    {
        case LUN_PHASE_NEW:
            return "Nów. Cienie krzepną, duchy błądzą między żywymi. "
                 + "Złodzieje i mordercy szukają zasłony ciemności. "
                 + "Istoty nieumarłe budzą się z niespokojnym głodem.";
        case LUN_PHASE_WAXCRESCENT:
            return "Sierp wschodni. Księżyc wyłania się z mroku jak ostrze noża. "
                 + "Drapieżniki wietrzą ofiary. Leśni strażnicy czują wezwanie puszczy.";
        case LUN_PHASE_FIRSTQUARTER:
            return "Pierwsza kwadra. Równowaga między jasnością a mrokiem. "
                 + "Druidzi i łowcy odnajdują spokój. Runy napisane tej nocy są trwalsze.";
        case LUN_PHASE_WAXGIBBOUS:
            return "Wypukły wschodni. Księżyc rośnie. Bestie stają się nerwowe. "
                 + "Ci, których dotknęło przekleństwo bestii, czują jak coś w nich narasta.";
        case LUN_PHASE_FULL:
            return "Pełnia. Las ryczy od wycia. Coś poluje. "
                 + "Wilkołaki tracą nad sobą kontrolę. Martwe wstają bez przyzwania. "
                 + "Czarownicy odczuwają szum mocy przepływającej przez ich żyły.";
        case LUN_PHASE_WANGIBBOUS:
            return "Wypukły zachodni. Pełnia minęła, lecz jej echo trwa. "
                 + "Bestie są syte i ospałe. Mroczne rytuały odprawione tej nocy są skuteczniejsze.";
        case LUN_PHASE_LASTQUARTER:
            return "Ostatnia kwadra. Magia blednie. Księżyc odwraca twarz. "
                 + "Nekromanci mogą więcej, bo śmierć zbliża się do równowagi z życiem.";
        case LUN_PHASE_WANCRESCENT:
            return "Sierp zachodni. Ciemność nadchodzi. Martwe wstają chętniej. "
                 + "Złodzieje snują plany. Nów jest bliski — czas końca i początku.";
    }
    return "";
}

string LunPhaseEffectText(int nPhase)
{
    switch(nPhase)
    {
        case LUN_PHASE_NEW:
            return "[+3] Skradanie się, Cichy krok\n"
                 + "[+2] Otwieranie zamków\n"
                 + "[FLAGA] Nieumarli: wzmocnieni";
        case LUN_PHASE_WAXCRESCENT:
            return "[+2] Przetrwanie\n"
                 + "[+1] Tropianie\n"
                 + "[FLAGA] Drapieżniki: zwiększona aktywność";
        case LUN_PHASE_FIRSTQUARTER:
            return "[+2] Przetrwanie (Druid/Łowca)\n"
                 + "[+1] Czaroznawstwo (Druid/Łowca)\n"
                 + "[FLAGA] Runy: zwiększona trwałość";
        case LUN_PHASE_WAXGIBBOUS:
            return "[+2] Czaroznawstwo (Druid/Łowca)\n"
                 + "[+1] Siła Ataku\n"
                 + "[FLAGA] Wilkołaki: niepokój narasta";
        case LUN_PHASE_FULL:
            return "[+2] Atak (wszystkie klasy)\n"
                 + "[+2] Obrażenia\n"
                 + "[-2] Koncentracja\n"
                 + "[FLAGA] Wilkołaki: przymusowa przemiana\n"
                 + "[FLAGA] Nieumarli: podwójne PŻ";
        case LUN_PHASE_WANGIBBOUS:
            return "[+1] Atak\n"
                 + "[+2] Siła zaklęć nekromancji\n"
                 + "[FLAGA] Rytuały: wzmocnione";
        case LUN_PHASE_LASTQUARTER:
            return "[+2] Czaroznawstwo (Nekromanta)\n"
                 + "[+1] Siła Ataku\n"
                 + "[FLAGA] Równowaga życia i śmierci";
        case LUN_PHASE_WANCRESCENT:
            return "[+3] Skradanie się, Cichy krok\n"
                 + "[+2] Otwieranie zamków\n"
                 + "[FLAGA] Nieumarli: wzmocnieni (jak Nów)";
    }
    return "Brak efektów.";
}

// Returns the phase's color for the calendar (NUI json color)
json LunPhaseColor(int nPhase)
{
    switch(nPhase)
    {
        case LUN_PHASE_NEW:          return NuiColor(40,  40,  80);   // deep blue-black
        case LUN_PHASE_WAXCRESCENT:  return NuiColor(80,  80, 120);
        case LUN_PHASE_FIRSTQUARTER: return NuiColor(130, 130, 180);
        case LUN_PHASE_WAXGIBBOUS:   return NuiColor(180, 180, 220);
        case LUN_PHASE_FULL:         return NuiColor(255, 240, 180);  // pale gold
        case LUN_PHASE_WANGIBBOUS:   return NuiColor(180, 160, 140);
        case LUN_PHASE_LASTQUARTER:  return NuiColor(120, 100,  90);
        case LUN_PHASE_WANCRESCENT:  return NuiColor(70,  50,  60);
    }
    return NuiColor(100, 100, 100);
}

// A short phase symbol for the calendar grid
string LunPhaseGlyph(int nPhase)
{
    switch(nPhase)
    {
        case LUN_PHASE_NEW:          return "( )";
        case LUN_PHASE_WAXCRESCENT:  return "(/)";
        case LUN_PHASE_FIRSTQUARTER: return "(|)";
        case LUN_PHASE_WAXGIBBOUS:   return "(#)";
        case LUN_PHASE_FULL:         return "(O)";
        case LUN_PHASE_WANGIBBOUS:   return "(#)";
        case LUN_PHASE_LASTQUARTER:  return "(|)";
        case LUN_PHASE_WANCRESCENT:  return "(\\)";
    }
    return "   ";
}

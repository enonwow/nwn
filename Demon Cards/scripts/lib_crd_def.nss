// lib_crd_def.nss — Zakrwawione Karty / Demon Cards — constants, card data, helpers

#include "lib_nui"
#include "sql_crd"

// ----------------------------------------------------------------
// Window / group IDs
// ----------------------------------------------------------------

const string CRD_WINDOW         = "CRD_WINDOW";
const string CRD_WIN_COLL       = "CRD_WIN_COLL";
const string CRD_WIN_DECK       = "CRD_WIN_DECK";
const string CRD_EV_SCRIPT      = "lib_crd_ev";

// ----------------------------------------------------------------
// Button IDs
// ----------------------------------------------------------------

const string CRD_BTN_CLOSE      = "crd_btn_close";
const string CRD_BTN_ENDTURN    = "crd_btn_endturn";
const string CRD_BTN_CONCEDE    = "crd_btn_concede";
const string CRD_BTN_COLL       = "crd_btn_coll";
const string CRD_BTN_DECK       = "crd_btn_deck";
const string CRD_BTN_COLL_CLOSE = "crd_btn_collclose";
const string CRD_BTN_DECK_SAVE  = "crd_btn_decksave";
const string CRD_BTN_DECK_CLOSE = "crd_btn_deckclose";
const string CRD_BTN_COLL_ROW   = "crd_btn_collrow";
// Field / hand cells — append index 0..2
const string CRD_BTN_OF_PFX     = "crd_of";   // opponent field
const string CRD_BTN_PF_PFX     = "crd_pf";   // player field
const string CRD_BTN_PH_PFX     = "crd_ph";   // player hand
// Deck builder slots — append index 0..9
const string CRD_BTN_DS_ADD_PFX = "crd_ds_add";
const string CRD_BTN_DS_REM_PFX = "crd_ds_rem";

// ----------------------------------------------------------------
// Bind names
// ----------------------------------------------------------------

const string CRD_BIND_OPP_NAME     = "crd_opp_name";
const string CRD_BIND_OPP_HP       = "crd_opp_hp";
const string CRD_BIND_PLR_HP       = "crd_plr_hp";
const string CRD_BIND_LOG1         = "crd_log1";
const string CRD_BIND_LOG2         = "crd_log2";
const string CRD_BIND_PHASE_LBL    = "crd_phase_lbl";
const string CRD_BIND_ENDTURN_ENA  = "crd_et_ena";
const string CRD_BIND_CONCEDE_ENA  = "crd_cc_ena";

// Card cell binds — append index (0..2)
const string CRD_BIND_OF_NAME_PFX  = "crd_of_n";
const string CRD_BIND_OF_STAT_PFX  = "crd_of_s";
const string CRD_BIND_OF_ENC_PFX   = "crd_of_e";
const string CRD_BIND_PF_NAME_PFX  = "crd_pf_n";
const string CRD_BIND_PF_STAT_PFX  = "crd_pf_s";
const string CRD_BIND_PF_ENC_PFX   = "crd_pf_e";
const string CRD_BIND_PH_NAME_PFX  = "crd_ph_n";
const string CRD_BIND_PH_STAT_PFX  = "crd_ph_s";
const string CRD_BIND_PH_ENC_PFX   = "crd_ph_e";

// Detail panel
const string CRD_BIND_DET_NAME     = "crd_det_name";
const string CRD_BIND_DET_RARITY   = "crd_det_rar";
const string CRD_BIND_DET_ATK      = "crd_det_atk";
const string CRD_BIND_DET_DEF      = "crd_det_def";
const string CRD_BIND_DET_EFFECT   = "crd_det_eff";
const string CRD_BIND_DET_FLAVOR   = "crd_det_flv";

// Collection window
const string CRD_BIND_COLL_NAME    = "crd_coll_name";
const string CRD_BIND_COLL_STAT    = "crd_coll_stat";
const string CRD_BIND_COLL_QTY     = "crd_coll_qty";
const string CRD_BIND_COLL_ENC     = "crd_coll_enc";
const string CRD_BIND_COLL_CNT     = "crd_coll_cnt";

// Deck builder
const string CRD_BIND_DS_SLOT_PFX  = "crd_ds_slot";  // + 0..9: card name in slot
const string CRD_BIND_DS_ADD_PFX   = "crd_ds_add_e"; // + 0..9: add button enabled
const string CRD_BIND_DS_REM_PFX   = "crd_ds_rem_e"; // + 0..9: remove button enabled
const string CRD_BIND_DS_INFO      = "crd_ds_info";

// LVARs on PC
const string CRD_LVAR_STATE        = "CRD_GAME_STATE";
const string CRD_LVAR_COLL_SEL     = "CRD_COLL_SEL";   // selected row in collection
const string CRD_LVAR_DECK_DRAFT   = "CRD_DECK_DRAFT"; // draft deck json array in deck builder

// ----------------------------------------------------------------
// Game constants
// ----------------------------------------------------------------

const int CRD_STARTING_HP   = 20;
const int CRD_HAND_SIZE      = 3;   // initial deal
const int CRD_MAX_HAND       = 4;   // max cards in hand
const int CRD_FIELD_SIZE     = 3;   // slots per side
const int CRD_DECK_SIZE      = 10;
const int CRD_POISON_DAMAGE  = 1;
const int CRD_HEAL_AMOUNT    = 3;
const int CRD_MAX_CARDS      = 20;  // total unique cards

// Window dimensions
const float CRD_W            = 740.0;
const float CRD_H            = 580.0;

// Effect IDs
const int CRD_EFFECT_NONE    = 0;
const int CRD_EFFECT_TAUNT   = 1;
const int CRD_EFFECT_POISON  = 2;
const int CRD_EFFECT_SHIELD  = 3;
const int CRD_EFFECT_HEAL    = 4;
const int CRD_EFFECT_DOUBLE  = 5;

// ----------------------------------------------------------------
// Card data
// ----------------------------------------------------------------

string CrdGetCardName(int nId)
{
    switch(nId)
    {
        case  1: return "Kościotrup";
        case  2: return "Ghul";
        case  3: return "Pająk Jaskiniowy";
        case  4: return "Zbój";
        case  5: return "Wiedźma";
        case  6: return "Nieumarły Rycerz";
        case  7: return "Demon Ognia";
        case  8: return "Troll Błotny";
        case  9: return "Wampir";
        case 10: return "Łowca Głów";
        case 11: return "Upiorny Generał";
        case 12: return "Arcydemon";
        case 13: return "Smoczy Szkielet";
        case 14: return "Czarny Rycerz";
        case 15: return "Wiedźma-Królowa";
        case 16: return "Lich";
        case 17: return "Infernalny Lord";
        case 18: return "Upiorny Smok";
        case 19: return "Walkiria Mroku";
        case 20: return "Wcielenie Chaosu";
    }
    return "???";
}

int CrdGetCardAtk(int nId)
{
    switch(nId)
    {
        case  1: return 1;  case  2: return 2;  case  3: return 1;  case  4: return 2;
        case  5: return 1;  case  6: return 3;  case  7: return 4;  case  8: return 2;
        case  9: return 3;  case 10: return 4;  case 11: return 5;  case 12: return 6;
        case 13: return 5;  case 14: return 4;  case 15: return 3;  case 16: return 6;
        case 17: return 7;  case 18: return 8;  case 19: return 5;  case 20: return 10;
    }
    return 1;
}

int CrdGetCardDef(int nId)
{
    switch(nId)
    {
        case  1: return 1;  case  2: return 1;  case  3: return 2;  case  4: return 2;
        case  5: return 3;  case  6: return 3;  case  7: return 2;  case  8: return 5;
        case  9: return 3;  case 10: return 3;  case 11: return 4;  case 12: return 4;
        case 13: return 6;  case 14: return 5;  case 15: return 7;  case 16: return 5;
        case 17: return 7;  case 18: return 5;  case 19: return 8;  case 20: return 1;
    }
    return 1;
}

int CrdGetCardEffect(int nId)
{
    switch(nId)
    {
        case  3: return CRD_EFFECT_POISON;
        case  5: return CRD_EFFECT_HEAL;
        case  6: return CRD_EFFECT_SHIELD;
        case  7: return CRD_EFFECT_POISON;
        case  8: return CRD_EFFECT_TAUNT;
        case  9: return CRD_EFFECT_DOUBLE;
        case 11: return CRD_EFFECT_TAUNT;
        case 14: return CRD_EFFECT_SHIELD;
        case 15: return CRD_EFFECT_HEAL;
        case 16: return CRD_EFFECT_DOUBLE;
        case 18: return CRD_EFFECT_POISON;
        case 19: return CRD_EFFECT_SHIELD;
        case 20: return CRD_EFFECT_DOUBLE;
    }
    return CRD_EFFECT_NONE;
}

string CrdGetCardFlavor(int nId)
{
    switch(nId)
    {
        case  1: return "Kości nie mają pana, lecz sami są swoim panem.";
        case  2: return "Łaknie, lecz nie smakuje. Połyka, lecz nie trawia.";
        case  3: return "Jad nie pyta o ranę.";
        case  4: return "Uczciwość to luksus zbyt drogi dla przeżycia.";
        case  5: return "Mówi szeptem i cienie słuchają.";
        case  6: return "Śmierć go nie wzięła — zabrała jedynie ciepło.";
        case  7: return "Piekło smakuje siarką i krwią niewinnych.";
        case  8: return "Ciało jak skała, umysł jak mgła.";
        case  9: return "Pragnie nieustannie. Nikt nie zaspokoi tej żądzy.";
        case 10: return "Złoto za głowę. Bez dowodu — bez zapłaty.";
        case 11: return "Generałowie nie umierają — tylko zmieniają armię.";
        case 12: return "Byłeś modlitwą. Teraz jesteś karą.";
        case 13: return "Smoczy kościec — wciąż pomny swoich skrzydeł.";
        case 14: return "Jedyna zasada: nigdy nie wkładaj miecza do pochwy, dopóki walczysz.";
        case 15: return "Władza daje nieśmiertelność. Nieśmiertelność daje powód.";
        case 16: return "Żyje, bo umrzeć to nie dla niego.";
        case 17: return "Każda era zna go pod innym imieniem.";
        case 18: return "Skrzydła zgniły. Duch nie.";
        case 19: return "Walczy za poległych. Ci nie mogą jej podziękować.";
        case 20: return "Bez kształtu. Bez litości. Bez końca.";
    }
    return "...";
}

int CrdGetCardRarity(int nId)
{
    if(nId >= 1  && nId <= 5)  return 0;
    if(nId >= 6  && nId <= 10) return 1;
    if(nId >= 11 && nId <= 15) return 2;
    return 3;
}

string CrdGetRarityName(int nRarity)
{
    switch(nRarity)
    {
        case 0: return "Pospolita";
        case 1: return "Niezwykła";
        case 2: return "Rzadka";
        case 3: return "Legendarna";
    }
    return "";
}

string CrdGetEffectName(int nEffect)
{
    switch(nEffect)
    {
        case CRD_EFFECT_TAUNT:  return "Prowokacja";
        case CRD_EFFECT_POISON: return "Zatrucie";
        case CRD_EFFECT_SHIELD: return "Tarcza";
        case CRD_EFFECT_HEAL:   return "Leczenie";
        case CRD_EFFECT_DOUBLE: return "Podwójny Atak";
    }
    return "";
}

// ----------------------------------------------------------------
// Field card helpers
// ----------------------------------------------------------------

// Creates a field-slot JSON object from a hand card
json CrdMakeFieldCard(int nId)
{
    json j = JsonObject();
    j = JsonObjectSet(j, "id",      JsonInt(nId));
    j = JsonObjectSet(j, "cur_def", JsonInt(CrdGetCardDef(nId)));
    j = JsonObjectSet(j, "shield",  JsonBool(CrdGetCardEffect(nId) == CRD_EFFECT_SHIELD));
    return j;
}

// Short display line for a field card: "Name\nATK:X OBR:Y [eff]"
string CrdFieldCardLabel(int nId, int nCurDef, int bShield)
{
    string sEff = CrdGetEffectName(CrdGetCardEffect(nId));
    string sLine2 = "ATK:" + IntToString(CrdGetCardAtk(nId)) + " OBR:" + IntToString(nCurDef);
    if(bShield)                                     sLine2 = sLine2 + " [Tar]";
    else if(sEff != "" && CrdGetCardEffect(nId) != CRD_EFFECT_HEAL)
        sLine2 = sLine2 + " [" + GetStringLeft(sEff, 3) + "]";
    return CrdGetCardName(nId) + " | " + sLine2;
}

// Short display line for a hand card
string CrdHandCardLabel(int nId)
{
    string sEff = CrdGetEffectName(CrdGetCardEffect(nId));
    string sLine2 = "ATK:" + IntToString(CrdGetCardAtk(nId)) + " OBR:" + IntToString(CrdGetCardDef(nId));
    if(sEff != "") sLine2 = sLine2 + " [" + GetStringLeft(sEff, 3) + "]";
    return CrdGetCardName(nId) + " | " + sLine2;
}

// ----------------------------------------------------------------
// Deck helpers
// ----------------------------------------------------------------

// Fisher-Yates shuffle of a JsonArray of card_ids
json CrdShuffle(json jDeck)
{
    int nLen = JsonGetLength(jDeck);
    int i;
    for(i = nLen - 1; i > 0; i--)
    {
        int j = Random(i + 1);
        json jA = JsonArrayGet(jDeck, i);
        json jB = JsonArrayGet(jDeck, j);
        jDeck = JsonArraySet(jDeck, i, jB);
        jDeck = JsonArraySet(jDeck, j, jA);
    }
    return jDeck;
}

// NPC decks by difficulty (0=easy, 1=normal, 2=hard)
json CrdGetNpcDeck(int nDifficulty)
{
    json jDeck = JsonArray();
    int i;

    if(nDifficulty == 0)
    {
        // Easy: two copies of each common
        int c;
        for(c = 1; c <= 5; c++)
            for(i = 0; i < 2; i++)
                jDeck = JsonArrayInsert(jDeck, JsonInt(c));
    }
    else if(nDifficulty == 1)
    {
        // Normal: mixed commons and uncommons
        int nCards[10];
        nCards[0]=1; nCards[1]=2; nCards[2]=3; nCards[3]=4; nCards[4]=5;
        nCards[5]=6; nCards[6]=7; nCards[7]=8; nCards[8]=3; nCards[9]=7;
        for(i = 0; i < 10; i++)
            jDeck = JsonArrayInsert(jDeck, JsonInt(nCards[i]));
    }
    else
    {
        // Hard: uncommons and rares
        int nCards[10];
        nCards[0]=6; nCards[1]=7; nCards[2]=8; nCards[3]=9;  nCards[4]=10;
        nCards[5]=11; nCards[6]=12; nCards[7]=13; nCards[8]=14; nCards[9]=15;
        for(i = 0; i < 10; i++)
            jDeck = JsonArrayInsert(jDeck, JsonInt(nCards[i]));
    }
    return CrdShuffle(jDeck);
}

// Grant starter collection and default deck to a first-time PC
void CrdGrantStarterDeck(object oPC)
{
    if(CrdHasStarterDeck(oPC)) return;

    int c;
    for(c = 1; c <= 5; c++)
        CrdAddCard(oPC, c, 2);

    // Default deck: 2 copies of each common card
    json jDeck = JsonArray();
    for(c = 1; c <= 5; c++)
    {
        jDeck = JsonArrayInsert(jDeck, JsonInt(c));
        jDeck = JsonArrayInsert(jDeck, JsonInt(c));
    }
    CrdSaveDeck(oPC, jDeck);

    SendMessageToPC(oPC,
        "[Zakrwawione Karty] Otrzymałeś startową talię kart. "
        "Szukaj karcianych wyzwań w karczmach i jaskiniach.");
}

// Reward card after win: rarity pool based on difficulty
void CrdGrantRewardCard(object oPC, int nDifficulty)
{
    // difficulty 0 → common/uncommon (1-10), 1 → uncommon/rare (6-15), 2 → rare/legendary (11-20)
    int nMin = 1 + nDifficulty * 5;
    int nMax = nMin + 9;
    int nId = nMin + Random(10);
    CrdAddCard(oPC, nId, 1);
    SendMessageToPC(oPC,
        "[Zakrwawione Karty] Wygrałeś! Nowa karta: " + CrdGetCardName(nId) +
        " (" + CrdGetRarityName(CrdGetCardRarity(nId)) + ").");
}

// Log management: rotate to keep last 2 entries
json CrdAddLogMsg(json jState, string sMsg)
{
    json jLog = JsonObjectGet(jState, "log");
    jLog = JsonArrayInsert(jLog, JsonString(sMsg));
    while(JsonGetLength(jLog) > 2)
        jLog = JsonArrayRemove(jLog, 0);
    return JsonObjectSet(jState, "log", jLog);
}

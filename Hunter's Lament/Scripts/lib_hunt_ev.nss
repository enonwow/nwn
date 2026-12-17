#include "lib_hunt"

// ----------------------------------------------------------------
// Track tab: search for animal tracks
// ----------------------------------------------------------------

void HuntDoSearch(object oPC, int nToken)
{
    sqlquery qNow = SqlPrepareQueryCampaign("hunt",
        "SELECT CAST(strftime('%s','now') AS INTEGER)");
    int nUnixNow = 0;
    if(SqlStep(qNow)) nUnixNow = SqlGetInt(qNow, 0);

    int nLastSearch = GetLocalInt(oPC, HUNT_LVAR_TRACK_COOLDOWN);
    if(nUnixNow - nLastSearch < HUNT_TRACK_COOLDOWN_S)
    {
        int nWait = HUNT_TRACK_COOLDOWN_S - (nUnixNow - nLastSearch);
        SendMessageToPC(oPC, "[Łowy] Jeszcze za wcześnie. Odczekaj " + IntToString(nWait) + " sekund.");
        return;
    }
    SetLocalInt(oPC, HUNT_LVAR_TRACK_COOLDOWN, nUnixNow);

    // Determine DC by area type (open vs dense) — use area tag prefix convention
    string sAreaTag = GetTag(GetArea(oPC));
    int nDC = 12;
    if(GetStringLeft(sAreaTag, 5) == "dense") nDC = 16;
    if(GetStringLeft(sAreaTag, 4) == "open")  nDC = 8;

    if(HuntRollTracking(oPC, nDC))
    {
        // Pick random animal for this area
        int nAnimal = HuntPickAnimalByBait(HUNT_BAIT_NONE);
        // Area can bias toward certain animals via local var
        int nAreaAnimal = GetLocalInt(GetArea(oPC), "HUNT_AREA_ANIMAL");
        if(nAreaAnimal > 0 && d100() <= 70) nAnimal = nAreaAnimal;

        SetLocalInt(oPC, HUNT_LVAR_PREY_TYPE, nAnimal);
        SetLocalInt(oPC, HUNT_LVAR_STATE, HUNT_STATE_TRACKED);

        SendMessageToPC(oPC, "[Łowy] Znalazłeś trop: " + HuntAnimalName(nAnimal) + ".");
        NuiSetBind(oPC, nToken, HUNT_BIND_TRACK_MSG,
            JsonString("Trop znaleziony! " + HuntAnimalDesc(nAnimal)));
        NuiSetBind(oPC, nToken, HUNT_BIND_PREY_VIS,  JsonBool(TRUE));
        NuiSetBind(oPC, nToken, HUNT_BIND_PREY_LBL,  JsonString("Namierzono: " + HuntAnimalName(nAnimal)));
        NuiSetBind(oPC, nToken, HUNT_BIND_PREY_DESC, JsonString(HuntAnimalDesc(nAnimal)));
        NuiSetBind(oPC, nToken, HUNT_BIND_ACTION_VIS, JsonBool(TRUE));
        NuiSetBind(oPC, nToken, HUNT_BIND_TRACK_BTN_ENA, JsonBool(FALSE));
    }
    else
    {
        SendMessageToPC(oPC, "[Łowy] Żadnych śladów. Spróbuj gdzie indziej lub odczekaj.");
        NuiSetBind(oPC, nToken, HUNT_BIND_TRACK_MSG,
            JsonString("Nic. Sucha ziemia, słaby wiatr.\nMoże w głębi lasu..."));
    }
}

// ----------------------------------------------------------------
// Track tab: stalk prey (simulates encounter spawning)
// ----------------------------------------------------------------

void HuntDoStalk(object oPC, int nToken)
{
    int nAnimal = GetLocalInt(oPC, HUNT_LVAR_PREY_TYPE);
    if(nAnimal == HUNT_ANIMAL_NONE) return;

    // Reset to idle — the PC goes to find and kill the creature manually
    // In real integration: spawn a tagged creature near the PC, set OnDeath → HuntBeginHarvest
    SetLocalInt(oPC, HUNT_LVAR_STATE, HUNT_STATE_IDLE);

    // Store the animal type for OnDeath integration to pick up
    SetLocalInt(oPC, "HUNT_PENDING_KILL", nAnimal);

    string sMsg = "Ruszasz w ślad za zwierzyną.";
    switch(nAnimal)
    {
        case HUNT_ANIMAL_DIREWOLF:
            sMsg = "Mroczna energia sprawia, że włosy stają ci dęba. Podchodzisz ostrożnie.";
            break;
        case HUNT_ANIMAL_BEAR:
            sMsg = "Słyszysz ciężki oddech za drzewami. Idź powoli.";
            break;
        case HUNT_ANIMAL_WOLF:
            sMsg = "Wilk zauważa cię — ale nie ucieka. Warczy.";
            break;
    }
    FloatingTextStringOnCreature(sMsg, oPC, FALSE);
    SendMessageToPC(oPC, "[Łowy] " + sMsg
        + "\nUżyj komendy /polowanie_tropienie na padlinie zwierzęcia by ćwiartować.");

    NuiSetBind(oPC, nToken, HUNT_BIND_TRACK_MSG,
        JsonString(sMsg + "\nZaatakuj zwierzynę, a po jej śmierci wróć z nakazem ćwiartowania."));
    NuiSetBind(oPC, nToken, HUNT_BIND_PREY_VIS,  JsonBool(FALSE));
    NuiSetBind(oPC, nToken, HUNT_BIND_ACTION_VIS, JsonBool(FALSE));
    NuiSetBind(oPC, nToken, HUNT_BIND_TRACK_BTN_ENA, JsonBool(TRUE));
}

// ----------------------------------------------------------------
// Track tab: enter trap placement mode
// ----------------------------------------------------------------

void HuntDoEnterTrapMode(object oPC, int nToken)
{
    SetLocalInt(oPC, HUNT_LVAR_STATE, HUNT_STATE_TRAPPING);

    int nTrapType = GetLocalInt(oPC, HUNT_LVAR_TRAP_TYPE);
    int nBaitType = GetLocalInt(oPC, HUNT_LVAR_BAIT_TYPE);
    if(nTrapType == 0) { nTrapType = HUNT_TRAP_SNARE;  SetLocalInt(oPC, HUNT_LVAR_TRAP_TYPE, nTrapType); }
    if(nBaitType == 0) { nBaitType = HUNT_BAIT_NONE;   SetLocalInt(oPC, HUNT_LVAR_BAIT_TYPE, nBaitType); }

    NuiSetBind(oPC, nToken, HUNT_BIND_ACTION_VIS,  JsonBool(FALSE));
    NuiSetBind(oPC, nToken, "hunt_trapcfg_vis",    JsonBool(TRUE));
    NuiSetBind(oPC, nToken, HUNT_BIND_TRAP_LBL,    JsonString(HuntTrapName(nTrapType)));
    NuiSetBind(oPC, nToken, HUNT_BIND_BAIT_LBL,    JsonString(HuntBaitName(nBaitType)));

    int nActiveTraps = HuntCountActiveTraps(GetObjectUUID(oPC));
    NuiSetBind(oPC, nToken, HUNT_BIND_CONFIRM_ENA, JsonBool(nActiveTraps < HUNT_MAX_TRAPS));
    NuiSetBind(oPC, nToken, HUNT_BIND_TRACK_MSG,
        JsonString("Konfigurujesz pułapkę. Wybierz typ i przynętę, potem potwierdź."));
}

// ----------------------------------------------------------------
// Track tab: confirm trap placement
// ----------------------------------------------------------------

void HuntDoConfirmTrap(object oPC, int nToken)
{
    int nActiveTraps = HuntCountActiveTraps(GetObjectUUID(oPC));
    if(nActiveTraps >= HUNT_MAX_TRAPS)
    {
        SendMessageToPC(oPC, "[Łowy] Masz już " + IntToString(HUNT_MAX_TRAPS) + " aktywnych pułapek.");
        return;
    }

    int nTrapType = GetLocalInt(oPC, HUNT_LVAR_TRAP_TYPE);
    int nBaitType = GetLocalInt(oPC, HUNT_LVAR_BAIT_TYPE);
    string sArea  = GetTag(GetArea(oPC));

    HuntSetTrap(GetObjectUUID(oPC), sArea, nTrapType, nBaitType);

    SetLocalInt(oPC, HUNT_LVAR_STATE,     HUNT_STATE_IDLE);
    DeleteLocalInt(oPC, HUNT_LVAR_PREY_TYPE);

    string sFlavor = "Zakopujesz " + HuntTrapName(nTrapType) + " w ziemi.";
    if(nBaitType != HUNT_BAIT_NONE)
        sFlavor = sFlavor + " Kładziesz obok " + HuntBaitName(nBaitType) + " jako przynętę.";
    sFlavor = sFlavor + "\nWróć po " + IntToString(HUNT_TRAP_WAIT_MINUTES) + " minutach.";

    FloatingTextStringOnCreature("Pułapka zastawiona.", oPC, FALSE);
    SendMessageToPC(oPC, "[Łowy] " + sFlavor);

    NuiSetBind(oPC, nToken, HUNT_BIND_TRACK_MSG, JsonString(sFlavor));
    NuiSetBind(oPC, nToken, HUNT_BIND_PREY_VIS,  JsonBool(FALSE));
    NuiSetBind(oPC, nToken, HUNT_BIND_ACTION_VIS, JsonBool(FALSE));
    NuiSetBind(oPC, nToken, "hunt_trapcfg_vis",  JsonBool(FALSE));
    NuiSetBind(oPC, nToken, HUNT_BIND_TRACK_BTN_ENA, JsonBool(TRUE));
}

// ----------------------------------------------------------------
// Traps tab: check a selected trap
// ----------------------------------------------------------------

void HuntDoCheckTrap(object oPC, int nToken)
{
    int nSelId = GetLocalInt(oPC, HUNT_LVAR_SEL_TRAP_ID);
    if(nSelId == 0)
    {
        SendMessageToPC(oPC, "[Łowy] Zaznacz pułapkę na liście.");
        return;
    }

    // Find trap in active list
    json jTraps  = HuntGetActiveTraps(GetObjectUUID(oPC));
    int nCount   = JsonGetLength(jTraps);
    int nFound   = FALSE;
    json jTrap;
    int i;
    for(i = 0; i < nCount; i++)
    {
        json jRow = JsonArrayGet(jTraps, i);
        if(JsonGetInt(JsonObjectGet(jRow, "id")) == nSelId)
        {
            jTrap  = jRow;
            nFound = TRUE;
            break;
        }
    }
    if(!nFound)
    {
        SendMessageToPC(oPC, "[Łowy] Nie znaleziono pułapki.");
        HuntFeedTrapsTab(oPC, nToken);
        return;
    }

    int nPlacedAt = JsonGetInt(JsonObjectGet(jTrap, "placed_at"));
    int nAge      = HuntTrapAgeMinutes(nPlacedAt);
    int nTrapType = JsonGetInt(JsonObjectGet(jTrap, "trap_type"));
    int bReady    = (nAge >= HUNT_TRAP_WAIT_MINUTES);

    if(!bReady)
    {
        int nWait = HUNT_TRAP_WAIT_MINUTES - nAge;
        SendMessageToPC(oPC, "[Łowy] Pułapka jest świeżo zastawiona. Poczekaj jeszcze "
            + IntToString(nWait) + " minut.");
        return;
    }

    // Determine catch chance; lure trap has bonus
    int nChance = HUNT_TRAP_CATCH_CHANCE;
    if(nTrapType == HUNT_TRAP_LURE) nChance += 15;
    if(nTrapType == HUNT_TRAP_PITFALL) nChance -= 10;

    // Check if the trap previously caught something
    int nStoredAnimal = JsonGetInt(JsonObjectGet(jTrap, "animal_type"));
    int nAnimal;

    if(nStoredAnimal > 0)
    {
        nAnimal = nStoredAnimal;
    }
    else if(d100() <= nChance)
    {
        // Determine bait type
        int nBaitType = JsonGetInt(JsonObjectGet(jTrap, "bait_type"));
        nAnimal = HuntPickAnimalByBait(nBaitType);
        HuntMarkTrapTriggered(nSelId, nAnimal);
    }
    else
    {
        // Empty trap
        HuntMarkTrapCollected(nSelId);
        DeleteLocalInt(oPC, HUNT_LVAR_SEL_TRAP_ID);
        SendMessageToPC(oPC, "[Łowy] Pułapka pusta. Zwierzę ominęło ją lub uwolniło się.");
        FloatingTextStringOnCreature("Pułapka pusta.", oPC, FALSE);
        HuntFeedTrapsTab(oPC, nToken);
        return;
    }

    // Animal caught — begin harvest
    HuntMarkTrapCollected(nSelId);
    DeleteLocalInt(oPC, HUNT_LVAR_SEL_TRAP_ID);
    SendMessageToPC(oPC, "[Łowy] Pułapka złapała: " + HuntAnimalName(nAnimal) + "! Ćwiartuj.");
    FloatingTextStringOnCreature("Pułapka schwytała " + HuntAnimalName(nAnimal) + "!", oPC, FALSE);

    int nCurrentTab = GetLocalInt(oPC, HUNT_LVAR_TAB);
    HuntBeginHarvest(oPC, nToken, nAnimal);
}

// ----------------------------------------------------------------
// Harvest: attempt to collect a component
// ----------------------------------------------------------------

void HuntDoHarvestComponent(object oPC, int nToken, int nCompIdx)
{
    int nAnimalType = GetLocalInt(oPC, HUNT_LVAR_HARV_ANIMAL);
    json jComps     = HuntGetComponents(nAnimalType);

    if(nCompIdx < 0 || nCompIdx >= JsonGetLength(jComps)) return;

    json jComp  = JsonArrayGet(jComps, nCompIdx);
    string sResRef = JsonGetString(JsonObjectGet(jComp, "resref"));
    string sLabel  = JsonGetString(JsonObjectGet(jComp, "label"));
    int nDC        = JsonGetInt(JsonObjectGet(jComp, "dc"));

    if(HuntRollHarvest(oPC, nDC))
    {
        // Success: give item
        CreateItemOnObject(sResRef, oPC);
        SendMessageToPC(oPC, "[Łowy] Zebrałeś: " + sLabel + ".");
        FloatingTextStringOnCreature("+" + sLabel, oPC, FALSE);

        // Record in harv JSON
        json jHarvested = GetLocalJson(oPC, HUNT_LVAR_HARV_JSON);
        jHarvested = JsonArrayInsert(jHarvested, JsonString(sLabel));
        SetLocalJson(oPC, HUNT_LVAR_HARV_JSON, jHarvested);

        // Disable this button
        NuiSetBind(oPC, nToken, HUNT_BIND_HARV_COMP_ENA + IntToString(nCompIdx), JsonBool(FALSE));
        NuiSetBind(oPC, nToken, HUNT_BIND_HARV_MSG,
            JsonString("Udało się! " + sLabel + " trafia do twojego plecaka."));
    }
    else
    {
        SendMessageToPC(oPC, "[Łowy] Nieudana próba zebrania: " + sLabel + ". Kawałek zmarnowany.");
        NuiSetBind(oPC, nToken, HUNT_BIND_HARV_COMP_ENA + IntToString(nCompIdx), JsonBool(FALSE));
        NuiSetBind(oPC, nToken, HUNT_BIND_HARV_MSG,
            JsonString("Nieudana próba. Kawałek jest bezużyteczny."));
    }
}

// ----------------------------------------------------------------
// Harvest: finish, log the kill
// ----------------------------------------------------------------

void HuntDoFinishHarvest(object oPC, int nToken)
{
    int nAnimalType  = GetLocalInt(oPC, HUNT_LVAR_HARV_ANIMAL);
    json jHarvested  = GetLocalJson(oPC, HUNT_LVAR_HARV_JSON);
    string sAreaTag  = GetTag(GetArea(oPC));

    HuntLogKill(GetObjectUUID(oPC), nAnimalType, sAreaTag, jHarvested);

    SetLocalInt(oPC, HUNT_LVAR_STATE, HUNT_STATE_IDLE);
    DeleteLocalInt(oPC, HUNT_LVAR_HARV_ANIMAL);
    DeleteLocalJson(oPC, HUNT_LVAR_HARV_JSON);

    int nTotal = HuntGetTotalKills(GetObjectUUID(oPC));
    SendMessageToPC(oPC, "[Łowy] Ćwiartowanie zakończone. Łącznie upolowanych: " + IntToString(nTotal) + ".");

    // Switch back to spoils tab with log view
    NuiSetGroupLayout(oPC, nToken, HUNT_GRP_SWAP, HuntBuildSpoilsView(oPC));
    HuntFeedSpoilsTab(oPC, nToken);
}

// ----------------------------------------------------------------
// Called from OnCreatureDeath in integrated module:
//   include "lib_hunt" and call HuntOnAnimalKilled(oPC, oCreature)
// ----------------------------------------------------------------

void HuntOnAnimalKilled(object oPC, object oCreature)
{
    int nPending = GetLocalInt(oPC, "HUNT_PENDING_KILL");
    if(nPending == 0) return;

    // Match creature tag to pending animal type (optional tag check)
    // If tag matches HUNT_ANIMAL_* convention, we use that; otherwise use pending
    int nAnimal = nPending;
    string sTag = GetTag(oCreature);
    if(GetStringLeft(sTag, 5) == "hunt_")
    {
        int nTagAnimal = StringToInt(GetStringRight(sTag, GetStringLength(sTag) - 5));
        if(nTagAnimal > 0) nAnimal = nTagAnimal;
    }

    DeleteLocalInt(oPC, "HUNT_PENDING_KILL");

    int nToken = NuiFindWindow(oPC, HUNT_WINDOW);
    if(nToken == 0)
    {
        // Window is closed — just store pending harvest as local var
        SetLocalInt(oPC, HUNT_LVAR_HARV_ANIMAL, nAnimal);
        SetLocalInt(oPC, HUNT_LVAR_STATE, HUNT_STATE_HARVESTING);
        SendMessageToPC(oPC, "[Łowy] Zwierzyna martwa. Otwórz dziennik łowów, by ćwiartować.");
        return;
    }

    HuntBeginHarvest(oPC, nToken, nAnimal);
    SendMessageToPC(oPC, "[Łowy] " + HuntAnimalName(nAnimal) + " nie żyje. Możesz ćwiartować.");
}

// ----------------------------------------------------------------
// Main NUI event handler
// ----------------------------------------------------------------

void main()
{
    object oPC    = NuiGetEventPlayer();
    int    nToken = NuiGetEventWindow();
    string sEvent = NuiGetEventType();
    string sElem  = NuiGetEventElement();
    int    nIdx   = NuiGetEventArrayIndex();

    if(nToken != NuiFindWindow(oPC, HUNT_WINDOW)) return;

    if(sEvent == EVENT_TYPE_CLOSE)
    {
        // No cleanup needed; state persists for resuming on next open
        return;
    }

    if(sEvent == EVENT_TYPE_CLICK)
    {
        // --- Close ---
        if(sElem == HUNT_BTN_CLOSE)
        {
            NuiDestroy(oPC, nToken);
            return;
        }

        // --- Tab switching ---
        int i;
        for(i = 0; i < HUNT_TAB_COUNT; i++)
        {
            if(sElem == HUNT_BTN_TAB + IntToString(i))
            {
                HuntSwitchTab(oPC, nToken, i);
                return;
            }
        }

        // --- Track tab ---
        if(sElem == HUNT_BTN_SEARCH)
        {
            HuntDoSearch(oPC, nToken);
            return;
        }
        if(sElem == HUNT_BTN_STALK)
        {
            HuntDoStalk(oPC, nToken);
            return;
        }
        if(sElem == HUNT_BTN_SET_TRAP)
        {
            HuntDoEnterTrapMode(oPC, nToken);
            return;
        }
        if(sElem == HUNT_BTN_NEXT_TRAP)
        {
            int nType = GetLocalInt(oPC, HUNT_LVAR_TRAP_TYPE);
            if(nType == 0) nType = HUNT_TRAP_SNARE;
            nType = (nType % HUNT_TRAP_COUNT) + 1;
            SetLocalInt(oPC, HUNT_LVAR_TRAP_TYPE, nType);
            NuiSetBind(oPC, nToken, HUNT_BIND_TRAP_LBL, JsonString(HuntTrapName(nType)));
            return;
        }
        if(sElem == HUNT_BTN_NEXT_BAIT)
        {
            int nBait = GetLocalInt(oPC, HUNT_LVAR_BAIT_TYPE);
            if(nBait == 0) nBait = HUNT_BAIT_NONE;
            nBait = (nBait % HUNT_BAIT_COUNT) + 1;
            SetLocalInt(oPC, HUNT_LVAR_BAIT_TYPE, nBait);
            NuiSetBind(oPC, nToken, HUNT_BIND_BAIT_LBL, JsonString(HuntBaitName(nBait)));
            return;
        }
        if(sElem == HUNT_BTN_CONFIRM_TRAP)
        {
            HuntDoConfirmTrap(oPC, nToken);
            return;
        }

        // --- Traps tab ---
        if(sElem == HUNT_BTN_CHECK_TRAP)
        {
            HuntDoCheckTrap(oPC, nToken);
            return;
        }

        // --- Harvest buttons ---
        if(GetStringLeft(sElem, GetStringLength(HUNT_BTN_HARV_COMP)) == HUNT_BTN_HARV_COMP)
        {
            int nIdx2 = StringToInt(GetStringRight(sElem,
                GetStringLength(sElem) - GetStringLength(HUNT_BTN_HARV_COMP)));
            HuntDoHarvestComponent(oPC, nToken, nIdx2);
            return;
        }
        if(sElem == HUNT_BTN_HARV_DONE)
        {
            HuntDoFinishHarvest(oPC, nToken);
            return;
        }
    }

    if(sEvent == EVENT_TYPE_MOUSEDOWN)
    {
        // Trap row click — select trap
        if(sElem == HUNT_BTN_TRAP_ROW)
        {
            json jTraps = HuntGetActiveTraps(GetObjectUUID(oPC));
            if(nIdx < 0 || nIdx >= JsonGetLength(jTraps)) return;
            json jRow  = JsonArrayGet(jTraps, nIdx);
            int nId    = JsonGetInt(JsonObjectGet(jRow, "id"));
            SetLocalInt(oPC, HUNT_LVAR_SEL_TRAP_ID, nId);
            HuntFeedTrapsTab(oPC, nToken);
            return;
        }
    }
}

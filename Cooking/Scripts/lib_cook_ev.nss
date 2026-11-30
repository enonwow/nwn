#include "lib_cook"

// ----------------------------------------------------------------
// Apply cooked meal effect to PC
// ----------------------------------------------------------------

void CookApplyMealEffect(object oPC, int nRecipeId)
{
    json jR = CookGetRecipeById(nRecipeId);
    if(JsonGetType(jR) == JSON_TYPE_NULL) return;

    string sType    = JsonGetString(JsonObjectGet(jR, "eff_type"));
    int    nSub     = JsonGetInt   (JsonObjectGet(jR, "eff_sub"));
    int    nAmount  = JsonGetInt   (JsonObjectGet(jR, "eff_amount"));
    int    nDurMin  = JsonGetInt   (JsonObjectGet(jR, "eff_dur_min"));
    float  fDur     = IntToFloat(nDurMin) * 60.0;
    string sName    = JsonGetString(JsonObjectGet(jR, "name"));
    string sFlav    = JsonGetString(JsonObjectGet(jR, "flavor"));
    string sEffLbl  = JsonGetString(JsonObjectGet(jR, "eff_label"));

    effect eMain;
    int    bValid = TRUE;

    if(sType == "ability")
        eMain = EffectAbilityIncrease(nSub, nAmount);
    else if(sType == "saves")
        eMain = EffectSavingThrowIncrease(nSub, nAmount, SAVING_THROW_TYPE_ALL);
    else if(sType == "attack")
        eMain = EffectAttackIncrease(nAmount, ATTACK_BONUS_MISC);
    else if(sType == "hp")
        eMain = EffectTemporaryHitpoints(nAmount);
    else
        bValid = FALSE;

    if(!bValid)
    {
        SendMessageToPC(oPC, "[Gotowanie] Błąd wewnętrzny: nieznany typ efektu.");
        return;
    }

    effect eVis = EffectVisualEffect(VFX_IMP_HEALING_S);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eMain, oPC, fDur);
    ApplyEffectToObject(DURATION_TYPE_INSTANT,   eVis,  oPC);

    FloatingTextStringOnCreature(sFlav, oPC, FALSE);
    SendMessageToPC(oPC, "[Gotowanie] Spożywasz: " + sName + ". Efekt: " + sEffLbl + ".");
}

// Destroys all ingredients from filled slots, applies effect, records discovery.
void CookExecuteCooking(object oPC, int nToken)
{
    int nMatchId = GetLocalInt(oPC, COOK_LVAR_MATCH_ID);
    if(nMatchId < 0) return;

    // Destroy ingredient items (they were serialised; just clear slots without returning them)
    SetLocalJson(oPC, COOK_LVAR_SLOTS, CookInitSlots());

    CookApplyMealEffect(oPC, nMatchId);

    int bNew = !CookHasDiscovered(oPC, nMatchId);
    CookMarkDiscovered(oPC, nMatchId);
    CookRecordMeal(oPC);

    if(bNew)
    {
        json jR = CookGetRecipeById(nMatchId);
        string sName = JsonGetString(JsonObjectGet(jR, "name"));
        SendMessageToPC(oPC, "[Gotowanie] Odkryłeś nową recepturę: " + sName + "! Zapisana w dzienniku.");
        FloatingTextStringOnCreature("Nowa receptura odkryta!", oPC, FALSE);
    }

    SetLocalInt(oPC, COOK_LVAR_MATCH_ID, -1);
    FeedSlots(oPC, nToken);
    FeedRecipePanel(oPC, nToken);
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

    // ---- Recipe book popup ----
    if(nToken == NuiFindWindow(oPC, COOK_WIN_RECIPES))
    {
        if(sEvent == EVENT_TYPE_CLICK && sElem == COOK_BTN_BOOK_CLOSE)
            NuiDestroy(oPC, nToken);
        return;
    }

    if(nToken != NuiFindWindow(oPC, COOK_WINDOW)) return;

    // ---- Window close ----
    if(sEvent == EVENT_TYPE_CLOSE)
    {
        // Items were removed from inventory when added to slots; return them now.
        CookClearSlots(oPC, 0);
        SetLocalInt(oPC, COOK_LVAR_TARGETING, -1);
        if(NuiFindWindow(oPC, COOK_WIN_RECIPES) != 0)
            NuiDestroy(oPC, NuiFindWindow(oPC, COOK_WIN_RECIPES));
        return;
    }

    if(sEvent != EVENT_TYPE_CLICK) return;

    // ---- Close button ----
    if(sElem == COOK_BTN_CLOSE)
    {
        CookClearSlots(oPC, 0);
        NuiDestroy(oPC, nToken);
        return;
    }

    // ---- Clear button ----
    if(sElem == COOK_BTN_CLEAR)
    {
        CookClearSlots(oPC, nToken);
        return;
    }

    // ---- Cook button ----
    if(sElem == COOK_BTN_COOK)
    {
        CookExecuteCooking(oPC, nToken);
        return;
    }

    // ---- Recipes book button ----
    if(sElem == COOK_BTN_RECIPES)
    {
        CookCreateRecipePopup(oPC);
        return;
    }

    // ---- Ingredient slot buttons ----
    if(GetStringLeft(sElem, GetStringLength(COOK_BTN_SLOT)) == COOK_BTN_SLOT)
    {
        int nIdx = StringToInt(GetStringRight(sElem,
            GetStringLength(sElem) - GetStringLength(COOK_BTN_SLOT)));

        json jSlots = GetLocalJson(oPC, COOK_LVAR_SLOTS);
        json jSlot  = JsonArrayGet(jSlots, nIdx);

        if(JsonGetType(jSlot) != JSON_TYPE_NULL)
        {
            // Slot occupied — return item and clear slot
            CookRemoveSlot(oPC, nToken, nIdx);
        }
        else
        {
            // Slot empty — enter targeting mode so player picks an item
            SetLocalInt(oPC, COOK_LVAR_TARGETING, nIdx);
            EnterTargetingMode(oPC, OBJECT_TYPE_ITEM);
            SendMessageToPC(oPC, "[Gotowanie] Kliknij na przedmiot w swoim ekwipunku, by dodać go jako składnik.");
        }
        return;
    }
}

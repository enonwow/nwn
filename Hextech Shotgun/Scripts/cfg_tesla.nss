// Settings of the Hextech shotgun. Row numbers must match the 2DA files in the HAK (tools/build_demo.py reads them from here).

// baseitems.2da row of the rifle. Must be below 255: the server tells players the weapon of a shot in one byte, and with a
// larger row they see no projectile. 200-254 are free in the base game.
const int TESLA_BASE_RIFLE = 254;
// baseitems.2da row of the ammunition cell.
const int TESLA_BASE_CELL = 253;
// iprp_ammotype.2da row "Tesla cells": the engine creates arrows, bolts or bullets for rows 0-2 and nothing for this one.
const int TESLA_AMMO_SUBTYPE = 3;
// Blueprints.
const string TESLA_RES_RIFLE = "tesla_rifle";
const string TESLA_RES_CELL = "tesla_cell";
// The other kinds of cells: the same base item, the kind is known by the tag (= blueprint). TeslaKind: 0 electricity, 1 fire, 2 cold.
const string TESLA_RES_CELL_FIRE = "tesla_cell_fire";
const string TESLA_RES_CELL_COLD = "tesla_cell_cold";
// The damage bonus of the rifle that chooses the flying shell: iprp_damagetype.2da row of kind 0 (the next kinds follow) and iprp_damagecost.2da row "no damage".
const int TESLA_SHELL_SUBTYPE = 15;
const int TESLA_SHELL_COST = 31;
// Fire: the target burns once more, one second after the hit, for 1d<this> fire damage. 2, 3, 4, 6, 8, 10 or 12; 0 = no burning.
const int TESLA_BURN_DIE = 4;
// Cold: the target is slower by this many percent (0-99, 0 = no slowing) for this many seconds. A new hit starts the time again, it does not add up.
const int TESLA_CHILL_PERCENT = 30;
const float TESLA_CHILL_SECONDS = 3.0;
// visualeffects.2da rows of our own effects: flash at the muzzle and hit of kind 0, then the same pair for kind 1 and kind 2.
const int TESLA_VFX_MUZZLE = 10100;
const int TESLA_VFX_HIT = 10101;
// Metres per second of the flying shell, the speed the engine uses; the hit effect waits for it.
const float TESLA_SHELL_SPEED = 40.0;
// Cells of each kind handed out at the demo entrance and by the crate. Range 1-99.
const int TESLA_DEMO_CELLS = 30;
// Text "works only with NWNX": 16777216 + its row in tesla_rifle.tlk.
const int TESLA_TXT_NWNX = 16777234;

// cfg_tracking.nss - every setting of the tracking system. Change values here, then recompile the module.

// ===== Feats (rows of feat.2da) =====
const int TRACK_FEAT_HUNT = 1541;        // Track Creature: pick a creature from a list, follow its trail. Must match feat.2da.
const int TRACK_FEAT_SENSE = 1542;       // Tracker's Sense: shows the hidden clues of the character's task.
const int TRACK_SPELL_HUNT = 840;        // The row of spells.2da that each feat casts. Must match spells.2da.
const int TRACK_SPELL_SENSE = 841;

// ===== Sense =====
const float TRACK_RANGE = 30.0;          // Metres round the character in which trails and clues can be seen. Range 5.0 to 60.0.
const float TRACK_FADE = 0.5;            // Seconds in which the screen turns grey and back. Range 0.1 to 2.0.
const float TRACK_OLD = 3.0;             // Seconds in which an old trail grows pale. Range 0.5 to 20.0.
const int TRACK_COMBAT_OFF = 1;          // 1 = a fight ends the sense, 0 = it stays on.
const float TRACK_TICK = 2.0;            // Seconds between checks of the followed creature and of the open window. Range 1.0 to 10.0.

// ===== Track Creature =====
const float TRACK_REDRAW = 6.0;          // The trail is drawn again when the creature walked this many metres. Range 3.0 and up.
const float TRACK_REACHED = 4.0;         // This close to the creature the tracking ends. Range 2.0 to 10.0.

// ===== Trail =====
const float TRACK_CELL = 2.0;            // Side of a square of the path search, metres. Smaller = closer to walls, but slower. Range 1.0 to 3.0.
const float TRACK_STRIDE = 1.4;          // Metres per stride. The models trk_boot and trk_paw are this long.
const int TRACK_STRIDES_MAX = 90;        // Longest trail, in strides (one placeable each). Range 10 to 150.

// ===== Tasks =====
const int TRACK_REWARD = 100;            // Gold for a finished task.
const int TRACK_QUESTS = 3;              // Tasks in texts.csv. Each has ten rows: TXT_QUEST + 10 * task.
const int TRACK_PAW_TASKS = 4;           // Tasks whose trail is made of paws, not boots: 1 = first, 2 = second, 4 = third; add them up.
const string TRACK_END = "trk_end";      // Script run on the player after the last clue of a task: what waits there.
const int TRACK_PLACES = 6;              // Waypoints TRK_PLACE_1, 2 ... where a trail may end. At least as many as tasks.

// ===== Texts: StrRefs of tracking.tlk =====
const int TXT_LIST_TITLE = 16777221;
const int TXT_GO = 16777222;
const int TXT_TIP_HELP = 16777223;
const int TXT_TIP_CLOSE = 16777224;
const int TXT_HELP_TITLE = 16777225;
const int TXT_HELP_TEXT = 16777226;
const int TXT_NO_CREATURE = 16777227;
const int TXT_NO_WAY = 16777228;
const int TXT_LOST = 16777229;
const int TXT_REACHED = 16777230;
const int TXT_OFF = 16777231;
const int TXT_NOTHING = 16777232;
const int TXT_WELCOME = 16777233;
const int TXT_KIND_ALL = 16777271;   // + 1 animals, + 2 people, + 3 monsters
const int TXT_EAST = 16777275;   // + 1 north-east ... + 7 south-east
const int TXT_NO_KIND = 16777283;
const int TXT_PAWS = 16777284;
const int TXT_BOOTS = 16777285;
const int TXT_QUEST = 16777241;   // Ten rows per task, see lib_track_task.nss.

// ===== Internal: names tied to the HAK. Not settings, leave them. =====
const int TRACK_OFF = 0;
const int TRACK_HUNT = 1;
const int TRACK_SENSE = 2;
const string TRACK_WINDOW = "trk_window";
const string TRACK_HELP = "trk_help";
const string TRACK_EVENTS = "trk_ev";

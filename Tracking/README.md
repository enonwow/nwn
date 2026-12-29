# Tracking

Two feats in the manner of The Witcher 3. While one is on, the world turns grey for that player alone and a red trail with drifting scent lies on the ground. Other players see nothing of it.

| Feat | What it does |
|---|---|
| Track Creature | opens a list of every creature of the area, the nearest first, and draws the trail to the one you pick. When it walks away the trail is drawn anew and the old one fades. |
| Tracker's Sense | shows the hidden clues of the character's task. A red clue waits to be examined, a golden one has been. Each one shows the way to the next. |

Paw prints lead to beasts, boot prints to people. A second use of the feat, a fight or reaching the creature ends the tracking.

All texts are in Polish and English through the talk table. Several players can track at the same time, each sees only their own trail and clues.

## What is here

| Folder | Content |
|---|---|
| [Module](Module) | `DEMO-Tracking.mod`, the playable demo |
| [Hak](Hak) | `tracking.hak`: everything from the folders below except scripts and texts |
| [Tlk](Tlk) | `tracking.tlk` in English (`en`) and Polish (`pl`), same row numbers |
| [Scripts](Scripts) | NWScript source, already compiled in the module |
| [Shaders](Shaders) | the grey screen, the trail and the scent, the grass that gives way |
| [Models](Models) | prints, clues and their materials |
| [Images](Images) | the windows, the prints and the feat icons |
| [2da](2da) | the three tables, as packed in the hak |
| [Font](Font) | the font with its licence, and `nui_skin.tml`, which defines it for the windows |
| [Texts](Texts) | every text of the demo, Polish and English |

No other hak and no NWNX are needed.

## Install

1. `Module/DEMO-Tracking.mod` to `modules`, `Hak/tracking.hak` to `hak`.
2. One of `Tlk/en/tracking.tlk` or `Tlk/pl/tracking.tlk` to `tlk`. The row numbers are the same, so each player picks a language.

## In the demo

- You get both feats on entering. Find them in the radial menu and drag them to the quickbar.
- **Creatures** wander about the village. Use Track Creature, pick one and follow the prints.
- The **Huntsman** by the well has three tasks: a missing merchant, a thief and a beast. Take one, use Tracker's Sense and click each clue you find. Come back for 100 gold.

## The scripts

| Script | What it is for |
|---|---|
| `cfg_tracking.nss` | every setting |
| `lib_track.nss` | the sense: grey screen, trail on the ground, on and off |
| `trk_path.nss`, `trk_done.nss` | the search for a way over walkable ground, and what happens when it is found |
| `lib_track_ui.nss`, `trk_ev.nss` | the list and help windows and their events |
| `lib_track_task.nss`, `trk_used.nss`, `trk_a.nss`, `trk_c.nss` | tasks, clues and the giver's conversation |
| `trk_feat.nss` | impact script of both feats |
| `trk_leave.nss` | OnClientLeave: takes a leaving player's trail and clues off the ground |
| `trk_end.nss` | demo only: what waits at the end of each task |
| `trk_enter.nss`, `trk_load.nss` | demo only: gives the feats, puts creatures on the map |

`lib_track` knows nothing of the windows or the tasks, and neither of those needs the other.

## Use it in your module

- Copy the scripts. Leave out the three demo ones, or write your own `trk_end`.
- The hak carries `feat.2da` (rows 1541 and 1542), `spells.2da` (840 and 841) and `placeables.2da` (16500 to 16508) added to the base-game files. If your module has its own tables, copy those rows into them. If the numbers change, change them in `cfg_tracking.nss`, in the `SPELLID` and `FeatID` columns, and set the appearance of the `trk_` placeable blueprints again.
- Copy the placeable blueprints `trk_boot`, `trk_paw` and `trk_q00` to `trk_q22` from the demo module.
- The texts are rows 1 to 69 of `tracking.tlk`. In your own talk table, change the `TXT_` numbers in `cfg_tracking.nss`, the names in the tables and the names of the blueprints.
- Set `trk_leave` as the module's OnClientLeave, or call the two lines of it from yours.
- The hak replaces two shaders of the game: `fsfbpostpr` (the last full-screen pass) and `vsgrass`. A hak that has the same files must be merged with this one, or one of the effects is lost.
- The scripts set `SHADER_UNIFORM_1` to `SHADER_UNIFORM_6` of the player, as floats. Do not use the same ones for something else.
- The hak also carries `nui_skin.tml`. The game uses only one such file, so if your module has its own, copy the font entries from [Font/nui_skin.tml](Font/nui_skin.tml) into it.

## Make your own tasks

1. Put waypoints `TRK_PLACE_1`, `TRK_PLACE_2` and so on in the area of the giver, and set `TRACK_PLACES`. A task takes a free one at random. The path from the giver is found by itself and the three clues are put on it.
2. A task is ten texts in a row, from `TXT_QUEST` + 10 × task: offer, reminder, done, then name and text of each clue, then the end. Set `TRACK_QUESTS`.
3. Its clues are the blueprints `trk_q<task><clue>`, OnUsed `trk_used`. The tag of the blueprint is its model, `trk_clue0` to `trk_clue6`. For a new model add its materials to `TrackMaterials` in `lib_track.nss`.
4. `TRACK_PAW_TASKS` says which tasks have paw prints, `trk_end` what waits at the end.
5. In the giver's conversation `trk_c` and `trk_a` take the parameters `k` and `q`, as in the demo's `trk_giver`.

A task lives in local variables of the player, so it is lost when the player leaves the server.

## Good to know

- The names of creatures in the list are in the language of the server, all other texts in that of the player.
- A clue shows no name under the mouse, not even to its owner. The engine has one such setting per object, and with a name other players could find a clue they cannot see.
- The path search knows the ground of the area, not the placeables on it, so a trail may run through a wagon.

## Licence

Everything made for this project is under the MIT licence of this repository, with two exceptions:

- The font `reading.ttf` is Cormorant Garamond with 24 added signs, under the SIL Open Font License 1.1: [Font/OFL.txt](Font/OFL.txt).
- The three tables, the clue models `trk_clue0` to `trk_clue6` and the demo's village are based on files of Neverwinter Nights: Enhanced Edition and remain subject to the terms of the game.

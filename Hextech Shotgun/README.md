# Hextech Shotgun

A new ranged weapon with its own ammunition: a real base item with its own model, hold, projectile, sounds and three kinds of shells. The kind of the loaded shell decides the damage and the look of every shot.

| Shell | Damage | Extra | Shot |
|---|---|---|---|
| Hextech | electrical | none | arcs of current and hexagons |
| Fire | fire | the target burns for another 1d4 after a second | rolling flame and embers |
| Frost | cold | the target is 30% slower for 3 seconds | freezing air and splinters of ice |

The gun does 2d6, critical 20/x3, needs no feat and shoots only while you carry shells. All texts are in English and Polish through the talk table.

## What is here

| Folder | Content |
|---|---|
| [Module](Module) | `DEMO-Hextech-Shotgun.mod`, the playable demo |
| [Hak](Hak) | `tesla_rifle.hak`: everything from the folders below except scripts and texts |
| [Tlk](Tlk) | `tesla_rifle.tlk` in English (`en`) and Polish (`pl`), same row numbers |
| [Scripts](Scripts) | NWScript source, already compiled in the module |
| [Models](Models) | the gun, the shells, the shot effects and the hold of the gun |
| [Images](Images) | textures and icons |
| [Sounds](Sounds) | shot and hit of each kind |
| [2da](2da) | the eight tables, as packed in the hak |
| [Texts](Texts) | every text of the demo, English and Polish |

In file names and scripts the gun is called `tesla_rifle` and the shells are cells.

## Install

The demo needs a server with [NWNX:EE](https://github.com/nwnxee/unified) and its plugins **Events** and **Damage**. Without them, also in single player, the gun does not shoot.

1. On the server: `Module/DEMO-Hextech-Shotgun.mod` to `modules`, `Hak/tesla_rifle.hak` to `hak`, one of the `tesla_rifle.tlk` files to `tlk`.
2. Turn the plugins on with `NWNX_EVENTS_SKIP=n` and `NWNX_DAMAGE_SKIP=n`.
3. On each player's computer: the same hak, and `Tlk/en/tesla_rifle.tlk` or `Tlk/pl/tesla_rifle.tlk`. The row numbers are the same, so each player picks a language.

## In the demo

- You get the gun and 30 shells of each kind on entering. The gun is already in your hands and loaded.
- Three training dummies stand in the meadow. Attack one.
- To change the kind, put other shells in the slot of bolts.
- The chest gives more shells.

## The scripts

| Script | What it is for |
|---|---|
| `cfg_tesla.nss` | every setting |
| `lib_tesla.nss` | the gun: loading, using up shells, damage, effects, hold |
| `tesla_load.nss` | OnModuleLoad: starts the two NWNX events |
| `tesla_atk.nss`, `tesla_dec.nss` | the NWNX events: an attack is rolled, a shot leaves |
| `tesla_inv.nss` | the module's equip, unequip, acquire and unacquire events |
| `tesla_enter.nss`, `tesla_crate.nss` | demo only: hand out the gun and the shells |
| `nwnx_events.nss`, `nwnx_damage.nss` | includes of NWNX:EE, unchanged |

## Use it in your module

- Copy the scripts without the two demo ones, and the blueprints `tesla_rifle`, `tesla_cell`, `tesla_cell_fire` and `tesla_cell_cold` from the demo module.
- Set `tesla_load` as OnModuleLoad, or call `TeslaInit()` from yours. Set `tesla_inv` as the four item events, or copy its lines into yours.
- Call `TeslaPose(oPC)` when a player enters. Otherwise a player who logs in with the gun in hand holds it like a crossbow.
- NWNX has one attack script for the whole module. If you already have one, call `TeslaOnAttack(OBJECT_SELF)` from it and take `NWNX_Damage_SetAttackEventScript` out of `TeslaInit`.
- If your module has its own tables, copy these rows into them:

| Table | Rows |
|---|---|
| `baseitems` | 253 shells, 254 gun |
| `ammunitiontypes` | 36 to 38 |
| `damagetypes` | 13 to 15 |
| `iprp_damagetype` | 15 to 17, always the `damagetypes` row + 2 |
| `iprp_damagecost` | 31 |
| `iprp_ammotype` | 3 |
| `visualeffects` | 10100 to 10105 |
| `itemprops` | row 61: 1 in the column `2_Thrown` |

- If the numbers change, change them in `cfg_tesla.nss` and in the blueprints. The row of the gun must stay below 255: the server sends the weapon of a shot to the players in one byte, and above that they see no projectile.
- The texts are rows 0 to 18 of `tesla_rifle.tlk`. In your own talk table, change the numbers in the tables, in the blueprints and `TESLA_TXT_NWNX` in `cfg_tesla.nss`.
- The hak replaces `a_ba_custom.mdl`, the game's file for custom animations of player bodies, and adds five to it: `hx_ready`, `hx_shot`, `hx_carry`, `hx_idle` and `hx_idlef`. A hak that has the same file must be merged with this one.

## Good to know

- The engine knows ammunition only for its own weapons. The gun has the property of unlimited ammunition while there are shells, and the scripts take one shell for each shot.
- The flying projectile is chosen by a damage bonus of +0 on the gun, which the scripts change together with the kind of the shell. If a stack ends in the middle of a round, the last projectiles of that round may still fly in the old colour. Damage and effects are always right.
- A crossbow does not fire the shells: such a shot misses and uses none.

## Licence

Everything made for this project is under the MIT licence of this repository, with two exceptions:

- `nwnx_events.nss` and `nwnx_damage.nss` belong to NWNX:EE and are under the licence of that project.
- The tables, `a_ba_custom.mdl` and the demo's meadow are based on files of Neverwinter Nights: Enhanced Edition and remain subject to the terms of the game.

# To Do

Patrol Missions
Re-write the code so that they work on empty markers instead of objects, as the delivery points they currently reference are objects.



## Zipties
- [ ] **Ziptie - Testing**: test every button in-game (Restrain, Unrestrain, Escort, Lie Down / Stand Up, Disarm, Put in Vehicle, Pull Out), and the resets on death, respawn, jail and admin Restrain / Unrestrain.
- [ ] Icon: uses the lockpick icon for now (`icons/ico_lockpick.paa`). Add an `ico_ziptie.paa` and change `icon` in `Config_vItems.hpp`.
- [ ] Price and shops: $500 buy / $250 sell, Rebel and Gang shops, illegal (seized on jail). Adjust in `Config_vItems.hpp`.
- [ ] The target only has to stand still, like police restraints. Option: require hands up, knocked out or tazed.
- [ ] Civilians can ziptie anyone, police and medics included. Say if cops should be excluded.

## Checkpoint Builder
- [ ] **Checkpoint Builder - Testing**: camera, placing, rotating, snap, Delete, limits, exclusion zones, bank charge, items deleted when the officer leaves, admin Remove Checkpoints, ESP labels.
- [ ] Mouse look speed (hold right mouse): `CAM_SENS` at the top of `core/checkpoint/fn_cpBuilder.sqf` is a first guess. Raise / lower it if turning is too slow / fast.
- [ ] Exclusion zones: the defaults are the civ spawns, `jail_marker` and the rebel outposts. Set the real list in `Config_Checkpoints.hpp`.
- [ ] Item list and prices in `Config_Checkpoints.hpp` are first picks.

## Planting System
- [ ] **Planting - Testing**: plant each seed, the blocks (building, roof, road, water, exclusion zone, too close, too many, 10-plant limit; seed kept each time), growing out of the ground, the menu (timer, Ready Yes / No), harvest (amounts, 66% seed back, inventory full), civilian burn, police burn (reward, planter wanted), rotting, vehicles driving over plants.
- [ ] Plant objects: the thistle test classnames in `Config_Planting.hpp` (`c_Thistle_High_Dead` isn't used). Check they can be spawned and seen, then swap in real plant models.
- [ ] Drug Production (484, $1500 bounty) is the burn charge. Adjust the bounty in `crimes[]` in `Config_Master.hpp`.
- [ ] **Grow times are 15 s for testing**: set the real `growTime` per plant in `Config_Planting.hpp` (were 600 / 900 / 900).
- [ ] Plant height: rising out of the ground is off (`growDepth = 0`). If a model still sits too low / high, set its `heightOffset`.
- [ ] Planting zones: `plant_anywhere = false` needs markers `plant_zone_1`, `plant_zone_2` (or your own names in `planting_zones[]`, `Config_Master.hpp`) placed in the mission.
- [ ] First picks to adjust: grow / rot / harvest times, harvest amounts, seed prices ($1000 / $2000 / $1500 at the Drug Dealer), exclusion zones (civ spawns, police HQs, jail; now in `Config_Master.hpp`), spacing (2 m apart, 6 within 15 m), police reward share (25%).
- [ ] Seed icons reuse the drug icons. Add seed icons.
- [ ] Plants aren't saved: a restart clears them. Say if they should persist.

## House Placeables
- [x] Database: the `placeables` table (with the storage columns) is in `altislife.sql`.
- [ ] **Placeables - Testing**: place the workbench (preview follows your view, Q / E rotate, Space, Backspace), outside the house / someone else's house / limits refused (item kept), Use (placeholder message), Pick Up, relog (it comes back), leaving (it disappears), selling the house and admin Force Sale / Delete (it's deleted).
- [ ] Workbench: $7,500 at the General Market (sell $3,750), weight 10, uses the toolkit icon. Adjust in `Config_vItems.hpp`.
- [ ] Limits: no limit per house, but only one of each type (one workbench, ...).
- [ ] Headless client: placeables are loaded by the server's `fn_fetchPlayerHouses.sqf` only. If the HC ever handles logins, hook `TON_fnc_placeableFetch` there too.
- [ ] Crafting: the workbench's Use is a placeholder (`core/placeables/fn_workbenchUse.sqf`). Hook the crafting system in there (or change `onUse`).
- [ ] **Placeable storage - Testing**: workbench (100 storage): Storage button and the T key open it, items stay after a relog, the house locked blocks people without keys, Pick Up refused until empty, police Search takes illegal items. Gear (`gearStorage = 1`): untested, uncomment the ammo crate example in `Config_Placeables.hpp` and add a `placeable_ammocrate` item to try it.
- [ ] Placeable storage is separate from the house's storage box limit and is lost when the house is sold (like boxes).
- [ ] **Admin Manage Houses - Testing (placeables)**: the house list shows the placeable count, Info lists each placeable after the boxes with its storage (Virtual Items / Arma Gear), Remove Items works on them (owner online and offline), Force Sale pays for the virtual items in them.

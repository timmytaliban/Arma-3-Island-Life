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
- [x] Crafting: the workbench's Use opens the crafting menu (see Crafting below).
- [ ] **Placeable storage - Testing**: workbench (100 storage): Storage button and the T key open it, items stay after a relog, the house locked blocks people without keys, Pick Up refused until empty, police Search takes illegal items. Gear (`gearStorage = 1`): untested, uncomment the ammo crate example in `Config_Placeables.hpp` and add a `placeable_ammocrate` item to try it.
- [ ] Placeable storage is separate from the house's storage box limit and is lost when the house is sold (like boxes).
- [ ] **Admin Manage Houses - Testing (placeables)**: the house list shows the placeable count, Info lists each placeable after the boxes with its storage (Virtual Items / Arma Gear), Remove Items works on them (owner online and offline), Force Sale pays for the virtual items in them.

## Crafting (workbench)
- [ ] **Crafting - Testing**: Use on the workbench opens the menu. Tools lists the crafting tools in the Inventory (toolkit, pickaxe). Pick a recipe (Description shows have / need in green / red), Max, Craft. Progress bar counts down, the result appears in the Inventory, ingredients are used up, tools stay. Cancel stops it without using anything. Two players at one workbench. Storage (T key) open by someone else: crafting waits until it closes. Centre pane is 60 / 40 (Description / Queue).
- [ ] **Crafting - House storage**: Inventory adds up the workbench + the house's storage boxes + other placeables with storage. Craft with ingredients only in a box: they're taken from the box (workbench first), the box is saved (relog to check), the result lands in the workbench. Fill the workbench: the queue shows the red "storage full" line and waits; take something out and it carries on. Open a box (T) while crafting: red "storage open" line until it's closed.
- [ ] Recipes in `Config_Crafting.hpp` are test ones with short times (5-20 s). Replace them with the real ones.
- [ ] Workbench storage is 1000 for testing (`Config_Placeables.hpp`).
- [ ] Crafting tools: `craftingTool = 1` in `Config_vItems.hpp` (toolkit, pickaxe for now).
- [ ] Not done yet: recipe conditions (licences, levels), gear (Arma items) as ingredients or results, crafting XP / skill.
- [ ] The queue isn't saved: a server restart empties it (nothing is lost, ingredients are only used when an item is made).
- [ ] Old Tools / Ingredients columns were removed: a workbench that had items in them gets them back in its Inventory when its owner next joins (`fn_placeableFetch.sqf`). This can be removed once every workbench has loaded once.

## Police Logs
- [ ] **Police Logs - Testing**: do each action, then open Police Logs (admin menu, and Police Menu at rank 5+) and check the line: ticket (issued, paid, refused), arrest, search (person, vehicle, storage, house), break a door, taze, restrain / unrestrain, build and remove checkpoint items, book evidence (bag and interaction key), burn an illegal plant, pick up cash with the interaction key. Search box, Refresh, full details below. Rank 4 doesn't see the command.
- [ ] Rank needed: `police_logs_rank` in `Config_Master.hpp` (5).
- [ ] The last 500 lines are kept until the server restarts; the server RPT keeps them all (`[POLICE LOG]`). Not in the database.

## Evidence Vault
- [ ] **Evidence Bag - Testing** (police, sold in the police item shop): use it looking at the ground, an unlocked and a locked vehicle, a storage box, a workbench. vItems: tick, change amounts, Seize; the rest stays. Gear: a weapon with attachments and a half-used magazine, a full backpack: all arrive in the vault as they were, and what wasn't ticked is still there. Vault: T key = virtual items, inventory key = gear (gear refused for police; the trunk too once `policeTrunk = 0`). A civilian can't use the bag. Two officers seizing the same thing: only one gets it.
- [ ] **Evidence - Rewards, searches, bags**: Seize an illegal virtual item with an Evidence Bag: money in the bank. Seize one with the interaction key, and search a vehicle, a storage and a person: the items appear in the vault (if someone has it open: after they close it). Gear: a backpack / vest / uniform with things in it lists them indented under it; seize one thing out of it, then the whole backpack.
- [ ] **Before going live:** set `policeTrunk = 0` in `Config_Evidence.hpp` (police can open the vault's trunk for testing).
- [ ] The vault has no lock yet: anyone who can reach it can open it. Needs the break-in event.
- [ ] **Evidence Bag - Cash - Testing**: drop cash, use the bag on the ground: vItems lists "$500 Cash". Seize part of it (the rest stays on the ground), then all of it. It's deleted: not in the vault, no reward. Shown in the Police Logs. Try it together with an item, and two piles at once.
- [ ] Evidence Bag has a placeholder icon (small storage box).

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

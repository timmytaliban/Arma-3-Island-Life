/*
    Evidence Vault and Evidence Bags.

    The vault is the crate named "evidencebox" in the mission (at the police station). It holds virtual items
    (T key next to it) and Arma gear (its normal inventory). Police can't open either
    (policeTrunk below allows the T key for testing). How much virtual weight it holds is the vItemSpace of
    its class, I_supplyCrate_F, in Config_Vehicles.hpp. Gear seized with an Evidence Bag always fits.
    It isn't saved: a restart empties it (on purpose).

    Evidence Bag (virtual item "evidencebag", police only): using it opens a menu (dialog\evidence.hpp,
    core\cop\fn_evidenceMenu.sqf) listing what can be seized. Seizing sends it to the vault
    (server: life_server\Functions\Systems\fn_evidenceSeize.sqf).
        Looking at an unlocked vehicle, storage box or placeable: what's in it
        Anything else: what's on the ground around you
    Cash on the ground is listed with the virtual items. Seized cash is deleted: it doesn't go to the vault and pays no reward.
    Illegal virtual items pay a reward: half the sell price of every one seized (like searching a vehicle).

    Virtual items the police seize with the interaction key go to the vault too: illegal items on the ground, and
    searches of vehicles, storages and people (server: fn_evidenceStore.sqf).
*/
class Evidence {
    policeTrunk = 1;        //1 = police can open the vault's trunk (T key). FOR TESTING: set to 0 before going live
    radius = 3;             //Ground: how far around the player items / gear are found (metres)
    vehicleDistance = 7;    //Vehicles: how close you must be (metres)
    storageDistance = 5;    //Storage boxes / placeables: how close you must be (metres)
    useBag = 1;             //1 = each seizure uses up one Evidence Bag, 0 = the bag is never used up
};

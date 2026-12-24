/*
    File: Config_Planting.hpp

    Planting System. A player uses a seed (a virtual item, Y menu > Use) to plant
    it in front of them. The plant grows for growTime seconds (it can rise out of the
    ground as it grows: growDepth), then it can be harvested from the interaction menu
    (interaction key while standing next to it). It rots and disappears rotTime
    seconds after it was planted.

    Interaction menu:
        Civilians   Harvest (once grown), Burn, Exit
        Police      Burn (illegal plants only), Exit. Burning gives the officer
                    copRewardShare of the harvest's value (to the bank), and the
                    player who planted it is set wanted for the plant's wantedCharge.
        Others      Exit (information only)

    A seed can't be planted (and isn't used up) inside a building, on or right
    next to a road, in water, inside an exclusion zone (or outside the planting zones),
    overlapping another plant, or where too many plants already grow. The server checks all of it again.
    Plants can't be damaged (vehicles can't run them over). They are not saved:
    a server restart clears them.

    Client: core\planting\   Server: life_server\Functions\Systems\fn_plantPlace.sqf / fn_plantHarvest.sqf / fn_plantBurn.sqf / fn_plantLoop.sqf
*/
class Planting {
    plantTime = 3;           //Seconds to plant a seed
    burnTime = 5;            //Seconds to burn a plant
    useDistance = 3;         //How close (metres) a player has to be to a plant to open its menu
    seedReturnChance = 0.66; //Chance (0 to 1) of getting the seed back when harvesting
    copRewardShare = 0.25;   //Police burning an illegal plant get this share of the harvest's value.
                             //Value = average harvest amount x the item's sellPrice (Config_vItems.hpp). An item that can't be
                             //sold (sellPrice -1, e.g. unprocessed drugs) uses the sellPrice of its processedItem.
    maxPerPlayer = 10;       //Most plants one player can have growing at once
    growDepth = 0;           //A new plant starts this far (metres) under the ground and rises as it grows (0 = no rising: planted at full height)

    //Spacing between plants
    minSpacing = 2;          //No plant within this many metres (plants don't overlap)
    nearbyRadius = 15;       //...and no more than maxNearby plants within this many metres
    maxNearby = 6;

    roadBuffer = 3;          //Can't plant on a road, or this many metres from one

    //Where seeds can (plant_anywhere, planting_zones) and can't (planting_exclusionZones) be planted: Config_Master.hpp (Life_Settings)

    /*
        The plants.
            displayName      Plant Type in the menu: plain text or a stringtable key
            seed             The virtual item (Config_vItems.hpp) that plants it
            className        The object (CfgVehicles class) that represents the plant
            illegal          1 = illegal (police can burn it), 0 = legal
            growTime         Seconds from planting until it can be harvested
            rotTime          Seconds from planting until it rots and disappears (keep it more than growTime)
            harvestTime      Seconds the harvest takes
            harvestItems[]   What a harvest gives: {virtual item, lowest amount, highest amount} (random in between)
            harvestRequired[] Virtual items needed to harvest: {virtual item, amount, used up (1) or kept (0)}. {} = none
            wantedCharge     Crime code (Config_Master.hpp crimes[]) for the planter when police burn it ("" = none)
            heightOffset     Metres to raise (+) or lower (-) the model if it sits too low / high in the ground
    */
    class Plants {
        class marijuana {
            displayName = "STR_Plant_Marijuana";
            seed = "seed_marijuana";
            className = "b_Thistle_Thorn_Green";
            illegal = 1;
            growTime = 15;  //TESTING (was 600 / 900)
            rotTime = 2400;
            harvestTime = 10;
            harvestItems[] = {{"cannabis", 4, 8}};
            harvestRequired[] = {};
            wantedCharge = "484";
            heightOffset = 0;
        };

        class coca {
            displayName = "STR_Plant_Coca";
            seed = "seed_coca";
            className = "c_Thistle_High";
            illegal = 1;
            growTime = 15;  //TESTING (was 600 / 900)
            rotTime = 2700;
            harvestTime = 12;
            harvestItems[] = {{"cocaine_unprocessed", 3, 6}};
            harvestRequired[] = {};
            wantedCharge = "484";
            heightOffset = 0;
        };

        class poppy {
            displayName = "STR_Plant_Poppy";
            seed = "seed_poppy";
            className = "c_Thistle_Thorn_gray";
            illegal = 1;
            growTime = 15;  //TESTING (was 600 / 900)
            rotTime = 2700;
            harvestTime = 12;
            harvestItems[] = {{"heroin_unprocessed", 3, 6}};
            harvestRequired[] = {};
            wantedCharge = "484";
            heightOffset = 0;
        };
    };
};

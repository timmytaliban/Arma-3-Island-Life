/*
*    FORMAT:
*        STRING (Conditions) - Must return boolean :
*            String can contain any amount of conditions, aslong as the entire
*            string returns a boolean. This allows you to check any levels, licenses etc,
*            in any combination. For example:
*                "call life_coplevel && license_civ_someLicense"
*            This will also let you call any other function.
*/
class VirtualShops {
    //Virtual Shops
    class market {
        name = "STR_Shops_Market";
        side = "civ";
        conditions = "";
        items[] = { "waterBottle", "rabbit", "apple", "redgull", "tbacon", "pickaxe", "toolkit", "fuelFull", "peach", "storagesmall", "storagebig", "placeable_workbench", "rabbit_raw", "hen_raw", "rooster_raw", "sheep_raw", "goat_raw" };
    };

    class med_market {
        name = "STR_Shops_Market";
        side = "med";
        conditions = "";
        items[] = { "waterBottle", "rabbit", "apple", "redgull", "tbacon", "toolkit", "fuelFull", "peach", "defibrillator" };
    };

    class rebel {
        name = "STR_Shops_Rebel";
        side = "civ";
        conditions = "license_civ_rebel";
        items[] = { "waterBottle", "rabbit", "apple", "redgull", "tbacon", "lockpick", "ziptie", "pickaxe", "toolkit", "fuelFull", "peach", "boltcutter", "blastingcharge" };
    };

    class gang {
        name = "STR_Shops_Gang";
        side = "civ";
        conditions = "";
        items[] = { "waterBottle", "rabbit", "apple", "redgull", "tbacon", "lockpick", "ziptie", "pickaxe", "toolkit", "fuelFull", "peach", "boltcutter", "blastingcharge" };
    };

    class wongs {
        name = "STR_Shops_Wongs";
        side = "civ";
        conditions = "";
        items[] = { "turtle_soup", "turtle_raw" };
    };

    class coffee {
        name = "STR_Shops_Coffee";
        side = "civ";
        conditions = "";
        items[] = { "coffee", "donuts" };
    };

    class f_station_coffee {
        name = "STR_Shop_Station_Coffee";
        side = "";
        conditions = "";
        items[] = { "coffee", "donuts", "redgull", "toolkit", "fuelFull"};
    };

    class drugdealer {
        name = "STR_Shops_DrugDealer";
        side = "civ";
        conditions = "";
        items[] = { "cocaine_processed", "heroin_processed", "marijuana", "seed_marijuana", "seed_coca", "seed_poppy" };
    };

    class oil {
        name = "STR_Shops_Oil";
        side = "civ";
        conditions = "";
        items[] = { "oil_processed", "pickaxe", "fuelFull" };
    };

    class fishmarket {
        name = "STR_Shops_FishMarket";
        side = "civ";
        conditions = "";
        items[] = { "salema_raw", "salema", "ornate_raw", "ornate", "mackerel_raw", "mackerel", "tuna_raw", "tuna", "mullet_raw", "mullet", "catshark_raw", "catshark" };
    };

    class glass {
        name = "STR_Shops_Glass";
        side = "civ";
        conditions = "";
        items[] = { "glass" };
    };

    class iron  {
        name = "STR_Shops_Minerals";
        side = "civ";
        conditions = "";
        items[] = { "iron_refined", "copper_refined" };
    };

    class diamond {
        name = "STR_Shops_Diamond";
        side = "civ";
        conditions = "";
        items[] = { "diamond_uncut", "diamond_cut" };
    };

    class salt {
        name = "STR_Shops_Salt";
        side = "civ";
        conditions = "";
        items[] = { "salt_refined" };
    };

    class cement {
        name = "STR_Shops_Cement";
        side = "civ";
        conditions = "";
        items[] = { "cement" };
    };

    class gold {
        name = "STR_Shops_Gold";
        side = "civ";
        conditions = "";
        items[] = { "goldbar" };
    };

    class cop {
        name = "STR_Shops_Cop";
        side = "cop";
        conditions = "";
        items[] = { "donuts", "coffee", "spikeStrip", "waterBottle", "rabbit", "apple", "redgull", "toolkit", "fuelFull", "defusekit", "defibrillator", "evidencebag" };
    };
};

/*
*    CLASS:
*        variable = Variable Name
*        displayName = Item Name
*        weight = Item Weight
*        buyPrice = Item Buy Price
*        sellPrice = Item Sell Price
*        illegal = Illegal Item
*        edible = Item Edible (-1 = Disabled, other values = added value)
*        drinkable = Item Drinkable (-1 = Disabled, other values = added value)
*        icon = Item Icon
*        processedItem = Processed Item
*        dropModel = Object classname spawned when the item is dropped on the ground (death or Drop button). Defaults to "Land_Suitcase_F"
*        itemType = Item Type text shown in the player menu Item Info panel (plain text or a STR_ key)
*        itemTypeColour = Colour of the Item Type text: "white" (normal), "orange" (barely legal), "red" (illegal), or a hex code like "#FF0000"
*        itemDescription = Item Description shown in the player menu Item Info panel (plain text or a STR_ key)
*        craftingTool = 1: a crafting tool. Listed under Tools at a workbench: needed by recipes, never used up (Config_Crafting.hpp).
*                       Not the same as the "Tools" itemType. Leave out = 0
*/
class VirtualItems {
//Virtual Items
    class pickaxe {
        variable = "pickaxe";
        displayName = "STR_Item_Pickaxe";
        weight = 2;
        buyPrice = 750;
        sellPrice = 350;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_pickaxe.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Tools";
        itemTypeColour = "white";
        itemDescription = "Used to mine resources.";
        craftingTool = 1;
    };

    class toolkit {
        variable = "toolkit";
        displayName = "STR_Item_Toolkit";
        weight = 4;
        buyPrice = 350;
        sellPrice = 100;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "\a3\weapons_f\items\data\UI\gear_toolkit_ca.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Tools";
        itemTypeColour = "white";
        itemDescription = "Use to repair a vehicle in a pinch.";
        craftingTool = 1;
    };

    class fuelEmpty {
        variable = "fuelEmpty";
        displayName = "STR_Item_FuelE";
        weight = 2;
        buyPrice = -1;
        sellPrice = 10;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_fuelEmpty.paa";
        dropModel = "Land_CanisterFuel_F";
        itemType = "Tool";
        itemTypeColour = "white";
        itemDescription = "An empty fuel canister, can be refilled at a fuel station.";
    };

    class fuelFull {
        variable = "fuelFull";
        displayName = "STR_Item_FuelF";
        weight = 5;
        buyPrice = 850;
        sellPrice = 500;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_fuel.paa";
        dropModel = "Land_CanisterFuel_F";
        itemType = "Tools";
        itemTypeColour = "white";
        itemDescription = "Used to refuel vehicles a small amount.";
    };

    class spikeStrip {
        variable = "spikeStrip";
        displayName = "STR_Item_SpikeStrip";
        weight = 15;
        buyPrice = 2500;
        sellPrice = 1200;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_spikeStrip.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Police Gear";
        itemTypeColour = "white";
        itemDescription = "Use to disable vehicles by puncturing their tires.";
    };

    class lockpick {
        variable = "lockpick";
        displayName = "STR_Item_Lockpick";
        weight = 1;
        buyPrice = 150;
        sellPrice = 75;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_lockpick.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Contraband";
        itemTypeColour = "orange";
        itemDescription = "Use to break into vehicles and houses.";
    };

    class ziptie {
        variable = "ziptie";
        displayName = "STR_Item_Ziptie";
        weight = 1;
        buyPrice = 500;
        sellPrice = 250;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_lockpick.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Illegal Tools";
        itemTypeColour = "orange";
        itemDescription = "STR_Item_Ziptie_Desc";
    };

    class goldbar {
        variable = "goldBar";
        displayName = "STR_Item_GoldBar";
        weight = 12;
        buyPrice = -1;
        sellPrice = 95000;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_goldBar.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Contraband";
        itemTypeColour = "red";
        itemDescription = "A Gold Bar from the Federal Reserve, worth a lot of money.";
    };

    class blastingcharge {
        variable = "blastingCharge";
        displayName = "STR_Item_BCharge";
        weight = 15;
        buyPrice = 35000;
        sellPrice = 10000;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_blastingCharge.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Illegal Tools";
        itemTypeColour = "red";
        itemDescription = "An explosive charge to break into the Federsal Reserve Vault";
    };

    class boltcutter {
        variable = "boltCutter";
        displayName = "STR_Item_BCutter";
        weight = 5;
        buyPrice = 7500;
        sellPrice = 1000;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_boltCutter.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Illegal Tools";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class defusekit {
        variable = "defuseKit";
        displayName = "STR_Item_DefuseKit";
        weight = 2;
        buyPrice = 2500;
        sellPrice = 2000;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_defuseKit.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Police Gear";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    //Police only: opens the seize menu (Config_Evidence.hpp)
    class evidencebag {
        variable = "evidenceBag";
        displayName = "STR_Item_EvidenceBag";
        weight = 1;
        buyPrice = 100;
        sellPrice = 50;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_storageSmall.paa"; //Same as the small storage box for now
        dropModel = "Land_Suitcase_F";
        itemType = "Police Gear";
        itemTypeColour = "white";
        itemDescription = "Seizes items from the ground, a vehicle or a storage and sends them to the Evidence Vault. Police only.";
    };

    class storagesmall {
        variable = "storageSmall";
        displayName = "STR_Item_StorageBS";
        weight = 5;
        buyPrice = 75000;
        sellPrice = 50000;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_storageSmall.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Home Items";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class storagebig {
        variable = "storageBig";
        displayName = "STR_Item_StorageBL";
        weight = 10;
        buyPrice = 150000;
        sellPrice = 125000;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_storageBig.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Home Items";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class cellphone {
        variable = "cellphone";
        displayName = "STR_Item_Cellphone";
        weight = 0;
        buyPrice = 1000;
        sellPrice = 500;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "\a3\weapons_f\items\data\UI\gear_toolkit_ca.paa";
        dropModel = "Land_MobilePhone_smart_F";
        itemType = "Tools";
        itemTypeColour = "white";
        itemDescription = "Allows you to text other players.";
    };

//Mined Items
    class oil_unprocessed {
        variable = "oilUnprocessed";
        displayName = "STR_Item_OilU";
        weight = 7;
        buyPrice = -1;
        sellPrice = -1;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_oilUnprocessed.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Raw Oil. Can be refined at the Oil Refinery.";
    };

    class oil_processed {
        variable = "oilProcessed";
        displayName = "STR_Item_OilP";
        weight = 6;
        buyPrice = -1;
        sellPrice = 3200;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_oilProcessed.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Can be sold at the Oil Trader";
    };

    class copper_unrefined {
        variable = "copperUnrefined";
        displayName = "STR_Item_CopperOre";
        weight = 4;
        buyPrice = -1;
        sellPrice = -1;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_copperOre.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class copper_refined {
        variable = "copperRefined";
        displayName = "STR_Item_CopperIngot";
        weight = 3;
        buyPrice = -1;
        sellPrice = 1500;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_copper.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class iron_unrefined {
        variable = "ironUnrefined";
        displayName = "STR_Item_IronOre";
        weight = 5;
        buyPrice = -1;
        sellPrice = -1;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_ironOre.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class iron_refined {
        variable = "ironRefined";
        displayName = "STR_Item_IronIngot";
        weight = 3;
        buyPrice = -1;
        sellPrice = 3200;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_iron.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class salt_unrefined {
        variable = "saltUnrefined";
        displayName = "STR_Item_Salt";
        weight = 3;
        buyPrice = -1;
        sellPrice = -1;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_saltUnprocessed.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class salt_refined {
        variable = "saltRefined";
        displayName = "STR_Item_SaltR";
        weight = 1;
        buyPrice = -1;
        sellPrice = 1450;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_saltProcessed.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class sand {
        variable = "sand";
        displayName = "STR_Item_Sand";
        weight = 3;
        buyPrice = -1;
        sellPrice = -1;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_sand.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class glass {
        variable = "glass";
        displayName = "STR_Item_Glass";
        weight = 1;
        buyPrice = -1;
        sellPrice = 1450;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_glass.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class diamond_uncut {
        variable = "diamondUncut";
        displayName = "STR_Item_DiamondU";
        weight = 4;
        buyPrice = -1;
        sellPrice = 750;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_diamondUncut.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class diamond_cut {
        variable = "diamondCut";
        displayName = "STR_Item_DiamondC";
        weight = 2;
        buyPrice = -1;
        sellPrice = 2000;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_diamondCut.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class rock {
        variable = "rock";
        displayName = "STR_Item_Rock";
        weight = 6;
        buyPrice = -1;
        sellPrice = -1;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_rock.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class cement {
        variable = "cement";
        displayName = "STR_Item_CementBag";
        weight = 5;
        buyPrice = -1;
        sellPrice = 1950;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_cement.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

//Drugs
    //Drink
    class redgull {
        variable = "redgull";
        displayName = "STR_Item_RedGull";
        weight = 1;
        buyPrice = 1500;
        sellPrice = 200;
        illegal = false;
        edible = -1;
        drinkable = 50;
        icon = "icons\ico_redgull.paa";
        dropModel = "Land_Can_V3_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class coffee {
        variable = "coffee";
        displayName = "STR_Item_Coffee";
        weight = 1;
        buyPrice = 10;
        sellPrice = 5;
        illegal = false;
        edible = -1;
        drinkable = 50;
        icon = "icons\ico_coffee.paa";
        dropModel = "Land_Tableware_01_cup_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Drink to restore some of your thirst";
    };

    class waterBottle {
        variable = "waterBottle";
        displayName = "STR_Item_WaterBottle";
        weight = 1;
        buyPrice = 10;
        sellPrice = 5;
        illegal = false;
        edible = -1;
        drinkable = 75;
        icon = "icons\ico_waterBottle.paa";
        dropModel = "Land_WaterBottle_01_full_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Drink to restore most of your thirst";
    };

//Food
    class apple {
        variable = "apple";
        displayName = "STR_Item_Apple";
        weight = 1;
        buyPrice = 65;
        sellPrice = 50;
        illegal = false;
        edible = 10;
        drinkable = -1;
        icon = "icons\ico_apple.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class peach {
        variable = "peach";
        displayName = "STR_Item_Peach";
        weight = 1;
        buyPrice = 68;
        sellPrice = 55;
        illegal = false;
        edible = 10;
        drinkable = -1;
        icon = "icons\ico_peach.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class tbacon {
        variable = "tbacon";
        displayName = "STR_Item_TBacon";
        weight = 1;
        buyPrice = 75;
        sellPrice = 25;
        illegal = false;
        edible = 40;
        drinkable = -1;
        icon = "icons\ico_tBacon.paa";
        dropModel = "Land_TacticalBacon_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class donuts {
        variable = "donuts";
        displayName = "STR_Item_Donuts";
        weight = 1;
        buyPrice = 120;
        sellPrice = 60;
        illegal = false;
        edible = 30;
        drinkable = -1;
        icon = "icons\ico_donuts.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class rabbit_raw {
        variable = "rabbitRaw";
        displayName = "STR_Item_RabbitRaw";
        weight = 2;
        buyPrice = -1;
        sellPrice = 95;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_rabbitRaw.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class rabbit {
        variable = "rabbit";
        displayName = "STR_Item_Rabbit";
        weight = 1;
        buyPrice = 150;
        sellPrice = 115;
        illegal = false;
        edible = 20;
        drinkable = -1;
        icon = "icons\ico_rabbit.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class salema_raw {
        variable = "salemaRaw";
        displayName = "STR_Item_SalemaRaw";
        weight = 2;
        buyPrice = -1;
        sellPrice = 45;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_salemaRaw.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class salema {
        variable = "salema";
        displayName = "STR_Item_Salema";
        weight = 1;
        buyPrice = 75;
        sellPrice = 55;
        illegal = false;
        edible = 30;
        drinkable = -1;
        icon = "icons\ico_cookedFish.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class ornate_raw {
        variable = "ornateRaw";
        displayName = "STR_Item_OrnateRaw";
        weight = 2;
        buyPrice = -1;
        sellPrice = 40;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_ornateRaw.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class ornate {
        variable = "ornate";
        displayName = "STR_Item_Ornate";
        weight = 1;
        buyPrice = 175;
        sellPrice = 150;
        illegal = false;
        edible = 25;
        drinkable = -1;
        icon = "icons\ico_cookedFish.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class mackerel_raw {
        variable = "mackerelRaw";
        displayName = "STR_Item_MackerelRaw";
        weight = 4;
        buyPrice = -1;
        sellPrice = 175;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_mackerelRaw.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class mackerel {
        variable = "mackerel";
        displayName = "STR_Item_Mackerel";
        weight = 2;
        buyPrice = 250;
        sellPrice = 200;
        illegal = false;
        edible = 30;
        drinkable = -1;
        icon = "icons\ico_cookedFish.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class tuna_raw {
        variable = "tunaRaw";
        displayName = "STR_Item_TunaRaw";
        weight = 6;
        buyPrice = -1;
        sellPrice = 700;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_tunaRaw.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class tuna {
        variable = "tuna";
        displayName = "STR_Item_Tuna";
        weight = 3;
        buyPrice = 1250;
        sellPrice = 1000;
        illegal = false;
        edible = 100;
        drinkable = -1;
        icon = "icons\ico_cookedFish.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class mullet_raw {
        variable = "mulletRaw";
        displayName = "STR_Item_MulletRaw";
        weight = 4;
        buyPrice = -1;
        sellPrice = 250;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_mulletRaw.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class mullet {
        variable = "mullet";
        displayName = "STR_Item_Mullet";
        weight = 2;
        buyPrice = 600;
        sellPrice = 400;
        illegal = false;
        edible = 80;
        drinkable = -1;
        icon = "icons\ico_cookedFish.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class catshark_raw {
        variable = "catsharkRaw";
        displayName = "STR_Item_CatSharkRaw";
        weight = 6;
        buyPrice = -1;
        sellPrice = 300;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_catsharkRaw.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class catshark {
        variable = "catshark";
        displayName = "STR_Item_CatShark";
        weight = 3;
        buyPrice = 750;
        sellPrice = 500;
        illegal = false;
        edible = 100;
        drinkable = -1;
        icon = "icons\ico_cookedFish.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class turtle_raw {
        variable = "turtleRaw";
        displayName = "STR_Item_TurtleRaw";
        weight = 6;
        buyPrice = -1;
        sellPrice = 3000;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_turtleRaw.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class turtle_soup {
        variable = "turtleSoup";
        displayName = "STR_Item_TurtleSoup";
        weight = 2;
        buyPrice = 1000;
        sellPrice = 750;
        illegal = false;
        edible = 100;
        drinkable = -1;
        icon = "icons\ico_turtleSoup.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class hen_raw {
        variable = "henRaw";
        displayName = "STR_Item_HenRaw";
        weight = 1;
        buyPrice = -1;
        sellPrice = 65;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_wholeChickenRaw.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class hen {
        variable = "hen";
        displayName = "STR_Item_Hen";
        weight = 1;
        buyPrice = 115;
        sellPrice = 85;
        illegal = false;
        edible = 65;
        drinkable = -1;
        icon = "icons\ico_wholeChicken.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class rooster_raw {
        variable = "roosterRaw";
        displayName = "STR_Item_RoosterRaw";
        weight = 1;
        buyPrice = -1;
        sellPrice = 65;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_chickenDrumstickRaw.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class rooster {
        variable = "rooster";
        displayName = "STR_Item_Rooster";
        weight = 115;
        buyPrice = 90;
        sellPrice = 85;
        illegal = false;
        edible = 45;
        drinkable = -1;
        icon = "icons\ico_chickenDrumstick.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class sheep_raw {
        variable = "sheepRaw";
        displayName = "STR_Item_SheepRaw";
        weight = 2;
        buyPrice = -1;
        sellPrice = 95;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_lambChopRaw.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class sheep {
        variable = "sheep";
        displayName = "STR_Item_Sheep";
        weight = 2;
        buyPrice = 155;
        sellPrice = 115;
        illegal = false;
        edible = 100;
        drinkable = -1;
        icon = "icons\ico_lambChop.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class goat_raw {
        variable = "goatRaw";
        displayName = "STR_Item_GoatRaw";
        weight = 2;
        buyPrice = -1;
        sellPrice = 115;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_muttonLegRaw.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Resource";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };

    class goat {
        variable = "goat";
        displayName = "STR_Item_Goat";
        weight = 2;
        buyPrice = 175;
        sellPrice = 135;
        illegal = false;
        edible = 100;
        drinkable = -1;
        icon = "icons\ico_muttonLeg.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Food";
        itemTypeColour = "white";
        itemDescription = "Item Description";
    };
// Medical
    class bandage {
        variable = "bandage";
        displayName = "STR_Item_Bandage";
        weight = 1;
        buyPrice = 175;
        sellPrice = 135;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "\a3\weapons_f\items\data\UI\gear_toolkit_ca.paa";
        dropModel = "Land_Bandage_F";
        itemType = "Medical";
        itemTypeColour = "white";
        itemDescription = "Use to heal yourself 20% of your health. Does not fix broken arms or legs.";
    };

    class painkillers {
        variable = "painkillers";
        displayName = "STR_Item_Painkillers";
        weight = 1;
        buyPrice = 175;
        sellPrice = 135;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "\a3\weapons_f\items\data\UI\gear_toolkit_ca.paa";
        dropModel = "Land_PainKillers_F";
        itemType = "Medical";
        itemTypeColour = "white";
        itemDescription = "Use to heal your arms and legs.";
    };

    class medkit {
        variable = "medkit";
        displayName = "STR_Item_Medkit";
        weight = 2;
        buyPrice = 350;
        sellPrice = 270;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "\a3\weapons_f\items\data\UI\gear_toolkit_ca.paa";
        dropModel = "Land_FirstAidKit_01_closed_F";
        itemType = "Medical";
        itemTypeColour = "white";
        itemDescription = "Use to fully heal yourself. Contains bandages and painkillers.";
    };

    class defibrillator {
        variable = "defibrillator";
        displayName = "STR_Item_Defibrillator";
        weight = 4;
        buyPrice = 900;
        sellPrice = 450;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_defibrillator.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Medical";
        itemTypeColour = "white";
        itemDescription = "Used to revive players";
    };
// Drugs
    class vitamins {
        variable = "vitamins";
        buff = "vitamins"; //Config_Buffs.hpp
        displayName = "STR_Item_Vitamins";
        weight = 1;
        buyPrice = 175;
        sellPrice = 135;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "\a3\weapons_f\items\data\UI\gear_toolkit_ca.paa";
        dropModel = "Land_VitaminBottle_F";
        itemType = "Medical";
        itemTypeColour = "white";
        itemDescription = "Use to get a small buff to sprinting and weapon sway that lasts 10 minutes.";
    };

    class steroids {
        variable = "steroids";
        buff = "steroids"; //Config_Buffs.hpp
        displayName = "STR_Item_Steroids";
        weight = 1;
        buyPrice = 175;
        sellPrice = 135;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "\a3\weapons_f\items\data\UI\gear_toolkit_ca.paa";
        dropModel = "Land_Antimalaricum_01_F";
        itemType = "Medical";
        itemTypeColour = "yellow";
        itemDescription = "Use to get a moderate buff to sprinting and weapon sway that lasts 5 minutes. Has some health risks. Can also be used to make meth. Illegal in large quantities.";
    };

    class heroin_unprocessed {
        variable = "heroinUnprocessed";
        displayName = "STR_Item_HeroinU";
        weight = 6;
        buyPrice = -1;
        sellPrice = -1;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_heroinUnprocessed.paa";
        processedItem = "heroin_processed";
        dropModel = "Land_Suitcase_F";
        itemType = "Drugs";
        itemTypeColour = "red";
        itemDescription = "Item Description";
    };

    class heroin_processed {
        variable = "heroinProcessed";
        buff = "heroin"; //Config_Buffs.hpp
        displayName = "STR_Item_HeroinP";
        weight = 4;
        buyPrice = 3500;
        sellPrice = 2560;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_heroinProcessed.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Drugs";
        itemTypeColour = "red";
        itemDescription = "Item Description";
    };

    class cannabis {
        variable = "cannabis";
        displayName = "STR_Item_Cannabis";
        weight = 4;
        buyPrice = -1;
        sellPrice = -1;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_cannabis.paa";
        processedItem = "marijuana";
        dropModel = "Land_Suitcase_F";
        itemType = "Drugs";
        itemTypeColour = "red";
        itemDescription = "Item Description";
    };

    class marijuana {
        variable = "marijuana";
        buff = "marijuana"; //Config_Buffs.hpp
        displayName = "STR_Item_Marijuana";
        weight = 3;
        buyPrice = 2800;
        sellPrice = 2350;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_marijuana.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Drugs";
        itemTypeColour = "red";
        itemDescription = "Item Description";
    };

    class cocaine_unprocessed {
        variable = "cocaineUnprocessed";
        displayName = "STR_Item_CocaineU";
        weight = 6;
        buyPrice = -1;
        sellPrice = -1;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_cocaineUnprocessed.paa";
        processedItem = "cocaine_processed";
        dropModel = "Land_Suitcase_F";
        itemType = "Drugs";
        itemTypeColour = "red";
        itemDescription = "Item Description";
    };

    class cocaine_processed {
        variable = "cocaineProcessed";
        buff = "cocaine"; //Config_Buffs.hpp
        displayName = "STR_Item_CocaineP";
        weight = 4;
        buyPrice = -1;
        sellPrice = 5000;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_cocaineProcessed.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Drugs";
        itemTypeColour = "red";
        itemDescription = "Item Description";
    };

    //Planting System seed (Config_Planting.hpp): Use it to plant
    class seed_marijuana {
        variable = "seedMarijuana";
        displayName = "STR_Item_SeedMarijuana";
        weight = 1;
        buyPrice = 1000;
        sellPrice = 250;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_cannabis.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Drugs";
        itemTypeColour = "red";
        itemDescription = "STR_Item_Seed_Desc";
    };

    //Planting System seed (Config_Planting.hpp): Use it to plant
    class seed_coca {
        variable = "seedCoca";
        displayName = "STR_Item_SeedCoca";
        weight = 1;
        buyPrice = 2000;
        sellPrice = 500;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_cocaineUnprocessed.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Drugs";
        itemTypeColour = "red";
        itemDescription = "STR_Item_Seed_Desc";
    };

    //Planting System seed (Config_Planting.hpp): Use it to plant
    class seed_poppy {
        variable = "seedPoppy";
        displayName = "STR_Item_SeedPoppy";
        weight = 1;
        buyPrice = 1500;
        sellPrice = 400;
        illegal = true;
        edible = -1;
        drinkable = -1;
        icon = "icons\ico_heroinUnprocessed.paa";
        dropModel = "Land_Suitcase_F";
        itemType = "Drugs";
        itemTypeColour = "red";
        itemDescription = "STR_Item_Seed_Desc";
    };

    //House Placeables (Config_Placeables.hpp): Use it inside a house you own to place it
    class placeable_workbench {
        variable = "placeableWorkbench";
        displayName = "STR_Item_PlaceWorkbench";
        weight = 10;
        buyPrice = 7500;
        sellPrice = 3750;
        illegal = false;
        edible = -1;
        drinkable = -1;
        icon = "\a3\weapons_f\items\data\UI\gear_toolkit_ca.paa"; //Same as the toolkit for now
        dropModel = "Land_Suitcase_F";
        itemType = "Furniture";
        itemTypeColour = "white";
        itemDescription = "STR_Item_PlaceWorkbench_Desc";
    };
};

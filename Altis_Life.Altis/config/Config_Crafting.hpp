/*
    Crafting (House Placeables with crafting = 1 in Config_Placeables.hpp, e.g. the workbench).

    The workbench menu (dialog\workbench.hpp, core\placeables\fn_craftMenu.sqf):
        Inventory     The workbench's storage (the same storage as its Storage button / T key)
        > and <       Move the amount in the box between Inventory and Tools / Ingredients.
                      Crafting tools (craftingTool = 1 in Config_vItems.hpp) go to Tools, anything else to Ingredients
        Tools         Needed by a recipe, never used up
        Ingredients   Used up by crafting
        Recipe Book   Every recipe, by category (both alphabetical)
        Description   The selected recipe: what it needs, what it makes, how long it takes. Craft adds it to the queue
        Queue         What's being crafted (progress bar) and what's waiting. Cancel removes the selected entry

    How crafting works (server: life_server\Functions\Housing\fn_craft.sqf / fn_craftLoop.sqf):
        1. Craft: the server checks the tools and ingredients are there for the whole amount, and adds it to the queue.
        2. Each item takes the recipe's time. Nothing is used up while it's being made.
        3. When the time is up, the server checks the tools and ingredients are still there and the result fits in
           the storage. If so, it takes the ingredients, puts the result in the Inventory and saves the workbench.
           If not, that queue entry stops (and the player is told why).
        So a server crash or restart during crafting loses nothing: the ingredients are only taken when an item is made.
        Tools, ingredients and the Inventory all count towards the workbench's storage space.

    Recipes:
        displayName   Name (plain text or a stringtable key)
        description   Description (plain text or a stringtable key)
        category      Recipe Book header it's listed under
        time          Seconds to make one
        tools[]       {{"virtual item", amount}, ...} Needed, not used up. Must be crafting tools (craftingTool = 1)
        ingredients[] {{"virtual item", amount}, ...} Used up, per item made
        result[]      {"virtual item", amount} What one craft makes (goes into the workbench's Inventory)

    Virtual items only for now. Times are short for testing.
*/
class Crafting {
    maxQueue = 10;      //Most entries in one workbench's queue
    maxAmount = 100;    //Most of one recipe in one queue entry

    class Recipes {
        //--- Building
        class cement {
            displayName = "Cement Bag";
            description = "Crush rock and mix it with sand into a bag of cement.";
            category = "Building";
            time = 15;
            tools[] = {{"pickaxe",1}};
            ingredients[] = {{"rock",2},{"sand",1}};
            result[] = {"cement",2};
        };

        class glass {
            displayName = "Glass";
            description = "Melt sand down into a sheet of glass.";
            category = "Building";
            time = 10;
            tools[] = {};
            ingredients[] = {{"sand",2}};
            result[] = {"glass",1};
        };

        //--- Food
        class turtle_soup {
            displayName = "Turtle Soup";
            description = "A hearty soup. Not exactly legal to make.";
            category = "Food";
            time = 8;
            tools[] = {};
            ingredients[] = {{"turtle_raw",1},{"waterBottle",1}};
            result[] = {"turtle_soup",1};
        };

        class salt {
            displayName = "Refined Salt";
            description = "Clean raw salt up for selling or cooking.";
            category = "Food";
            time = 6;
            tools[] = {};
            ingredients[] = {{"salt_unrefined",2}};
            result[] = {"salt_refined",1};
        };

        //--- Jewellery
        class diamond_cut {
            displayName = "Cut Diamond";
            description = "Cut a rough diamond into a polished stone.";
            category = "Jewellery";
            time = 12;
            tools[] = {{"pickaxe",1},{"toolkit",1}};
            ingredients[] = {{"diamond_uncut",1}};
            result[] = {"diamond_cut",1};
        };

        //--- Tools
        class boltcutter {
            displayName = "Bolt Cutter";
            description = "Heavy cutters for locks and fences.";
            category = "Tools";
            time = 20;
            tools[] = {{"toolkit",1}};
            ingredients[] = {{"iron_refined",3},{"copper_refined",1}};
            result[] = {"boltcutter",1};
        };

        class lockpick {
            displayName = "Lockpick";
            description = "A small bent piece of iron. Opens more than it should.";
            category = "Tools";
            time = 10;
            tools[] = {{"toolkit",1}};
            ingredients[] = {{"iron_refined",1}};
            result[] = {"lockpick",1};
        };

        class ziptie {
            displayName = "Zip Ties";
            description = "Plastic ties made from processed oil.";
            category = "Tools";
            time = 5;
            tools[] = {};
            ingredients[] = {{"oil_processed",1}};
            result[] = {"ziptie",3};
        };
    };
};

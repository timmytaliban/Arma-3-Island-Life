/*
    File: Config_Placeables.hpp

    House Placeables. Objects a player places inside a house they own, from a
    virtual item (Y menu > Use). They're saved in the database (table
    `placeables`), appear when the owner joins and are removed from the world
    when they leave, like storage boxes. Selling the house deletes them.

    Placing: a preview stands on the floor in front of you. Q / E rotate it,
    Space places it, Backspace cancels. Walking and turning still work.
    It must be inside a house you own (not just have keys to), on its floor.
    No limit on how many a house holds, but only one of each type (one workbench, ...).

    Interaction key on a placed object: its menu.
        Use        Runs its onUse (what the object does: future systems hook in here,
                   e.g. the workbench will open crafting)
        Storage    Its virtual item storage (storage > 0). Also the T key next to it
        Gear       Its gear inventory (gearStorage = 1). Also the normal inventory key
        Pick Up    Owner only, once its storage is empty: back to the inventory
        Police get Search (its virtual storage, for illegal items, like a storage box)
        Close

    Client: core\placeables\   Server: life_server\Functions\Housing\fn_placeable*.sqf
    Database: altislife.sql (table placeables)
*/
class Placeables {
    rotateStep = 15;       //Degrees Q / E turn the preview

    /*
        The objects.
            displayName  Name in the menus: plain text or a stringtable key
            item         The virtual item (Config_vItems.hpp) that places it, and that Pick Up gives back
            className    The object (CfgVehicles class)
            useText      The Use button's text (stringtable key or text). "" = no Use button
            onUse        Code run by Use (_this = the object). Hook a system in here
            storage      Virtual item storage: weight it holds (like a storage box's vItemSpace). 0 = none
            crafting     1 = a crafting station: Tools / Ingredients columns, saved with it (Config_Crafting.hpp)
            gearStorage  1 = also holds gear (weapons, clothes, magazines) in its normal inventory.
                         Only for objects that have gear space in Arma (ammo crates, lockers...): 0 for anything else
    */
    class Objects {
        class workbench {
            displayName = "STR_Place_Workbench";
            item = "placeable_workbench";
            className = "Land_Workbench_01_F";
            useText = "STR_Place_UseWorkbench";
            onUse = "[_this] call life_fnc_workbenchUse;";
            storage = 1000; //1000 for testing
            crafting = 1;   //Its Use opens the crafting menu (Config_Crafting.hpp)
            gearStorage = 0;
        };

        //Example with gear storage (an ammo crate; uncomment and add a placeable_ammocrate virtual item to use it):
        //class ammocrate {
        //    displayName = "Ammo Crate";
        //    item = "placeable_ammocrate";
        //    className = "Box_NATO_Ammo_F";
        //    useText = "";
        //    onUse = "";
        //    storage = 50;
        //    gearStorage = 1;
        //};
    };
};

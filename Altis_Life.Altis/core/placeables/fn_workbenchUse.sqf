/*
    File: fn_workbenchUse.sqf

    Description:
    House Placeables: the workbench's Use (Config_Placeables.hpp onUse).
    Opens the crafting menu (fn_craftMenu.sqf, recipes in Config_Crafting.hpp).
    The interaction menu only offers Use to the owner and people with the house's keys.

    PARAMETERS:
        0: OBJECT - The workbench
*/
params [["_bench",objNull,[objNull]]];
if (isNull _bench) exitWith {};

["open",_bench] call life_fnc_craftMenu;

/*
    File: fn_workbenchUse.sqf

    Description:
    House Placeables: the workbench's Use (Config_Placeables.hpp onUse).
    Not connected to anything yet: this is where the crafting system will open.

    PARAMETERS:
        0: OBJECT - The workbench
*/
params [["_bench",objNull,[objNull]]];
if (isNull _bench) exitWith {};

hint localize "STR_Place_WorkbenchSoon";

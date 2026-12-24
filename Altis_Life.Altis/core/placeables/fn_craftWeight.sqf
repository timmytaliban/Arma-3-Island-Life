/*
    File: fn_craftWeight.sqf

    Description:
    Crafting: the weight of a list of virtual items (Config_vItems.hpp weight x amount).
    Used for the workbench's storage space: Inventory + Tools + Ingredients
    (fn_vehicleWeight.sqf, server fn_craft.sqf / fn_craftLoop.sqf).

    PARAMETERS:
        0: ARRAY - [[virtual item, amount], ...]

    RETURNS:
        NUMBER
*/
params [["_list",[],[[]]]];
private _w = 0;
{
    if (_x isEqualType [] && {count _x >= 2} && {(_x select 1) isEqualType 0}) then {
        _w = _w + ((getNumber (missionConfigFile >> "VirtualItems" >> (_x select 0) >> "weight")) * (_x select 1));
    };
} forEach _list;
_w

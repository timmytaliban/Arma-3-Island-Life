/*
    File: fn_craftStock.sqf

    Description:
    Crafting: everything in a list of storages, added together
    (the workbench's Inventory: fn_craftSources.sqf).

    PARAMETERS:
        0: ARRAY - Storages (objects with a "Trunk" [[[item, amount], ...], weight])

    RETURNS:
        ARRAY - [[virtual item, amount], ...]
*/
params [["_sources",[],[[]]]];
private _all = [];
{
    {
        if (_x isEqualType [] && {count _x >= 2} && {(_x select 0) isEqualType ""} && {(_x select 1) isEqualType 0} && {(_x select 1) > 0}) then {
            _all = [_all,_x select 0,_x select 1] call life_fnc_craftList;
        };
    } forEach ((_x getVariable ["Trunk",[[],0]]) param [0,[]]);
} forEach _sources;
_all

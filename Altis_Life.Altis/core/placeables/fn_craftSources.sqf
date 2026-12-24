/*
    File: fn_craftSources.sqf

    Description:
    Crafting (Config_Crafting.hpp): the storages a workbench crafts from. The
    workbench first, then every other virtual item storage of the house it's in:
    storage boxes (the house's "containers") and placeables with storage
    (the house's "placeables", Config_Placeables.hpp storage > 0).
    Ingredients are taken in this order; crafted items only go in the workbench.
    Used by the workbench menu (fn_craftMenu.sqf) and the server (fn_craft.sqf / fn_craftLoop.sqf).

    PARAMETERS:
        0: OBJECT - The workbench

    RETURNS:
        ARRAY - [workbench, storage, ...] ([] if the workbench is gone)
*/
params [["_bench",objNull,[objNull]]];
if (isNull _bench) exitWith {[]};

private _out = [_bench];
private _houses = nearestObjects [_bench,["House"],50];
private _i = _houses findIf {_bench in (_x getVariable ["placeables",[]])};
if (_i < 0) exitWith {_out};
private _house = _houses select _i;

{
    if (!isNull _x && {!(_x in _out)} && {!isNil {_x getVariable "Trunk"}}) then {_out pushBack _x;};
} forEach (_house getVariable ["containers",[]]);
{
    if (!isNull _x && {!(_x in _out)}) then {
        private _type = (_x getVariable ["life_placeable",[]]) param [1,""];
        if ((getNumber (missionConfigFile >> "Placeables" >> "Objects" >> _type >> "storage")) > 0) then {_out pushBack _x;};
    };
} forEach (_house getVariable ["placeables",[]]);
_out

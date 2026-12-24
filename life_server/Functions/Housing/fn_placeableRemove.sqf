#include "\life_server\script_macros.hpp"
/*
    File: fn_placeableRemove.sqf

    Description:
    House Placeables: the owner picks one up (client: core\placeables\fn_placeableMenu.sqf).
    Only when its storage (virtual items, gear, and a workbench's Tools / Ingredients) is empty. Deletes it from the world
    and the database; the player's game gets the item back
    (life_fnc_placeableResult).

    PARAMETERS:
        0: OBJECT - The player
        1: OBJECT - The placeable
*/
params [["_unit",objNull,[objNull]],["_obj",objNull,[objNull]]];

if (isNull _unit || {!isPlayer _unit} || {!alive _unit}) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _unit))}) exitWith {};
private _owner = owner _unit;
private _fnc_fail = {
    params ["_key"];
    ["remove",false,_key,"",""] remoteExecCall ["life_fnc_placeableResult",_owner];
};

private _data = _obj getVariable ["life_placeable",[]];
if (isNull _obj || {_data isEqualTo []}) exitWith {["STR_Place_Gone"] call _fnc_fail;};
_data params ["_id","_type","_ownerUid","_ownerName"];
private _uid = getPlayerUID _unit;
if !(_ownerUid isEqualTo _uid) exitWith {["STR_Place_NotYours"] call _fnc_fail;};
if ((_unit distance _obj) > 6) exitWith {["STR_Place_Gone"] call _fnc_fail;};
private _typeCfg = missionConfigFile >> "Placeables" >> "Objects" >> _type;
//Only when its storage is empty (nothing is lost)
private _hasItems = count ((_obj getVariable ["Trunk",[[],0]]) param [0,[]]) > 0;
private _hasGear = (getNumber (_typeCfg >> "gearStorage")) isEqualTo 1 && {([getItemCargo _obj,getMagazineCargo _obj,getWeaponCargo _obj,getBackpackCargo _obj] findIf {count (_x param [0,[]]) > 0}) > -1};
private _hasCraft = ((_obj getVariable ["life_craft_slots",[[],[]]]) findIf {count _x > 0}) > -1;
if (_hasItems || {_hasGear} || {_hasCraft}) exitWith {["STR_Place_NotEmpty"] call _fnc_fail;};
private _name = getText (_typeCfg >> "displayName");
if (isLocalized _name) then {_name = localize _name;};

//Gone from the world first, so it can't be picked up twice
_obj setVariable ["life_placeable",[],true];
private _house = nearestObject [_obj,"House"];
private _posText = format ["[%1]",((getPosATL _obj) apply {_x toFixed 3}) joinString ","];
_house setVariable ["placeables",(_house getVariable ["placeables",[]]) select {!isNull _x && {!(_x isEqualTo _obj)}},true];
life_placeables = (missionNamespace getVariable ["life_placeables",[]]) select {!isNull _x && {!(_x isEqualTo _obj)}};
deleteVehicle _obj;

["remove",true,"STR_Place_PickedUp",_name,getText (_typeCfg >> "item")] remoteExecCall ["life_fnc_placeableResult",_owner];

//The database (placed so recently its id wasn't read back yet: by owner and position)
private _query = if (_id isEqualType 0 && {_id > -1}) then {
    format ["DELETE FROM placeables WHERE id='%1' AND pid='%2'",_id,_uid]
} else {
    format ["DELETE FROM placeables WHERE pid='%1' AND pos='%2'",_uid,_posText]
};
[_query,1] call DB_fnc_asyncCall;
diag_log format ["[PLACEABLES] %1 (%2) picked up %3 (id %4)",_ownerName,_uid,_type,_id];

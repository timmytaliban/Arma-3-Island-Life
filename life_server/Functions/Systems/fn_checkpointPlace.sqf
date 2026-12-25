#include "\life_server\script_macros.hpp"
/*
    File: fn_checkpointPlace.sqf

    Description:
    Police Checkpoint Builder: places one item for an officer (client:
    core\checkpoint\fn_cpBuilder.sqf). Everything is checked again here:
    police rank (database), the item, the officer's limit, distance from the
    officer and the building exclusion zones (mission Config_Checkpoints.hpp).
    The item is created for everyone and added to life_cp_objects (shared with
    every client: [object, ...]). Each item has "life_cp" = [owner UID, owner name, item name].
    The officer's game takes the price from their bank once it's placed (life_fnc_cpResult).

    PARAMETERS:
        0: OBJECT - The officer
        1: STRING - Item (class in Checkpoints >> Items)
        2: ARRAY  - Position (ASL)
        3: ARRAY  - vectorDir
        4: ARRAY  - vectorUp
*/
params [
    ["_unit",objNull,[objNull]],
    ["_item","",[""]],
    ["_pos",[],[[]],3],
    ["_dir",[0,1,0],[[]],3],
    ["_up",[0,0,1],[[]],3]
];

if (isNull _unit || {!isPlayer _unit} || {!alive _unit}) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _unit))}) exitWith {};
private _owner = owner _unit;
private _fnc_fail = {
    params ["_key",["_arg",""]];
    [false,0,_key,_arg] remoteExecCall ["life_fnc_cpResult",_owner];
};

private _cfg = missionConfigFile >> "Checkpoints";
private _itemCfg = _cfg >> "Items" >> _item;
if (_item isEqualTo "" || {!isClass _itemCfg}) exitWith {};
private _class = getText (_itemCfg >> "className");
if !(isClass (configFile >> "CfgVehicles" >> _class)) exitWith {};
if !(side _unit isEqualTo west) exitWith {};

//Rank (database)
private _uid = getPlayerUID _unit;
private _row = [format ["SELECT coplevel FROM players WHERE pid='%1'",_uid],2] call DB_fnc_asyncCall;
private _lvl = if (_row isEqualType [] && {count _row > 0}) then {_row select 0} else {0};
if (_lvl isEqualType "") then {_lvl = parseNumber _lvl;};
if (_lvl < getNumber (_cfg >> "copLevel")) exitWith {["STR_CP_NoRank"] call _fnc_fail;};

//Limit
if (isNil "life_cp_objects") then {life_cp_objects = [];};
life_cp_objects = life_cp_objects select {!isNull _x};
private _max = getNumber (_cfg >> "maxObjects");
if (({((_x getVariable ["life_cp",[""]]) select 0) isEqualTo _uid} count life_cp_objects) >= _max) exitWith {["STR_CP_Limit",str _max] call _fnc_fail;};

//Distance from the officer (a little extra for movement / lag)
if ((_unit distance2D (ASLToAGL _pos)) > (getNumber (_cfg >> "placeRange") + 5)) exitWith {["STR_CP_TooFar"] call _fnc_fail;};

//Building exclusion zones
private _zone = "";
{
    _x params [["_marker","",[""]],["_radius",0,[0]]];
    if (!(getMarkerType _marker isEqualTo "") && {((getMarkerPos _marker) distance2D (ASLToAGL _pos)) < _radius}) exitWith {_zone = _marker;};
} forEach (getArray (_cfg >> "exclusionZones"));
if !(_zone isEqualTo "") exitWith {["STR_CP_InZone"] call _fnc_fail;};

//Orientation: keep it sensible
_up = vectorNormalized _up;
if ((_up select 2) < 0.5) then {_up = [0,0,1];};
_dir = vectorNormalized _dir;

//Nobody standing where it goes (it would push them). Same check as the builder's preview.
private _tmp = _class createVehicleLocal [0,0,0];
private _bb = boundingBoxReal _tmp;
deleteVehicle _tmp;
_bb params ["_min","_max","_radius"];
private _side = _dir vectorCrossProduct _up;
private _height = (_max select 2) - (_min select 2);
private _blocked = (allUnits findIf {
    alive _x && {(_x distance2D (ASLToAGL _pos)) < (_radius + 1.5)} && {
        private _rel = (getPosASL _x) vectorDiff _pos;
        private _lx = _rel vectorDotProduct _side;
        private _ly = _rel vectorDotProduct _dir;
        private _lz = _rel vectorDotProduct _up;
        _lx > ((_min select 0) - 0.4) && {_lx < ((_max select 0) + 0.4)}
        && {_ly > ((_min select 1) - 0.4)} && {_ly < ((_max select 1) + 0.4)}
        && {_lz > -1.9} && {_lz < (_height + 0.1)}
    }
}) > -1;
if (_blocked) exitWith {["STR_CP_Blocked"] call _fnc_fail;};

//Create it, for everyone
private _obj = createVehicle [_class,ASLToATL _pos,[],0,"CAN_COLLIDE"];
_obj setVectorDirAndUp [_dir,_up];
_obj setPosASL _pos;
_obj allowDamage false;
private _name = getText (_itemCfg >> "displayName");
if (isLocalized _name) then {_name = localize _name;};
private _ownerName = _unit getVariable ["realname",name _unit];
_obj setVariable ["life_cp",[_uid,_ownerName,_name],true];

life_cp_objects pushBack _obj;
publicVariable "life_cp_objects";

private _price = getNumber (_itemCfg >> "price") max 0;
[true,_price,"STR_CP_Placed",_name] remoteExecCall ["life_fnc_cpResult",_owner];
diag_log format ["[CHECKPOINT] %1 (%2) placed %3 (%4) at %5 for $%6",_ownerName,_uid,_name,_class,mapGridPosition _obj,_price];
[_unit,"checkpoint","","",_name] call TON_fnc_policeLogWrite;

#include "\life_server\script_macros.hpp"
/*
    File: fn_placeableAdd.sqf

    Description:
    House Placeables: places an object for a player (client: core\placeables\fn_placeable.sqf,
    which has already used up the item) and saves it (table placeables). Checked again
    here: the player owns the house, the spot is inside it and close to them, and the
    house has room (mission Config_Placeables.hpp). If refused, the player's game gives
    the item back (life_fnc_placeableResult).
    The object can't be damaged and has no simulation. It has
    "life_placeable" = [database id, type, owner UID, owner name], and is in the house's
    "placeables" list and life_placeables (server).

    PARAMETERS:
        0: OBJECT - The player
        1: STRING - Type (class in Placeables >> Objects)
        2: ARRAY  - Position (ATL)
        3: ARRAY  - vectorDir
        4: ARRAY  - vectorUp
        5: OBJECT - The house
*/
params [
    ["_unit",objNull,[objNull]],
    ["_type","",[""]],
    ["_pos",[],[[]],3],
    ["_vDir",[0,1,0],[[]],3],
    ["_vUp",[0,0,1],[[]],3],
    ["_house",objNull,[objNull]]
];

if (isNull _unit || {!isPlayer _unit} || {!alive _unit}) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _unit))}) exitWith {};
private _owner = owner _unit;
private _cfg = missionConfigFile >> "Placeables";
private _typeCfg = _cfg >> "Objects" >> _type;
if (_type isEqualTo "" || {!isClass _typeCfg}) exitWith {};
private _item = getText (_typeCfg >> "item");
private _fnc_fail = {
    params ["_key",["_arg",""]];
    ["add",false,_key,_arg,_item] remoteExecCall ["life_fnc_placeableResult",_owner];
};

private _class = getText (_typeCfg >> "className");
if !(isClass (configFile >> "CfgVehicles" >> _class)) exitWith {["STR_Place_Failed"] call _fnc_fail;};

//Their house, and the spot inside it, close to them
private _uid = getPlayerUID _unit;
if (isNull _house || {!(((_house getVariable ["house_owner",[]]) param [0,""]) isEqualTo _uid)}) exitWith {["STR_Place_NotOwner"] call _fnc_fail;};
if ((_unit distance _pos) > 4) exitWith {["STR_Place_BadSpot"] call _fnc_fail;};
if (!((nearestObject [_pos,"House"]) isEqualTo _house) || {(_house distance2D _pos) > ((boundingBoxReal _house) select 2)}) exitWith {["STR_Place_BadSpot"] call _fnc_fail;};

//One of each type per house
private _placed = (_house getVariable ["placeables",[]]) select {!isNull _x};
private _name = getText (_typeCfg >> "displayName");
if (isLocalized _name) then {_name = localize _name;};
if ((_placed findIf {((_x getVariable ["life_placeable",[]]) param [1,""]) isEqualTo _type}) > -1) exitWith {
    ["STR_Place_TypeFull",_name] call _fnc_fail;
};

//Create it, for everyone
_vUp = vectorNormalized _vUp;
if ((_vUp select 2) < 0.5) then {_vUp = [0,0,1];};
private _obj = createVehicle [_class,[0,0,0],[],0,"CAN_COLLIDE"];
_obj setVectorDirAndUp [vectorNormalized _vDir,_vUp];
_obj setPosATL _pos;
_obj allowDamage false;
_obj enableRopeAttach false;
_obj enableSimulationGlobal false;
private _ownerName = _unit getVariable ["realname",name _unit];
_obj setVariable ["life_placeable",[-1,_type,_uid,_ownerName],true];
//Storage: empty (ammo crates etc. come with things in them)
_obj setVariable ["Trunk",[[],0],true];
//Crafting stations (crafting = 1): Tools and Ingredients columns (Config_Crafting.hpp)
if ((getNumber (_typeCfg >> "crafting")) isEqualTo 1) then {_obj setVariable ["life_craft_slots",[[],[]],true];};
clearWeaponCargoGlobal _obj;
clearMagazineCargoGlobal _obj;
clearItemCargoGlobal _obj;
clearBackpackCargoGlobal _obj;

_placed pushBack _obj;
_house setVariable ["placeables",_placed,true];
if (isNil "life_placeables") then {life_placeables = [];};
life_placeables pushBack _obj;

["add",true,"STR_Place_Placed",_name,_item] remoteExecCall ["life_fnc_placeableResult",_owner];

//Save it, then note its database id
private _posText = format ["[%1]",((getPosATL _obj) apply {_x toFixed 3}) joinString ","]; //To the millimetre (str would round big map coordinates)
private _dirText = str [vectorDir _obj,vectorUp _obj];
[format ["INSERT INTO placeables (pid, type, pos, dir, data, inventory, gear) VALUES('%1', '%2', '%3', '%4', '[]', '""[[],0]""', '""[]""')",_uid,_type,_posText,_dirText],1] call DB_fnc_asyncCall;
uiSleep 0.3;
private _row = [format ["SELECT id FROM placeables WHERE pid='%1' AND pos='%2' ORDER BY id DESC LIMIT 1",_uid,_posText],2] call DB_fnc_asyncCall;
private _id = if (_row isEqualType [] && {count _row > 0}) then {_row select 0} else {-1};
if (_id isEqualType "") then {_id = parseNumber _id;};
if (_id isEqualTo -1) then {diag_log format ["[PLACEABLES] Couldn't read back the database id of %1's %2 at %3",_ownerName,_type,_posText];};
if (!isNull _obj) then {
    _obj setVariable ["life_placeable",[_id,_type,_uid,_ownerName],true];
    [_obj] call TON_fnc_placeableSave; //Anything stored in it before its id was known
};
diag_log format ["[PLACEABLES] %1 (%2) placed %3 (id %4) at %5",_ownerName,_uid,_type,_id,_posText];

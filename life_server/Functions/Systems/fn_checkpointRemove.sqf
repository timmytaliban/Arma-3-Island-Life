#include "\life_server\script_macros.hpp"
/*
    File: fn_checkpointRemove.sqf

    Description:
    Removes Police Checkpoint Builder items (no refund).
        "object" - One item, by an officer in the builder (police rank, near the officer)
        "area"   - Admin command "Remove Checkpoints": every item within
                   adminRemoveRadius (100 m) of a map click
        "uid"    - Every item placed by that player (server only: when they leave the game)
    Updates life_cp_objects for everyone.

    PARAMETERS:
        0: OBJECT - Who's doing it (objNull for "uid")
        1: STRING - "object", "area" or "uid"
        2: OBJECT / ARRAY / STRING - The item / the map position / the player's UID
*/
params [
    ["_unit",objNull,[objNull]],
    ["_mode","",[""]],
    ["_target",objNull,[objNull,[],""]]
];

private _cfg = missionConfigFile >> "Checkpoints";
if (isNil "life_cp_objects") then {life_cp_objects = [];};
life_cp_objects = life_cp_objects select {!isNull _x};

private _fnc_delete = {
    params ["_objs"];
    {deleteVehicle _x;} forEach _objs;
    life_cp_objects = life_cp_objects - _objs;
    life_cp_objects = life_cp_objects select {!isNull _x};
    publicVariable "life_cp_objects";
};

switch (_mode) do {
    case "uid": {
        if (isRemoteExecuted) exitWith {}; //Server only
        if !(_target isEqualType "") exitWith {};
        private _objs = life_cp_objects select {((_x getVariable ["life_cp",[""]]) select 0) isEqualTo _target};
        if (_objs isEqualTo []) exitWith {};
        [_objs] call _fnc_delete;
        diag_log format ["[CHECKPOINT] %1 left the game: removed their %2 item(s)",_target,count _objs];
    };

    case "object": {
        if (isNull _unit || {!isPlayer _unit} || {!alive _unit}) exitWith {};
        if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _unit))}) exitWith {};
        if !(side _unit isEqualTo west) exitWith {};
        if !(_target isEqualType objNull) exitWith {};
        if (isNull _target || {!(_target in life_cp_objects)}) exitWith {};
        if ((_unit distance2D _target) > (getNumber (_cfg >> "cameraRange") + 10)) exitWith {};

        private _row = [format ["SELECT coplevel FROM players WHERE pid='%1'",getPlayerUID _unit],2] call DB_fnc_asyncCall;
        private _lvl = if (_row isEqualType [] && {count _row > 0}) then {_row select 0} else {0};
        if (_lvl isEqualType "") then {_lvl = parseNumber _lvl;};
        if (_lvl < getNumber (_cfg >> "copLevel")) exitWith {};

        (_target getVariable ["life_cp",["","",""]]) params ["","_by","_name"];
        [[_target]] call _fnc_delete;
        [true,0,"STR_CP_Removed",_name] remoteExecCall ["life_fnc_cpResult",owner _unit];
        diag_log format ["[CHECKPOINT] %1 (%2) removed %3 placed by %4",_unit getVariable ["realname",name _unit],getPlayerUID _unit,_name,_by];
        [_unit,"checkpointRemove","","",_name] call TON_fnc_policeLogWrite;
    };

    case "area": {
        if (isNull _unit || {!isPlayer _unit}) exitWith {};
        if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _unit))}) exitWith {};
        if !(_target isEqualType []) exitWith {};
        if !([_unit,getNumber (_cfg >> "adminLevel"),"TON_fnc_checkpointRemove"] call TON_fnc_adminCheckLevel) exitWith {};

        private _pos = [_target select 0,_target select 1,0];
        private _radius = getNumber (_cfg >> "adminRemoveRadius");
        private _objs = life_cp_objects select {(_x distance2D _pos) <= _radius};
        [_objs] call _fnc_delete;
        [true,0,"STR_CP_AdminRemoved",str (count _objs)] remoteExecCall ["life_fnc_cpResult",owner _unit];
        [_unit,"Remove Checkpoints",format ["%1 item(s) within %2m of grid %3",count _objs,_radius,mapGridPosition _pos],""] call TON_fnc_adminLogWrite;
    };
};

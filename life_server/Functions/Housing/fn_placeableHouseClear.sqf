/*
    File: fn_placeableHouseClear.sqf

    Description:
    House Placeables: a house is sold (by its owner, core\housing\fn_sellHouse.sqf, or
    by an admin, fn_adminPlayerEdit.sqf): its owner's placeables in it are deleted from
    the world and the database, like its storage boxes. Not refunded.
    Server only (not in CfgRemoteExec): players go through fn_placeableHouseSold.sqf,
    which checks it's their own. Scheduled (spawn / remoteExec): it reads the database.

    PARAMETERS:
        0: OBJECT - The house
        1: STRING - The owner's UID
*/
params [["_house",objNull,[objNull]],["_uid","",[""]]];
if (isNull _house || {_uid isEqualTo ""}) exitWith {};

//In the world
private _gone = (_house getVariable ["placeables",[]]) select {
    !isNull _x && {((_x getVariable ["life_placeable",[]]) param [2,""]) isEqualTo _uid}
};
{deleteVehicle _x;} forEach _gone;
_house setVariable ["placeables",(_house getVariable ["placeables",[]]) select {!isNull _x},true];
life_placeables = (missionNamespace getVariable ["life_placeables",[]]) select {!isNull _x};

//In the database: every one of theirs standing in this house (also works while they're offline)
private _rows = [format ["SELECT id, pos FROM placeables WHERE pid='%1'",_uid],2,true] call DB_fnc_asyncCall;
if !(_rows isEqualType []) exitWith {};
private _ids = [];
{
    _x params ["_id","_pos"];
    if (_id isEqualType "") then {_id = parseNumber _id;};
    if (_pos isEqualType "") then {_pos = parseSimpleArray _pos;};
    if (count _pos isEqualTo 3 && {(nearestObject [_pos,"House"]) isEqualTo _house}) then {_ids pushBack _id;};
} forEach _rows;
if !(_ids isEqualTo []) then {
    [format ["DELETE FROM placeables WHERE pid='%1' AND id IN (%2)",_uid,(_ids apply {str _x}) joinString ","],1] call DB_fnc_asyncCall;
    diag_log format ["[PLACEABLES] House %1 sold: deleted %2's placeables %3",mapGridPosition _house,_uid,_ids];
};

#include "\life_server\script_macros.hpp"
/*
    File: fn_adminJailCheck.sqf

    Description:
    A player asks this when they first spawn after joining (fn_spawnConfirm.sqf).
    If an admin jailed them (TON_fnc_adminJail, saved in the admin_jail table) and
    the time isn't up yet, they're put back in jail for what's left
    (life_fnc_adminJailReceive). So neither leaving nor a server restart ends it.
    The release time is real time (the database clock): it keeps running while
    they're offline. Ended ones are deleted.

    PARAMETERS:
        0: OBJECT - The player
*/
params [["_unit",objNull,[objNull]]];

if (isNull _unit || {!isPlayer _unit}) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _unit))}) exitWith {}; //Only for themselves

["DELETE FROM admin_jail WHERE release_at <= NOW()",1] call DB_fnc_asyncCall;

private _uid = getPlayerUID _unit;
private _row = [format ["SELECT TIMESTAMPDIFF(SECOND, NOW(), release_at), reason, admin_name FROM admin_jail WHERE pid='%1' AND release_at > NOW()",_uid],2] call DB_fnc_asyncCall;
if (!(_row isEqualType []) || {count _row < 3}) exitWith {};

_row params ["_seconds","_reason","_adminName"];
if (_seconds isEqualType "") then {_seconds = parseNumber _seconds;};
if (_seconds < 1) exitWith {};

[ceil (_seconds / 60),_reason,_adminName,_seconds] remoteExecCall ["life_fnc_adminJailReceive",owner _unit];

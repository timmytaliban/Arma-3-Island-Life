#include "\life_server\script_macros.hpp"
/*
    File: fn_adminPlayerWanted.sqf

    Description:
    Admin menu player info: tells the admin whether the selected player is
    wanted (and their bounty), for the "Wanted: Yes / No" line
    (life_fnc_adminWantedResult).

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: OBJECT - The player
*/
#define MIN_ADMIN_LEVEL 1

params [
    ["_admin",objNull,[objNull]],
    ["_target",objNull,[objNull]]
];

if (isNull _target || {!isPlayer _target}) exitWith {};
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminPlayerWanted"] call TON_fnc_adminCheckLevel) exitWith {};

private _queryResult = [format ["SELECT wantedBounty FROM wanted WHERE active='1' AND wantedID='%1'",getPlayerUID _target],2] call DB_fnc_asyncCall;
private _wanted = !(count _queryResult isEqualTo 0);
private _bounty = if (_wanted) then {_queryResult select 0} else {0};
if (_bounty isEqualType "") then {_bounty = parseNumber _bounty;};

[_target,_wanted,_bounty] remoteExecCall ["life_fnc_adminWantedResult",owner _admin];

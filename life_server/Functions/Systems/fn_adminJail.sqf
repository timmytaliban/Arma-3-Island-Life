#include "\life_server\script_macros.hpp"
/*
    File: fn_adminJail.sqf

    Description:
    Admin menu Jail: checks the admin level in the database, logs it, and
    jails the player for the minutes given (life_fnc_adminJailReceive on them).

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: OBJECT - The player
        2: NUMBER - Minutes (1 - 1440)
        3: STRING - Reason (shown to them)
*/
#define MIN_ADMIN_LEVEL 1

params [
    ["_admin",objNull,[objNull]],
    ["_target",objNull,[objNull]],
    ["_minutes",0,[0]],
    ["_reason","",[""]]
];

if (isNull _target || {!isPlayer _target} || {!alive _target}) exitWith {};
_minutes = round _minutes;
if (_minutes < 1 || {_minutes > 1440}) exitWith {};
_reason = _reason select [0,100];
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminJail"] call TON_fnc_adminCheckLevel) exitWith {};

[_admin,"Jail",_target,format ["%1 min. Reason: %2",_minutes,_reason]] call TON_fnc_adminLogWrite;

//Saved in the database (admin_jail table) until it ends, so leaving or a server restart doesn't end it:
//they're put back for the time left when they next spawn (TON_fnc_adminJailCheck)
private _adminName = _admin getVariable ["realname",name _admin];
private _uid = getPlayerUID _target;
private _fnc_safe = {params ["_t","_max"]; toString (((toArray _t) - [39,34,92,96,59,58]) select [0,_max])}; //No ' " \ ` ;
[format ["INSERT INTO admin_jail (pid, release_at, reason, admin_name) VALUES ('%1', NOW() + INTERVAL %2 MINUTE, '%3', '%4') ON DUPLICATE KEY UPDATE release_at = NOW() + INTERVAL %2 MINUTE, reason = '%3', admin_name = '%4'",
    _uid,_minutes,[_reason,128] call _fnc_safe,[_adminName,32] call _fnc_safe],1] call DB_fnc_asyncCall;

[_minutes,_reason,_adminName] remoteExecCall ["life_fnc_adminJailReceive",owner _target];

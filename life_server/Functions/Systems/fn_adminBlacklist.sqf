#include "\life_server\script_macros.hpp"
/*
    File: fn_adminBlacklist.sqf

    Description:
    Admin menu "Blacklist from BLUFOR". Checks the admin level in the
    database, then reads or changes the player's "blacklist" column
    (players table), which stops them joining as a cop.
    Replies to the admin with the current status (life_fnc_adminBlacklistInfo),
    and tells the player when it changes (life_fnc_adminBlacklistReceive).

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: OBJECT - The player
        2: STRING - "query", "set" or "remove"
*/
#define MIN_ADMIN_LEVEL 4

params [
    ["_admin",objNull,[objNull]],
    ["_target",objNull,[objNull]],
    ["_mode","query",[""]]
];

if (isNull _target || {!isPlayer _target} || {!(_mode in ["query","set","remove"])}) exitWith {};
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminBlacklist"] call TON_fnc_adminCheckLevel) exitWith {};

private _uid = getPlayerUID _target;

if !(_mode isEqualTo "query") exitWith {
    private _blacklisted = _mode isEqualTo "set";
    [format ["UPDATE players SET blacklist='%1' WHERE pid='%2'",[0,1] select _blacklisted,_uid],1] call DB_fnc_asyncCall;
    diag_log format ["TON_fnc_adminBlacklist: %1 (%2) %3 BLUFOR blacklist for %4 (%5)",name _admin,getPlayerUID _admin,_mode,name _target,_uid];

    [_blacklisted,_admin getVariable ["realname",name _admin]] remoteExecCall ["life_fnc_adminBlacklistReceive",owner _target];
    [_target,_blacklisted] remoteExecCall ["life_fnc_adminBlacklistInfo",owner _admin];
};

private _queryResult = [format ["SELECT blacklist FROM players WHERE pid='%1'",_uid],2] call DB_fnc_asyncCall;
private _blacklisted = if (count _queryResult isEqualTo 0) then {false} else {
    private _val = _queryResult select 0;
    switch (true) do {
        case (_val isEqualType true): {_val};
        case (_val isEqualType ""): {parseNumber _val isEqualTo 1};
        default {_val isEqualTo 1};
    };
};

[_target,_blacklisted] remoteExecCall ["life_fnc_adminBlacklistInfo",owner _admin];

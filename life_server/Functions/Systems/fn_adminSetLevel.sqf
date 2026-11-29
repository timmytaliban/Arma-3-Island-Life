#include "\life_server\script_macros.hpp"
/*
    File: fn_adminSetLevel.sqf

    Description:
    Admin menu "Set BLUFOR Lvl" / "Set INDEP Lvl". Checks the admin level in
    the database, then reads or sets the player's coplevel / mediclevel
    (players table). Replies to the admin with the level
    (life_fnc_adminLevelInfo) and tells the player when it changes.
    The player's game only loads its level when joining that side, so a
    change takes effect the next time they join.

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: OBJECT - The player
        2: STRING - "cop" (coplevel) or "med" (mediclevel)
        3: NUMBER - New level, or -1 to just read it
*/
#define MIN_ADMIN_LEVEL 4

params [
    ["_admin",objNull,[objNull]],
    ["_target",objNull,[objNull]],
    ["_side","cop",[""]],
    ["_level",-1,[0]]
];

if (isNull _target || {!isPlayer _target} || {!(_side in ["cop","med"])}) exitWith {};
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminSetLevel"] call TON_fnc_adminCheckLevel) exitWith {};

private _column = ["mediclevel","coplevel"] select (_side isEqualTo "cop");
private _maxLevel = [5,7] select (_side isEqualTo "cop"); //Database: coplevel 0-7, mediclevel 0-5
private _uid = getPlayerUID _target;

if (_level >= 0) exitWith {
    _level = round _level;
    if (_level > _maxLevel) exitWith {};

    [format ["UPDATE players SET %1='%2' WHERE pid='%3'",_column,_level,_uid],1] call DB_fnc_asyncCall;
    diag_log format ["TON_fnc_adminSetLevel: %1 (%2) set %3 of %4 (%5) to %6",name _admin,getPlayerUID _admin,_column,name _target,_uid,_level];

    [1,["STR_NOTF_AdminSetLevelMed","STR_NOTF_AdminSetLevelCop"] select (_side isEqualTo "cop"),true,[_admin getVariable ["realname",name _admin],_level]] remoteExecCall ["life_fnc_broadcast",owner _target];
    [_target,_side,_level] remoteExecCall ["life_fnc_adminLevelInfo",owner _admin];
};

private _queryResult = [format ["SELECT %1 FROM players WHERE pid='%2'",_column,_uid],2] call DB_fnc_asyncCall;
private _current = if (count _queryResult isEqualTo 0) then {0} else {_queryResult select 0};
if (_current isEqualType "") then {_current = parseNumber _current;};

[_target,_side,_current] remoteExecCall ["life_fnc_adminLevelInfo",owner _admin];

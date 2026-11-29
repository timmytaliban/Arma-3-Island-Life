#include "\life_server\script_macros.hpp"
/*
    File: fn_adminCheckLevel.sqf

    Description:
    Server-side admin check used by the admin menu's server functions.
    Reads the player's admin level from the database (client values can't
    be trusted), and makes sure the remote-exec caller is that player.
    Must be run scheduled (it waits on a database query).

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: NUMBER - Minimum admin level required
        2: STRING - Name of the calling function, for the log

    RETURNS:
        BOOL - true if allowed
*/
params [
    ["_unit",objNull,[objNull]],
    ["_minLevel",1,[0]],
    ["_caller","",[""]]
];
if (isNull _unit || {!isPlayer _unit}) exitWith {false};

//The client that sent the request must be the admin it claims to be
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _unit))}) exitWith {
    diag_log format ["%1: owner %2 sent a request as %3 (%4)",_caller,remoteExecutedOwner,name _unit,getPlayerUID _unit];
    false
};

private _uid = getPlayerUID _unit;
private _queryResult = [format ["SELECT adminlevel FROM players WHERE pid='%1'",_uid],2] call DB_fnc_asyncCall;
private _adminLevel = if (count _queryResult isEqualTo 0) then {0} else {_queryResult param [0,0]};
if (_adminLevel isEqualType "") then {_adminLevel = parseNumber _adminLevel;};

if (_adminLevel < _minLevel) exitWith {
    diag_log format ["%1: %2 (%3) has admin level %4, needs %5",_caller,name _unit,_uid,_adminLevel,_minLevel];
    false
};

true

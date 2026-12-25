#include "\life_server\script_macros.hpp"
/*
    File: fn_policeLogRequest.sqf

    Description:
    Sends the police logs kept in memory (TON_fnc_policeLogWrite, the last 500 since
    the server started) to the Police Logs panel (life_fnc_policeLogList).
    From the admin menu: any admin. From the Police Menu: police of rank
    police_logs_rank (Config_Master.hpp) or higher. Both checked in the database.

    PARAMETERS:
        0: OBJECT - The player asking
        1: BOOL   - true = from the admin menu, false = from the Police Menu
*/
#define MIN_ADMIN_LEVEL 1

params [["_unit",objNull,[objNull]],["_admin",false,[false]]];
if (isNull _unit || {!isPlayer _unit}) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _unit))}) exitWith {};

private _allowed = if (_admin) then {
    [_unit,MIN_ADMIN_LEVEL,"TON_fnc_policeLogRequest"] call TON_fnc_adminCheckLevel
} else {
    private _row = [format ["SELECT coplevel FROM players WHERE pid='%1'",getPlayerUID _unit],2] call DB_fnc_asyncCall;
    private _rank = if (_row isEqualType [] && {count _row > 0}) then {_row select 0} else {0};
    if (_rank isEqualType "") then {_rank = parseNumber _rank;};
    (side (group _unit)) isEqualTo west && {_rank >= LIFE_SETTINGS(getNumber,"police_logs_rank")}
};
if (!_allowed) exitWith {};

private _logs = (missionNamespace getVariable ["life_police_logs",[]]) apply {_x select [0,7]};
reverse _logs; //Newest first
[_logs] remoteExecCall ["life_fnc_policeLogList",owner _unit];

#include "\life_server\script_macros.hpp"
/*
    File: fn_killLogRequest.sqf

    Description:
    Sends the kill logs kept in memory (TON_fnc_killFeed, the last 500 since the
    server started) to the admin menus' Killfeed Logs panel (life_fnc_adminKillLogList).
    Admin level checked in the database.

    PARAMETERS:
        0: OBJECT - The admin's unit
*/
#define MIN_ADMIN_LEVEL 1

params [["_admin",objNull,[objNull]]];
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_killLogRequest"] call TON_fnc_adminCheckLevel) exitWith {};

private _logs = +(missionNamespace getVariable ["life_kill_logs",[]]);
reverse _logs; //Newest first
[_logs] remoteExecCall ["life_fnc_adminKillLogList",owner _admin];

#include "\life_server\script_macros.hpp"
/*
    File: fn_adminLogRequest.sqf

    Description:
    Sends the admin logs kept in memory (TON_fnc_adminLogWrite, the last 500
    since the server started) to the admin menu's Admin Logs panel
    (life_fnc_adminLogList). Admin level 5 only, checked in the database.

    PARAMETERS:
        0: OBJECT - The admin's unit
*/
#define MIN_ADMIN_LEVEL 5

params [["_admin",objNull,[objNull]]];
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminLogRequest"] call TON_fnc_adminCheckLevel) exitWith {};

private _logs = +(missionNamespace getVariable ["life_admin_logs",[]]);
reverse _logs; //Newest first
[_logs] remoteExecCall ["life_fnc_adminLogList",owner _admin];

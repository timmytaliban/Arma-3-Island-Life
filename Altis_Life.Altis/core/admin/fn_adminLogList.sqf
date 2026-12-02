/*
    File: fn_adminLogList.sqf

    Description:
    Receives the admin logs from the server (TON_fnc_adminLogRequest) and
    shows them in the Admin Logs panel (fn_adminLogs.sqf).
    Only accepted from the server.

    PARAMETERS:
        0: ARRAY - Logs, newest first: [[time, admin, action, target, details, rejected], ...]
*/
params [["_logs",[],[[]]]];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
life_admin_logData = _logs;
if (life_admin_logsMode && {!isNull (([] call life_fnc_adminDisplay))}) then {["fill"] call life_fnc_adminLogs;};

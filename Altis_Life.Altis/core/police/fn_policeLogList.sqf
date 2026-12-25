/*
    File: fn_policeLogList.sqf

    Description:
    Receives the police logs from the server (TON_fnc_policeLogRequest) and shows them
    in the Police Logs panel that's open (fn_policeLogs.sqf). Only accepted from the server.

    PARAMETERS:
        0: ARRAY - Lines, newest first: [[time, officer, officer's UID, action, target, details, grid], ...]
*/
params [["_logs",[],[[]]]];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
life_police_logData = _logs;
if (life_police_logsMode) then {["fill",false] call life_fnc_policeLogs;};
if (life_admin_policeLogsMode) then {["fill",true] call life_fnc_policeLogs;};

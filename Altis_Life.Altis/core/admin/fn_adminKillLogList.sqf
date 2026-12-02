/*
    File: fn_adminKillLogList.sqf

    Description:
    Receives the kill logs from the server (TON_fnc_killLogRequest) and shows them
    in the Killfeed Logs panel (fn_adminKillLogs.sqf). Only accepted from the server.

    PARAMETERS:
        0: ARRAY - Kills, newest first: [[time, victim, victim UID, victim grid,
                   attacker, attacker UID, attacker grid, weapon, distance], ...]
*/
params [["_logs",[],[[]]]];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
life_admin_killLogData = _logs;
if (life_admin_killLogsMode && {!isNull ([] call life_fnc_adminDisplay)}) then {["fill"] call life_fnc_adminKillLogs;};

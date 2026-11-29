/*
    File: fn_adminDebugRun.sqf

    Description:
    Runs code from an admin's Global exec on this client. Only accepted
    from the server, which has already checked the admin's level
    (TON_fnc_adminDebugExec).

    PARAMETERS:
        0: STRING - Code to run
*/
params [["_code","",[""]]];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (_code isEqualTo "") exitWith {};

call compile _code;

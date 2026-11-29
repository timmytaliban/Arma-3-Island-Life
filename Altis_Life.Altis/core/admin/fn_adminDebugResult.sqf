/*
    File: fn_adminDebugResult.sqf

    Description:
    Shows the result of a Server / Global exec in the admin Debug Console.
    Sent back by TON_fnc_adminDebugExec on the server.

    PARAMETERS:
        0: STRING - Result text
*/
disableSerialization;
params [["_text","",[""]]];

//Only accept this from the server
if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};

private _display = findDisplay 9940;
if (isNull _display) exitWith {};
(_display displayCtrl 9942) ctrlSetText _text;

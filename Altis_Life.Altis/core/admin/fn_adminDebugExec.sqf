#include "..\..\script_macros.hpp"
/*
    File: fn_adminDebugExec.sqf

    Description:
    Handles the admin Debug Console (admin_debug.hpp).

    PARAMETERS:
        0: STRING - "init"   Restore the last code you ran
                    "local"  Run the code on your machine, show the result
                    "server" Run the code on the server, show the result
                    "global" Run the code on the server and every client
                    "clear"  Clear the code box
    Server / Global are sent to TON_fnc_adminDebugExec, which checks your
    admin level in the database first and logs what was run.
*/
#define MIN_ADMIN_LEVEL 5

disableSerialization;
params [["_mode","",[""]]];

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {closeDialog 0; hint localize "STR_NOTF_adminDebugCon";};

if (_mode isEqualTo "init") exitWith {
    waitUntil {!isNull (findDisplay 9940)};
    CONTROL(9940,9941) ctrlSetText (profileNamespace getVariable ["life_admin_debugCode",""]);
    ctrlSetFocus CONTROL(9940,9941);
};

if (_mode isEqualTo "clear") exitWith {
    CONTROL(9940,9941) ctrlSetText "";
    CONTROL(9940,9942) ctrlSetText "";
};

private _code = ctrlText CONTROL(9940,9941);
if (_code isEqualTo "") exitWith {};

//Remember it for next time
profileNamespace setVariable ["life_admin_debugCode",_code];

switch (_mode) do {
    case "local": {
        private _result = call compile _code;
        private _text = if (isNil "_result") then {"nil"} else {str _result};
        CONTROL(9940,9942) ctrlSetText _text;
    };

    case "server": {
        CONTROL(9940,9942) ctrlSetText localize "STR_Admin_DebugWaiting";
        [player,_code,"server"] remoteExec ["TON_fnc_adminDebugExec",RSERV];
    };

    case "global": {
        CONTROL(9940,9942) ctrlSetText localize "STR_Admin_DebugWaiting";
        [player,_code,"global"] remoteExec ["TON_fnc_adminDebugExec",RSERV];
    };
};

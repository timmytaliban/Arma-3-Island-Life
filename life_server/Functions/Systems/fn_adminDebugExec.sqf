#include "\life_server\script_macros.hpp"
/*
    File: fn_adminDebugExec.sqf

    Description:
    Runs code from the admin Debug Console on the server ("server"), or on
    the server and every client ("global"). Checks the admin level in the
    database first and logs everything that's run.

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: STRING - Code to run
        2: STRING - "server" or "global"
*/
#define MIN_ADMIN_LEVEL 5
#define MAX_RESULT_LENGTH 5000

params [
    ["_unit",objNull,[objNull]],
    ["_code","",[""]],
    ["_mode","server",[""]]
];

if (_code isEqualTo "" || {!(_mode in ["server","global"])}) exitWith {};
if !([_unit,MIN_ADMIN_LEVEL,"TON_fnc_adminDebugExec"] call TON_fnc_adminCheckLevel) exitWith {};

private _owner = owner _unit;
diag_log format ["TON_fnc_adminDebugExec: %1 (%2) %3 exec: %4",name _unit,getPlayerUID _unit,_mode,_code];

private _result = call compile _code;
private _text = if (isNil "_result") then {"nil"} else {str _result};
if (count _text > MAX_RESULT_LENGTH) then {_text = (_text select [0,MAX_RESULT_LENGTH]) + " ...";};

if (_mode isEqualTo "global") then {
    [_code] remoteExec ["life_fnc_adminDebugRun",-2];
    _text = format ["[Ran on server and all clients]  Server result: %1",_text];
};

[_text] remoteExecCall ["life_fnc_adminDebugResult",_owner];

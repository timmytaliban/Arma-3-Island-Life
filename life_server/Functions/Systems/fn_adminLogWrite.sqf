#include "\life_server\script_macros.hpp"
/*
    File: fn_adminLogWrite.sqf

    Description:
    Writes one admin menu action to the server's RPT file, always in the
    same format so it's easy to search for (look for "[ADMIN LOG]"):

        [ADMIN LOG] Admin: John (7656...) | Action: Heal Player | Target: Mike (7656...) | Details: ...

    Server only (NOT in CfgRemoteExec, so clients can't write fake lines).
    Called by the admin server functions after their admin check, and by
    TON_fnc_adminLog for logs sent by clients.

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: STRING - What was done (STR_ key or text; keys are written in English)
        2: OBJECT or STRING - (Optional) Target player, or a name / description. objNull or "" = none
        3: STRING - (Optional) Details ("ON", "$5,000", ...)
        4: BOOL   - (Optional) true = sent by someone who isn't an admin (written as REJECTED)
*/
params [
    ["_admin",objNull,[objNull]],
    ["_action","",[""]],
    ["_target",objNull,[objNull,""]],
    ["_details","",[""]],
    ["_rejected",false,[false]]
];
if (isNull _admin || {_action isEqualTo ""}) exitWith {};
if (isLocalized _action) then {_action = localize _action;};

private _fnc_who = {
    params ["_unit"];
    format ["%1 (%2)",_unit getVariable ["realname",name _unit],getPlayerUID _unit]
};

private _targetText = if (_target isEqualType "") then {_target} else {
    if (isNull _target) then {""} else {[_target] call _fnc_who}
};

private _line = format ["[ADMIN LOG]%1 Admin: %2 | Action: %3",["", " REJECTED (not an admin):"] select _rejected,[_admin] call _fnc_who,_action];
if !(_targetText isEqualTo "") then {_line = _line + format [" | Target: %1",_targetText];};
if !(_details isEqualTo "") then {_line = _line + format [" | Details: %1",_details];};
diag_log _line;

//Also kept in memory for the admin menu's Admin Logs panel (TON_fnc_adminLogRequest): the last
//LOG_KEEP entries since the server started. Real time = when the mission started + time since.
#define LOG_KEEP 500
if (isNil "life_admin_logs") then {life_admin_logs = [];};
(missionStart + [0,0,0,0,0,0]) params ["","","","_h","_m","_s"];
private _secs = round ((_h * 3600) + (_m * 60) + _s + time) mod 86400;
private _fnc_two = {params ["_n"]; [str _n,"0" + str _n] select (_n < 10)};
private _clock = format ["%1:%2:%3",[floor (_secs / 3600)] call _fnc_two,[floor ((_secs mod 3600) / 60)] call _fnc_two,[_secs mod 60] call _fnc_two];

life_admin_logs pushBack [_clock,[_admin] call _fnc_who,_action,_targetText,_details,_rejected];
if (count life_admin_logs > LOG_KEEP) then {life_admin_logs deleteAt 0;};

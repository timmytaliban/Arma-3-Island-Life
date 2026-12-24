#include "\life_server\script_macros.hpp"
/*
    File: fn_esmsSet.sqf

    Description:
    Emergency Status Management System (ESMS): declares or ends the server's
    emergency status (mission Config_ESMS.hpp). The state is shared with every
    player (and players who join later) as life_esms:
        [state index, declared by (name), reason, declared at (serverTime), declared by (UID)]
    Who may do it:
        "police" - a cop of at least ESMS copLevel (checked in the database)
        "admin"  - an admin of at least the command's level (checked in the database)
    A declared state can only be ended after ESMS minDuration (15 minutes).
    Everyone is told in chat and by hint; it's logged.

    PARAMETERS:
        0: OBJECT - Who's doing it
        1: STRING - "declare" or "end"; admins only: "forcedeclare" (no
                    justification needed) or "forcereset" (back to Normal
                    without waiting minDuration)
        2: NUMBER - State index to declare (1 or more; see ESMS states[])
        3: STRING - Justification
        4: STRING - "police" or "admin"
*/
#define ADMIN_LEVEL 1

params [
    ["_unit",objNull,[objNull]],
    ["_mode","",[""]],
    ["_state",0,[0]],
    ["_reason","",[""]],
    ["_source","police",[""]]
];

if (isNull _unit || {!isPlayer _unit} || {!(_mode in ["declare","end","forcedeclare","forcereset"])} || {!(_source in ["police","admin"])}) exitWith {};
if (_mode in ["forcedeclare","forcereset"] && {!(_source isEqualTo "admin")}) exitWith {}; //Force: admins only
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _unit))}) exitWith {};

private _cfg = missionConfigFile >> "ESMS";
private _states = getArray (_cfg >> "states");
if (isNil "life_esms") then {life_esms = [0,"","",0,""];};

//--- Allowed?
private _allowed = if (_source isEqualTo "admin") then {
    [_unit,ADMIN_LEVEL,"TON_fnc_esmsSet"] call TON_fnc_adminCheckLevel
} else {
    if !(side _unit isEqualTo west) exitWith {false};
    private _row = [format ["SELECT coplevel FROM players WHERE pid='%1'",getPlayerUID _unit],2] call DB_fnc_asyncCall;
    private _lvl = if (_row isEqualType [] && {count _row > 0}) then {_row select 0} else {0};
    if (_lvl isEqualType "") then {_lvl = parseNumber _lvl;};
    _lvl >= getNumber (_cfg >> "copLevel")
};
if (!_allowed) exitWith {};

private _name = _unit getVariable ["realname",name _unit];
private _fnc_stateName = {
    params ["_i"];
    private _n = getText (_cfg >> (_states param [_i,""]) >> "name");
    if (isLocalized _n) then {localize _n} else {_n}
};
_reason = toString (((toArray _reason) - [60,62,38]) select [0,150]);

switch (_mode) do {
    case "declare": {
        if (_state < 1 || {_state >= count _states}) exitWith {};
        if (_reason isEqualTo "") exitWith {};
        life_esms = [_state,_name,_reason,serverTime,getPlayerUID _unit];
        publicVariable "life_esms";
        [[0,1],"STR_ESMS_DeclaredMsg",true,[[_state] call _fnc_stateName,_name,_reason]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
        diag_log format ["[ESMS] %1 (%2, %3) declared %4. Reason: %5",_name,getPlayerUID _unit,_source,[_state] call _fnc_stateName,_reason];
        if (_source isEqualTo "admin") then {[_unit,"Emergency Status",format ["Declared %1",[_state] call _fnc_stateName],_reason] call TON_fnc_adminLogWrite;};
    };

    case "end": {
        if ((life_esms select 0) isEqualTo 0) exitWith {};
        //Only once it's lasted minDuration
        if ((serverTime - (life_esms select 3)) < getNumber (_cfg >> "minDuration")) exitWith {
            [1,"STR_ESMS_TooSoon",true,[]] remoteExecCall ["life_fnc_broadcast",owner _unit];
        };
        private _old = life_esms select 0;
        life_esms = [0,_name,"",serverTime,getPlayerUID _unit];
        publicVariable "life_esms";
        [[0,1],"STR_ESMS_EndedMsg",true,[[_old] call _fnc_stateName,_name]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
        diag_log format ["[ESMS] %1 (%2, %3) ended %4",_name,getPlayerUID _unit,_source,[_old] call _fnc_stateName];
        if (_source isEqualTo "admin") then {[_unit,"Emergency Status",format ["Ended %1",[_old] call _fnc_stateName],""] call TON_fnc_adminLogWrite;};
    };

    case "forcedeclare": {
        if (_state < 1 || {_state >= count _states}) exitWith {};
        if (_reason isEqualTo "") then {_reason = "Admin override";};
        life_esms = [_state,_name,_reason,serverTime,getPlayerUID _unit];
        publicVariable "life_esms";
        [[4,1],"STR_ESMS_ForceDeclaredMsg",true,[[_state] call _fnc_stateName,_name,_reason]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
        diag_log format ["[ESMS] %1 (%2, admin) FORCE declared %3. Reason: %4",_name,getPlayerUID _unit,[_state] call _fnc_stateName,_reason];
        [_unit,"Emergency Status",format ["Force declared %1",[_state] call _fnc_stateName],_reason] call TON_fnc_adminLogWrite;
    };

    case "forcereset": {
        if ((life_esms select 0) isEqualTo 0) exitWith {};
        private _old = life_esms select 0;
        life_esms = [0,_name,"",serverTime,getPlayerUID _unit];
        publicVariable "life_esms";
        [[4,1],"STR_ESMS_ForceResetMsg",true,[[_old] call _fnc_stateName,_name]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
        diag_log format ["[ESMS] %1 (%2, admin) FORCE reset %3 to Normal",_name,getPlayerUID _unit,[_old] call _fnc_stateName];
        [_unit,"Emergency Status",format ["Force reset %1 to Normal",[_old] call _fnc_stateName],""] call TON_fnc_adminLogWrite;
    };
};

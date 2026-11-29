#include "..\..\script_macros.hpp"
/*
    File: fn_adminBlacklist.sqf

    Description:
    The admin menu's "Blacklist from BLUFOR" panel. Shows the selected
    player's name and whether they're blacklisted from playing as a cop
    (the "blacklist" column in the players table), with Blacklist / Remove.

    The value lives in the database, so every request goes through the
    server (TON_fnc_adminBlacklist, which checks your admin level). The
    reply is shown by fn_adminBlacklistInfo.sqf.

    PARAMETERS:
        0: STRING - "toggle"  Open / close the panel
                    "refresh" Ask the server for the selected player's status
                    "set"     Blacklist the selected player
                    "remove"  Remove the selected player's blacklist
*/
#define MIN_ADMIN_LEVEL 4

disableSerialization;
params [["_mode","",[""]]];

private _display = findDisplay 2900;
if (isNull _display) exitWith {};
if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {hint localize "STR_ANOTF_ErrorLevel";};

private _info = _display displayCtrl 2923;
private _target = lbData [2902,lbCurSel 2902];
_target = if (_target isEqualTo "") then {objNull} else {call compile format ["%1",_target]};
if (isNil "_target") then {_target = objNull;};

switch (_mode) do {
    case "toggle": {
        if (life_admin_blacklistMode) exitWith {["info"] call life_fnc_adminSetPanel;};
        ["blacklist"] call life_fnc_adminSetPanel;
        ["refresh"] call life_fnc_adminBlacklist;
    };

    case "refresh": {
        life_admin_blTarget = _target;
        if (isNull _target) exitWith {_info ctrlSetStructuredText parseText format ["<t align='center'>%1</t>",localize "STR_ANOTF_SelectPlayer"];};

        _info ctrlSetStructuredText parseText format ["<t align='center'>%1</t>",localize "STR_Admin_LicenseLoading"];
        [player,_target,"query"] remoteExec ["TON_fnc_adminBlacklist",RSERV];
    };

    case "set";
    case "remove": {
        if (isNull _target) exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        life_admin_blTarget = _target;
        [player,_target,_mode] remoteExec ["TON_fnc_adminBlacklist",RSERV];
    };
};

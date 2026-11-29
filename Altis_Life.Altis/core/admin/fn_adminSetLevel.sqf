#include "..\..\script_macros.hpp"
/*
    File: fn_adminSetLevel.sqf

    Description:
    The admin menu's "Set BLUFOR Lvl" / "Set INDEP Lvl" panel. Shows the
    selected player's cop level (coplevel) or medic level (mediclevel),
    with a dropdown of the available levels and a Set Level button.

    The levels live in the database, so requests go through the server
    (TON_fnc_adminSetLevel, which checks your admin level). The reply is
    shown by fn_adminLevelInfo.sqf.
    A new level takes effect the next time the player joins that side.

    PARAMETERS:
        0: STRING - "toggle"  Open / close the panel
                    "refresh" Ask the server for the selected player's level
                    "set"     Set the level chosen in the dropdown
        1: STRING - "cop" (BLUFOR, coplevel) or "med" (INDEP, mediclevel)
*/
#define MIN_ADMIN_LEVEL 4
//Highest level per side (database: coplevel 0-7, mediclevel 0-5)
#define MAX_LEVEL(SIDE) ([5,7] select (SIDE isEqualTo "cop"))

disableSerialization;
params [["_mode","",[""]],["_side","cop",[""]]];

private _display = findDisplay 2900;
if (isNull _display) exitWith {};
if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {hint localize "STR_ANOTF_ErrorLevel";};
if !(_side in ["cop","med"]) exitWith {};

private _info = _display displayCtrl 2935;
private _target = lbData [2902,lbCurSel 2902];
_target = if (_target isEqualTo "") then {objNull} else {call compile format ["%1",_target]};
if (isNil "_target") then {_target = objNull;};

switch (_mode) do {
    case "toggle": {
        if (life_admin_levelMode isEqualTo _side) exitWith {["info"] call life_fnc_adminSetPanel;};

        life_admin_levelMode = _side;
        ["level"] call life_fnc_adminSetPanel;
        (_display displayCtrl 2917) ctrlSetText localize (["STR_Admin_LevelHeaderMed","STR_Admin_LevelHeaderCop"] select (_side isEqualTo "cop"));

        //Dropdown: Level 0 .. max for that side
        private _combo = _display displayCtrl 2936;
        lbClear _combo;
        for "_i" from 0 to MAX_LEVEL(_side) do {
            private _index = _combo lbAdd format [localize "STR_Admin_LevelEntry",_i];
            _combo lbSetValue [_index,_i];
        };
        _combo lbSetCurSel 0;

        ["refresh",_side] call life_fnc_adminSetLevel;
    };

    case "refresh": {
        life_admin_lvlTarget = _target;
        if (isNull _target) exitWith {_info ctrlSetStructuredText parseText format ["<t align='center'>%1</t>",localize "STR_ANOTF_SelectPlayer"];};

        _info ctrlSetStructuredText parseText format ["<t align='center'>%1</t>",localize "STR_Admin_LicenseLoading"];
        [player,_target,_side,-1] remoteExec ["TON_fnc_adminSetLevel",RSERV];
    };

    case "set": {
        if (isNull _target) exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        private _combo = _display displayCtrl 2936;
        if (lbCurSel _combo < 0) exitWith {};
        private _level = _combo lbValue (lbCurSel _combo);

        life_admin_lvlTarget = _target;
        [player,_target,_side,_level] remoteExec ["TON_fnc_adminSetLevel",RSERV];
    };
};

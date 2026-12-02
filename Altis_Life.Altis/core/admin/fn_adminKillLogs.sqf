#include "..\..\script_macros.hpp"
/*
    File: fn_adminKillLogs.sqf

    Description:
    The admin menu's Killfeed Logs panel (also in the Super Admin Menu): every
    player killed by another player since the server started (newest first, the
    last 500), the same ones written to the server RPT as [KILL LOG].
    Type in the search box to filter (names, sides, gangs, weapons, Steam IDs).
    Select a line to see it in full below: time, victim and attacker (Steam IDs,
    map grid), weapon / vehicle, distance. Refresh asks the server again.

    The logs come from the server (TON_fnc_killLogRequest, which checks the
    admin level in the database) into life_admin_killLogData (fn_adminKillLogList.sqf).

    PARAMETERS:
        0: STRING - "toggle"  Open / close the panel (asks the server for the logs)
                    "refresh" Ask the server for the logs again
                    "fill"    Fill the list from life_admin_killLogData using the search box
                    "select"  Show the selected kill in full
*/
#define MIN_ADMIN_LEVEL 1

disableSerialization;
params [["_mode","",[""]]];

private _display = [] call life_fnc_adminDisplay;
if (isNull _display) exitWith {};
if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {hint localize "STR_ANOTF_ErrorLevel";};

private _list = _display displayCtrl 3016;
private _info = _display displayCtrl 3019;
private _fnc_clean = {params ["_t"]; toString ((toArray (str _t)) - [60,62,38,34])}; //No < > & "

switch (_mode) do {
    case "toggle": {
        if (life_admin_killLogsMode) exitWith {["info"] call life_fnc_adminSetPanel;};
        ["kills"] call life_fnc_adminSetPanel;
        (_display displayCtrl 3015) ctrlSetText "";
        ["refresh"] call life_fnc_adminKillLogs;
    };

    case "refresh": {
        lbClear _list;
        _list lbAdd localize "STR_ANOTF_Query";
        _info ctrlSetStructuredText parseText "";
        [player] remoteExec ["TON_fnc_killLogRequest",RSERV];
    };

    case "fill": {
        private _search = toLower ctrlText (_display displayCtrl 3015);
        lbClear _list;
        {
            _x params ["_time","_victim","_vUid","_vGrid","_attacker","_aUid","_aGrid","_weapon","_distance"];
            if (_search isEqualTo "" || {_search in toLower format ["%1 %2 %3 %4 %5 %6",_victim,_vUid,_attacker,_aUid,_weapon,_time]}) then {

                private _fnc_name = {params ["_l"]; private _n = (_l splitString "(") param [0,_l]; while {count _n > 0 && {(_n select [count _n - 1,1]) isEqualTo " "}} do {_n = _n select [0,count _n - 1];}; _n}; //"Mike (Civilian)" -> "Mike"
                private _vName = [_victim] call _fnc_name;
                private _aName = [_attacker] call _fnc_name;
                private _index = _list lbAdd format [localize "STR_Admin_KillLogsRow",_time,_aName,_vName,_weapon,_distance]; //"12:03:44  Mike killed John (MX 6.5 mm, 54m)"
                _list lbSetValue [_index,_forEachIndex];
            };
        } forEach life_admin_killLogData;
        if (lbSize _list isEqualTo 0) then {_list lbAdd localize "STR_Admin_KillLogsNone";};
        _info ctrlSetStructuredText parseText "";
    };

    case "select": {
        private _sel = lbCurSel _list;
        if (_sel < 0 || {(_list lbText _sel) isEqualTo localize "STR_Admin_KillLogsNone"}) exitWith {};
        private _entry = life_admin_killLogData param [_list lbValue _sel,[]];
        if (_entry isEqualTo []) exitWith {};
        _entry params ["_time","_victim","_vUid","_vGrid","_attacker","_aUid","_aGrid","_weapon","_distance"];

        private _line = {params ["_label","_value"]; format ["<t color='#B5B5B5'>%1</t> %2<br/>",localize _label,_value]};
        private _text = (["STR_Admin_LogsTime",_time] call _line)
            + (["STR_Admin_KillVictim",format ["%1 - %2 (%3 %4)",[_victim] call _fnc_clean,_vUid,localize "STR_SA_Grid",_vGrid]] call _line)
            + (["STR_Admin_KillAttacker",format ["%1 - %2 (%3 %4)",[_attacker] call _fnc_clean,_aUid,localize "STR_SA_Grid",_aGrid]] call _line)
            + (["STR_Admin_KillWeapon",[_weapon] call _fnc_clean] call _line)
            + (["STR_Admin_KillDistance",format ["%1 m",_distance]] call _line);
        _info ctrlSetStructuredText parseText format ["<t size='0.8'>%1</t>",_text];

        //Grow the text to fit so the box can scroll
        private _pos = ctrlPosition _info;
        _pos set [3,(ctrlTextHeight _info) max (0.125 * safezoneH)];
        _info ctrlSetPosition _pos;
        _info ctrlCommit 0;
    };
};

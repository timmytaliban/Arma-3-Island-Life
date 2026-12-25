#include "..\..\script_macros.hpp"
/*
    File: fn_policeLogs.sqf

    Description:
    The Police Logs panel, in the admin menu (any admin) and the Police Menu (rank
    police_logs_rank or higher, Config_Master.hpp): what the police did since the
    server started (newest first, the last 500), the same lines written to the server
    RPT as [POLICE LOG]. Type in the search box to filter (officer, action, target,
    details, Steam ID, grid). Select a line to see it in full below.

    The logs come from the server (TON_fnc_policeLogRequest, which checks the level in
    the database) into life_police_logData (fn_policeLogList.sqf).

    PARAMETERS:
        0: STRING - "toggle"  Open / close the panel (asks the server for the logs)
                    "refresh" Ask the server for the logs again
                    "fill"    Fill the list from life_police_logData using the search box
                    "select"  Show the selected line in full
        1: BOOL   - true = the admin menu's panel, false = the Police Menu's
*/
disableSerialization;
params [["_mode","",[""]],["_admin",false,[false]]];

private _display = if (_admin) then {[] call life_fnc_adminDisplay} else {findDisplay 9950};
if (isNull _display) exitWith {};
private _allowed = if (_admin) then {FETCH_CONST(life_adminlevel) >= 1} else {
    playerSide isEqualTo west && {FETCH_CONST(life_coplevel) >= LIFE_SETTINGS(getNumber,"police_logs_rank")}
};
if (!_allowed) exitWith {hint localize "STR_ANOTF_ErrorLevel";};

([[9991,9992,9994,9995],[3042,3043,3045,3046]] select _admin) params ["_idcSearch","_idcList","_idcGroup","_idcInfo"];
private _search = _display displayCtrl _idcSearch;
private _list = _display displayCtrl _idcList;
private _info = _display displayCtrl _idcInfo;

switch (_mode) do {
    case "toggle": {
        if (_admin) then {
            if (life_admin_policeLogsMode) exitWith {["info"] call life_fnc_adminSetPanel;};
            ["policelogs"] call life_fnc_adminSetPanel;
            _search ctrlSetText "";
            ["refresh",true] call life_fnc_policeLogs;
        } else {
            if (life_police_logsMode) exitWith {["overview"] call life_fnc_policePlaceholder;}; //Back to the Overview
            ["logs"] call life_fnc_policeSetPanel;
            _search ctrlSetText "";
            ["refresh",false] call life_fnc_policeLogs;
        };
    };

    case "refresh": {
        life_police_logData = [];
        lbClear _list;
        private _index = _list lbAdd localize "STR_ANOTF_Query";
        _list lbSetValue [_index,-1];
        _info ctrlSetStructuredText parseText "";
        [player,_admin] remoteExec ["TON_fnc_policeLogRequest",RSERV];
    };

    case "fill": {
        private _find = toLower ctrlText _search;
        lbClear _list;
        {
            _x params ["_time","_name","_uid","_action","_target","_details","_grid"];
            if (_find isEqualTo "" || {_find in toLower (_x joinString " ")}) then {
                //"12:03:44  Mike: Restrained - John (7656...)"
                private _what = [_target,_details] select (_target isEqualTo "");
                private _text = format ["%1  %2: %3",_time,_name,_action];
                if !(_what isEqualTo "") then {_text = _text + " - " + _what;};
                private _index = _list lbAdd _text;
                _list lbSetValue [_index,_forEachIndex];
            };
        } forEach life_police_logData;
        if (lbSize _list isEqualTo 0) then {
            private _index = _list lbAdd localize "STR_Admin_LogsNone";
            _list lbSetValue [_index,-1];
        };
        _info ctrlSetStructuredText parseText "";
    };

    case "select": {
        private _sel = lbCurSel _list;
        if (_sel < 0) exitWith {};
        private _i = _list lbValue _sel;
        if (_i < 0 || {_i >= count life_police_logData}) exitWith {};
        (life_police_logData select _i) params ["_time","_name","_uid","_action","_target","_details","_grid"];

        private _fnc_line = {
            params ["_label","_value"];
            if (_value isEqualTo "") exitWith {""};
            format ["<t color='#B5B5B5'>%1</t> %2<br/>",localize _label,toString ((toArray _value) - [60,62,38])] //No < > &
        };
        private _text = (["STR_Admin_LogsTime",_time] call _fnc_line)
            + (["STR_Police_Officer",format ["%1 (%2)",_name,_uid]] call _fnc_line)
            + (["STR_Admin_LogsAction",_action] call _fnc_line)
            + (["STR_Admin_LogsTarget",_target] call _fnc_line)
            + (["STR_Admin_LogsDetails",_details] call _fnc_line)
            + (["STR_PLog_Grid",_grid] call _fnc_line);
        _info ctrlSetStructuredText parseText format ["<t size='0.8'>%1</t>",_text];

        //Grow the text to fit so the box can scroll
        private _pos = ctrlPosition _info;
        _pos set [3,(ctrlTextHeight _info) max (((ctrlPosition (_display displayCtrl _idcGroup)) select 3) - 0.003 * safezoneH)];
        _info ctrlSetPosition _pos;
        _info ctrlCommit 0;
    };
};

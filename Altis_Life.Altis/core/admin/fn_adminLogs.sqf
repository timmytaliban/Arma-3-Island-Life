#include "..\..\script_macros.hpp"
/*
    File: fn_adminLogs.sqf

    Description:
    The admin menu's Admin Logs panel (centre column), admin level 3+.
    Shows the admin actions logged since the server started (newest first,
    the last 500), the same ones written to the server RPT as [ADMIN LOG].
    Type in the search box to filter (admin, action, target or details).
    Select a line to see it in full below. Refresh asks the server again.
    Lines in red were REJECTED (sent by someone who isn't an admin).

    The logs come from the server (TON_fnc_adminLogRequest, which checks
    the level in the database) into life_admin_logData (fn_adminLogList.sqf).

    PARAMETERS:
        0: STRING - "toggle"  Open / close the panel (asks the server for the logs)
                    "refresh" Ask the server for the logs again
                    "fill"    Fill the list from life_admin_logData using the search box
                    "select"  Show the selected line in full
*/
#define MIN_ADMIN_LEVEL 3

disableSerialization;
params [["_mode","",[""]]];

private _display = ([] call life_fnc_adminDisplay);
if (isNull _display) exitWith {};
if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {hint localize "STR_ANOTF_ErrorLevel";};

private _list = _display displayCtrl 2996;
private _info = _display displayCtrl 2997;

//Safe for structured text (names with < > & can't break it)
private _fnc_clean = {params ["_t"]; toString ((toArray _t) - [60,62,38])};

switch (_mode) do {
    case "toggle": {
        if (life_admin_logsMode) exitWith {["info"] call life_fnc_adminSetPanel;};
        ["logs"] call life_fnc_adminSetPanel;
        (_display displayCtrl 2998) ctrlSetText "";
        ["refresh"] call life_fnc_adminLogs;
    };

    case "refresh": {
        lbClear _list;
        _list lbAdd localize "STR_ANOTF_Query"; //"Querying..." until the logs arrive
        _info ctrlSetStructuredText parseText "";
        [player] remoteExec ["TON_fnc_adminLogRequest",RSERV];
    };

    case "fill": {
        private _search = toLower ctrlText (_display displayCtrl 2998);
        lbClear _list;
        {
            _x params ["_time","_admin","_action","_target","_details","_rejected"];
            private _all = toLower format ["%1 %2 %3 %4 %5",_time,_admin,_action,_target,_details];
            if (_search isEqualTo "" || {_search in _all}) then {
                //"12:03:44  John: Heal Player > Mike"  (admin name without the UID)
                private _adminName = (_admin splitString "(") param [0,_admin];
                private _row = format ["%1  %2: %3",_time,_adminName,_action];
                if !(_target isEqualTo "") then {_row = _row + format [" > %1",(_target splitString "(") param [0,_target]];};
                private _index = _list lbAdd _row;
                _list lbSetValue [_index,_forEachIndex];
                if (_rejected) then {_list lbSetColor [_index,[1,0.3,0.3,1]];};
            };
        } forEach life_admin_logData;
        if (lbSize _list isEqualTo 0) then {_list lbAdd localize "STR_Admin_LogsNone";};
        _info ctrlSetStructuredText parseText "";
    };

    case "select": {
        private _sel = lbCurSel _list;
        if (_sel < 0) exitWith {};
        private _entry = life_admin_logData param [_list lbValue _sel,[]];
        if (_entry isEqualTo [] || {(_list lbText _sel) isEqualTo localize "STR_Admin_LogsNone"}) exitWith {};
        _entry params ["_time","_admin","_action","_target","_details","_rejected"];

        private _text = format ["<t size='0.8'><t color='#B5B5B5'>%1</t> %2<br/><t color='#B5B5B5'>%3</t> %4<br/><t color='#B5B5B5'>%5</t> %6",
            localize "STR_Admin_LogsTime",_time,
            localize "STR_Admin_LogsAdmin",[_admin] call _fnc_clean,
            localize "STR_Admin_LogsAction",[_action] call _fnc_clean];
        if !(_target isEqualTo "") then {_text = _text + format ["<br/><t color='#B5B5B5'>%1</t> %2",localize "STR_Admin_LogsTarget",[_target] call _fnc_clean];};
        if !(_details isEqualTo "") then {_text = _text + format ["<br/><t color='#B5B5B5'>%1</t> %2",localize "STR_Admin_LogsDetails",[_details] call _fnc_clean];};
        if (_rejected) then {_text = _text + format ["<br/><t color='#FF4D4D'>%1</t>",localize "STR_Admin_LogsRejected"];};
        _info ctrlSetStructuredText parseText (_text + "</t>");

        //Grow the text to fit so the box can scroll
        private _pos = ctrlPosition _info;
        _pos set [3,(ctrlTextHeight _info) max (0.125 * safezoneH)];
        _info ctrlSetPosition _pos;
        _info ctrlCommit 0;
    };
};

/*
    File: fn_policeSetPanel.sqf

    Description:
    Switches what the Police Menu's centre / right side shows, resizes the
    info header to match, and refreshes the command list so the open
    panel's command shows green.

    PARAMETERS:
        0: STRING - "info"     Wide information panel (Overview, Roster, placeholders)
                    "database" Database (fn_policeDatabase.sqf)
                    "revoke"   Revoke License (fn_policeRevoke.sqf)
                    "patrol"   Patrol Missions (fn_policePatrol.sqf)
                    "esms"     Emergency Status (core/esms/fn_esmsPanel.sqf)
                    "logs"     Police Logs (fn_policeLogs.sqf)
*/
disableSerialization;
params [["_panel","info",[""]]];

private _display = findDisplay 9950;
if (isNull _display) exitWith {};

//[panel, header text ("" = leave it), header width, controls]
private _panels = [
    ["info",     "",                        0.418, [9953]],
    ["database", "STR_Police_Cmd_Database", 0.293, [9962,9963,9955,9956,9957,9958,9959,9960,9961,9977]],
    ["revoke",   "STR_Police_Cmd_Revoke",   0.293, [9970,9971,9972,9973,9974,9976,9977]],
    ["patrol",   "STR_Police_Cmd_Patrol",   0.418, [9980,9981,9982,9983,9984,9977]],
    ["esms",     "STR_ESMS_Command",        0.418, [9985,9986,9987,9988,9989,9990,9977]],
    ["logs",     "STR_Police_Cmd_Logs",     0.418, [9991,9992,9993,9994,9996,9977]]
];
private _index = _panels findIf {(_x select 0) isEqualTo _panel};
if (_index < 0) then {_panel = "info"; _index = 0;};

{
    _x params ["_name","","","_ctrls"];
    private _show = _name isEqualTo _panel;
    {(_display displayCtrl _x) ctrlShow _show;} forEach (_ctrls - [9977]);
} forEach _panels;
(_display displayCtrl 9977) ctrlShow !(_panel isEqualTo "info"); //Close Menu is shared by the Database / Revoke panels

(_panels select _index) params ["","_headerText","_headerW"];
private _header = _display displayCtrl 9952;
private _pos = ctrlPosition _header;
_pos set [2,_headerW * safezoneW];
_header ctrlSetPosition _pos;
_header ctrlCommit 0;
if !(_headerText isEqualTo "") then {_header ctrlSetText localize _headerText;};

life_police_dbMode = _panel isEqualTo "database";
life_police_rvMode = _panel isEqualTo "revoke";
life_police_patrolMode = _panel isEqualTo "patrol";
life_police_esmsMode = _panel isEqualTo "esms";
life_police_logsMode = _panel isEqualTo "logs";
if !(life_police_esmsMode) then {life_esms_panelOpen = false;};

[] call life_fnc_policeCommandList;

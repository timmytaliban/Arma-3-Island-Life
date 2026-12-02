#include "..\..\..\script_macros.hpp"
/*
    File: fn_saCommandList.sqf

    Description:
    Fills (or refreshes) the Super Admin Menu's command list (idc 3101),
    grouped under section headers, the same way as the admin menu
    (fn_adminCommandList.sqf). Keep each section in A-Z order of the
    English names.

    To add a command, add a line to a section below:
        [Display name (STR_ key or text), Minimum admin level, Code to run (string), "Is on" condition (string) or ""]
    Only commands at or below the admin's level are listed. Admin menu commands use their
    levels from fn_adminCommands.sqf; this menu's own are listed below. The server checks
    them again (life_server fn_saPlayerEdit.sqf / fn_saGangs.sqf: keep those in step).
    The code runs when the command is double-clicked or Execute is pressed
    (fn_saExecute.sqf, which also logs it). The selected player's UID is in
    life_sa_selected ("" = none); their record in life_sa_record.
    Sections with no commands aren't shown.
*/
disableSerialization;

private _list = (findDisplay 3100) displayCtrl 3101;
if (isNull _list) exitWith {};

//Every admin menu command, same sections and order (fn_adminCommands.sqf; where this menu has its own
//version, e.g. Manage Licenses, that's used), then this menu's own commands
private _sections = ([true] call life_fnc_adminCommands) apply {
    [_x select 0,(_x select 1) apply {[_x select 0,_x select 1,_x select 2,_x select 3]}] //[name, level, code, is on]
};
_sections append [
    //Super Admin: the player selected on the right, online or offline
    ["STR_SA_Header_Player", [
        ["STR_SA_ManageHouses",   4, "[""toggle""] call life_fnc_saHouses;",   "life_sa_panel isEqualTo ""houses"""],
        ["STR_SA_ManageVehicles", 4, "[""toggle""] call life_fnc_saVehicles;", "life_sa_panel isEqualTo ""vehicles"""],
        ["STR_SA_SetAdminLevel",  5, "[""toggle"",""adminlevel""] call life_fnc_saEdit;", "life_sa_panel isEqualTo ""edit"" && {life_sa_editMode isEqualTo ""adminlevel""}"],
        ["STR_SA_SetBank",        4, "[""toggle"",""bank""] call life_fnc_saEdit;", "life_sa_panel isEqualTo ""edit"" && {life_sa_editMode isEqualTo ""bank""}"],
        ["STR_SA_SetCash",        4, "[""toggle"",""cash""] call life_fnc_saEdit;", "life_sa_panel isEqualTo ""edit"" && {life_sa_editMode isEqualTo ""cash""}"]
    ]],
    //Server
    ["STR_SA_Header_Server", [
        ["STR_SA_ManageGangs",    4, "[""toggle""] call life_fnc_saGangs;",    "life_sa_panel isEqualTo ""gangs"""]
    ]]
];

private _level = FETCH_CONST(life_adminlevel);
private _selected = lbCurSel _list;
lbClear _list;
life_sa_cmdNames = []; //Per row: name (STR_ key) for the log

{
    _x params ["_header","_commands"];
    _commands = _commands select {(_x select 1) <= _level}; //Only what this admin level can use
    if !(_commands isEqualTo []) then {
        private _index = _list lbAdd format ["- %1 -",localize _header];
        _list lbSetData [_index,""];
        _list lbSetColor [_index,[0.3843,0.7019,0.8862,1]];
        life_sa_cmdNames set [_index,""];

        {
            _x params ["_name","","_code","_isOn"];
            private _key = _name;
            if (isLocalized _name) then {_name = localize _name;};
            _index = _list lbAdd format ["   %1",_name];
            _list lbSetData [_index,_code];
            life_sa_cmdNames set [_index,_key];
            if (!(_isOn isEqualTo "") && {call compile _isOn}) then {_list lbSetColor [_index,[0,1,0,1]];};
        } forEach _commands;
    };
} forEach _sections;

if (lbSize _list isEqualTo 0) then {
    private _index = _list lbAdd localize "STR_SA_NoCommands";
    _list lbSetData [_index,""];
    _list lbSetColor [_index,[0.6,0.6,0.6,1]];
};

if (_selected > -1 && {_selected < lbSize _list}) then {_list lbSetCurSel _selected;};

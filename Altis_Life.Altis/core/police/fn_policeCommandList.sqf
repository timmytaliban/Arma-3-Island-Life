#include "..\..\script_macros.hpp"
/*
    File: fn_policeCommandList.sqf

    Description:
    Fills the Police Menu's command list (9951) with the commands available
    at the cop's level (life_coplevel), grouped under section headers.

    To add a command, add a line to a section below:
        [Display name (STR_ key or text), Minimum cop level, Code to run (string)]
    The code runs when the command is double-clicked or Execute is pressed
    (fn_policeMenu.sqf "execute"). Section headers do nothing when executed.

    Most of these are PLACEHOLDERS for now (fn_policePlaceholder.sqf), to show
    the layout; replace their code as real commands are made.
*/
disableSerialization;

private _cmdList = CONTROL(9950,9951);
if (isNull _cmdList) exitWith {};
private _level = FETCH_CONST(life_coplevel);

private _sections = [
    ["STR_Police_Header_General", [
        ["STR_Police_Cmd_Overview",  1, "[""overview""] call life_fnc_policePlaceholder;"],
        ["STR_Police_Cmd_Database",  1, "[""toggle""] call life_fnc_policeDatabase;"],
        ["STR_Police_Cmd_Revoke",    2, "[""toggle""] call life_fnc_policeRevoke;"],
        ["STR_Police_Cmd_Wanted",    1, "closeDialog 0; [] call life_fnc_wantedMenu;"],
        ["STR_Police_Cmd_Roster",    1, "[""roster""] call life_fnc_policePlaceholder;"],
        ["STR_Police_Cmd_Ticket",    1, "[""placeholder"",""STR_Police_Cmd_Ticket""] call life_fnc_policePlaceholder;"]
    ]],
    ["STR_Police_Header_Command", [
        ["STR_Police_Cmd_Backup",    2, "[""placeholder"",""STR_Police_Cmd_Backup""] call life_fnc_policePlaceholder;"],
        ["STR_Police_Cmd_Dispatch",  3, "[""placeholder"",""STR_Police_Cmd_Dispatch""] call life_fnc_policePlaceholder;"],
        ["STR_Police_Cmd_Evidence",  3, "[""placeholder"",""STR_Police_Cmd_Evidence""] call life_fnc_policePlaceholder;"],
        ["STR_Police_Cmd_Promote",   5, "[""placeholder"",""STR_Police_Cmd_Promote""] call life_fnc_policePlaceholder;"]
    ]]
];

private _selected = lbCurSel _cmdList;
lbClear _cmdList;

{
    _x params ["_header","_commands"];
    private _available = _commands select {(_x select 1) <= _level};

    //Only show a section header if the cop can use something in it
    if !(_available isEqualTo []) then {
        private _index = _cmdList lbAdd format ["- %1 -",localize _header];
        _cmdList lbSetData [_index,""];
        _cmdList lbSetColor [_index,[0.3843,0.7019,0.8862,1]];

        {
            _x params ["_name","_minLevel","_code"];
            if (isLocalized _name) then {_name = localize _name;};
            private _index = _cmdList lbAdd format ["   %1",_name];
            _cmdList lbSetData [_index,_code];
            if ((life_police_dbMode && {(_x select 0) isEqualTo "STR_Police_Cmd_Database"}) || {life_police_rvMode && {(_x select 0) isEqualTo "STR_Police_Cmd_Revoke"}}) then {_cmdList lbSetColor [_index,[0,1,0,1]];}; //Green while open
        } forEach _available;
    };
} forEach _sections;

if (_selected > -1 && {_selected < lbSize _cmdList}) then {_cmdList lbSetCurSel _selected;};

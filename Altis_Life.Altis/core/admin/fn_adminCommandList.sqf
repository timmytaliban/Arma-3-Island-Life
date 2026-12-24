#include "..\..\script_macros.hpp"
/*
    File: fn_adminCommandList.sqf

    Description:
    Fills (or refreshes) the admin menu's command list (idc 3101), grouped under
    section headers. Only shows it: the commands, their levels and sections are
    all in fn_adminCommands.sqf (add / change them there).
    Only commands at or below the admin's level are listed; sections with none
    aren't shown. A command shows green while its "is on" condition is true.
*/
disableSerialization;

private _list = (findDisplay 3100) displayCtrl 3101;
if (isNull _list) exitWith {};

//Every command, in sections (all defined in fn_adminCommands.sqf)
private _sections = [] call life_fnc_adminCommands;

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

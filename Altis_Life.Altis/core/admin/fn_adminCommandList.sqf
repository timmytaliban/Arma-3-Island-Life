#include "..\..\script_macros.hpp"
/*
    File: fn_adminCommandList.sqf

    Description:
    Fills (or refreshes) the admin menu's command list (idc 2912) with the
    commands available at the player's life_adminlevel, under their section
    headers (Player, Admin Powers, Menu, Special). The commands, their order
    and levels are in fn_adminCommands.sqf (shared with the Super Admin
    Menu). Toggles / panels that are on show in green. Keeps the current
    selection when refreshing. If the Super Admin Menu is open, its list is
    refreshed instead (fn_saCommandList.sqf).
    Section headers have no code, so they do nothing when executed.
*/
disableSerialization;

//Super Admin Menu open: it has its own list (which includes these commands)
if !(isNull (findDisplay 3100)) exitWith {[] call life_fnc_saCommandList;};

private _cmdList = CONTROL(2900,2912);
if (isNull _cmdList) exitWith {};
private _level = FETCH_CONST(life_adminlevel);

private _sections = [false] call life_fnc_adminCommands; //Sections, order and levels: fn_adminCommands.sqf

private _selected = lbCurSel _cmdList;
life_admin_cmdMeta = []; //Per list row: [section (0 Commands, 1 Admin Powers, 2 Menus), name (STR_ key), "is on" condition], for logging (fn_adminExecute.sqf)
lbClear _cmdList;

{
    _x params ["_header","_commands"];
    private _sectionIndex = _forEachIndex;
    private _available = _commands select {(_x select 1) <= _level};

    //Only show a section header if the admin can use something in it
    if !(_available isEqualTo []) then {
        private _index = _cmdList lbAdd format ["- %1 -",localize _header];
        _cmdList lbSetData [_index,""];
        _cmdList lbSetColor [_index,[0.3843,0.7019,0.8862,1]];
        life_admin_cmdMeta set [_index,[-1,"",""]];

        {
            _x params ["_name","_minLevel","_code","_isOn"];
            private _key = _name;
            if (isLocalized _name) then {_name = localize _name;};
            private _index = _cmdList lbAdd format ["   %1",_name];
            _cmdList lbSetData [_index,_code];
            life_admin_cmdMeta set [_index,[_sectionIndex,_key,_isOn]];

            if (!(_isOn isEqualTo "") && {call compile _isOn}) then {
                _cmdList lbSetColor [_index,[0,1,0,1]]; //green = currently on
            };
        } forEach _available;
    };
} forEach _sections;

if (_selected > -1 && {_selected < lbSize _cmdList}) then {_cmdList lbSetCurSel _selected;};

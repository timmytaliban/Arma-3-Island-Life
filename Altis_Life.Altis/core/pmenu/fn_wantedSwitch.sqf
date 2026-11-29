#include "..\..\script_macros.hpp"
/*
    File: fn_wantedSwitch.sqf

    Description:
    Fills the Wanted menu's player list (2401) with either:
        "online" - Everyone online except cops (wanted players shown in red);
                   the admin Wanted Menu also lists cops
        "wanted" - Only the wanted players (from the server, fn_wantedList.sqf)
    Each row's data is [uid, name]. Keeps the selected player selected.

    PARAMETERS:
        0: STRING - "online" or "wanted"
*/
disableSerialization;
params [["_mode","wanted",[""]]];

private _display = findDisplay 2400;
if (isNull _display) exitWith {};
if !(_mode in ["online","wanted"]) then {_mode = "wanted";};
life_wanted_mode = _mode;

//Show which view is active
(_display displayCtrl 2408) ctrlSetTextColor ([[0.6,0.6,0.6,1],[1,1,1,1]] select (_mode isEqualTo "online"));
(_display displayCtrl 2409) ctrlSetTextColor ([[0.6,0.6,0.6,1],[1,1,1,1]] select (_mode isEqualTo "wanted"));

private _list = _display displayCtrl 2401;
private _wantedUIDs = life_wanted_cache apply {_x select 0};
lbClear _list;

//[uid, name, label, is wanted]
private _rows = [];
if (_mode isEqualTo "wanted") then {
    {_rows pushBack [_x select 0, _x select 1, _x select 1, true];} forEach life_wanted_cache;
} else {
    {
        //Police: no cops in the list. The admin Wanted Menu (fn_adminWanted.sqf) lists everyone
        if (isPlayer _x && {life_admin_wantedMode || {!(side _x isEqualTo west)}}) then {
            private _uid = getPlayerUID _x;
            private _name = _x getVariable ["realname",name _x];
            private _side = switch (side _x) do {case west: {"Cop"}; case civilian: {"Civ"}; case independent: {"Medic"}; default {"Unknown"};};
            _rows pushBack [_uid, _name, format ["%1 - %2",_name,_side], _uid in _wantedUIDs];
        };
    } forEach playableUnits;
};

if (_rows isEqualTo []) exitWith {
    _list lbAdd localize (["STR_Wanted_NoPlayers","STR_Wanted_NoCriminals"] select (_mode isEqualTo "wanted"));
    lbClear (_display displayCtrl 2402);
    ctrlSetText [2403,""];
    life_wanted_selected = [];
};

private _reselect = -1;
{
    _x params ["_uid","_name","_label","_isWanted"];
    private _index = _list lbAdd _label;
    _list lbSetData [_index,str [_uid,_name]];
    if (_isWanted) then {_list lbSetColor [_index,[1,0.35,0.35,1]];};
    if (!(life_wanted_selected isEqualTo []) && {_uid isEqualTo (life_wanted_selected select 0)}) then {_reselect = _index;};
} forEach _rows;

if (_reselect > -1) then {
    _list lbSetCurSel _reselect; //Reloads their charges (fn_wantedGrab.sqf)
} else {
    life_wanted_selected = [];
    lbClear (_display displayCtrl 2402);
    ctrlSetText [2403,""];
};

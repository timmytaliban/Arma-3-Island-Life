#include "..\..\script_macros.hpp"
/*
    File: fn_adminLicenseList.sqf

    Description:
    Fills the admin menu's license list (2919) with a player's licenses,
    sent back by that player's game (fn_adminLicenseClient.sqf):
        - Current Licenses    (A-Z)
        - Available Licenses  (A-Z, the rest for their side)
    Keeps the selected license selected after a refresh.

    PARAMETERS:
        0: OBJECT - The player
        1: ARRAY  - [[license class, has it], ...]
*/
disableSerialization;
params [
    ["_target",objNull,[objNull]],
    ["_entries",[],[[]]]
];

if (!life_admin_licenseMode || {!(_target isEqualTo life_admin_licTarget)}) exitWith {}; //Panel closed / another player selected
private _display = findDisplay 2900;
if (isNull _display) exitWith {};
private _list = _display displayCtrl 2919;

private _selected = if (lbCurSel _list < 0) then {""} else {_list lbData (lbCurSel _list)};

//[sort key, name, class, has it]
private _current = [];
private _available = [];
{
    _x params [["_class","",[""]],["_has",false,[false]]];
    if (isClass (missionConfigFile >> "Licenses" >> _class)) then {
        private _name = M_CONFIG(getText,"Licenses",_class,"displayName");
        if (isLocalized _name) then {_name = localize _name;};
        ([_available,_current] select _has) pushBack [toLower _name,_name,_class];
    };
} forEach _entries;
_current sort true;
_available sort true;

lbClear _list;
{
    _x params ["_header","_licenses","_has"];
    private _index = _list lbAdd format ["- %1 -",localize _header];
    _list lbSetData [_index,""];
    _list lbSetColor [_index,[0.3843,0.7019,0.8862,1]];

    if (_licenses isEqualTo []) then {
        _index = _list lbAdd format ["   %1",localize "STR_Admin_LicenseEmpty"];
        _list lbSetData [_index,""];
        _list lbSetColor [_index,[0.6,0.6,0.6,1]];
    };
    {
        _x params ["","_name","_class"];
        _index = _list lbAdd format ["   %1",_name];
        _list lbSetData [_index,_class];
        _list lbSetValue [_index,[0,1] select _has];
        if (_class isEqualTo _selected) then {_list lbSetCurSel _index;};
    } forEach _licenses;
} forEach [
    ["STR_Admin_LicenseCurrent",_current,true],
    ["STR_Admin_LicenseAvailable",_available,false]
];

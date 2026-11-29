#include "..\..\script_macros.hpp"
/*
    File: fn_policeRevokeList.sqf

    Description:
    Fills the Police Menu's Revoke License list (9971) with the civilian
    licenses a player holds (A-Z), each with a tick box. Sent by that
    player's game (fn_policeRevokeClient.sqf) after a lookup or a revoke.

    PARAMETERS:
        0: OBJECT - The player
        1: ARRAY  - License classes they hold
*/
#define TICK_ON "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_checked_ca.paa"
#define TICK_OFF "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_unchecked_ca.paa"

disableSerialization;
params [
    ["_target",objNull,[objNull]],
    ["_held",[],[[]]]
];

if (!life_police_rvMode || {!(_target isEqualTo life_police_rvTarget)}) exitWith {}; //Panel closed / another player selected
private _display = findDisplay 9950;
if (isNull _display) exitWith {};
private _list = _display displayCtrl 9971;

//[sort key, name, class]
private _rows = [];
{
    if (_x isEqualType "" && {isClass (missionConfigFile >> "Licenses" >> _x)}) then {
        private _name = M_CONFIG(getText,"Licenses",_x,"displayName");
        if (isLocalized _name) then {_name = localize _name;};
        _rows pushBack [toLower _name,_name,_x];
    };
} forEach _held;
_rows sort true;

//Keep ticks only for licenses they still have
life_police_rvChecked = life_police_rvChecked select {_x in _held};

lbClear _list;
if (_rows isEqualTo []) exitWith {
    private _index = _list lbAdd localize "STR_Police_RvNoLicenses";
    _list lbSetColor [_index,[0.6,0.6,0.6,1]];
};

{
    _x params ["","_name","_class"];
    private _index = _list lbAdd _name;
    _list lbSetData [_index,_class];
    _list lbSetPicture [_index,[TICK_OFF,TICK_ON] select (_class in life_police_rvChecked)];
} forEach _rows;

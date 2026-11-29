#include "..\..\script_macros.hpp"
/*
    File: fn_adminPlayerItemsList.sqf

    Description:
    Fills the admin menu's Player Virtual Items list (2961) with a player's
    virtual items, A-Z: icon, name and quantity ("Apple [x5]"), with a
    tick box on the right. Sent by that player's game (fn_adminPlayerItemsClient.sqf).
    Keeps ticks on items they still have.

    PARAMETERS:
        0: OBJECT - The player
        1: ARRAY  - [[item class, quantity], ...]
        2: ARRAY  - [carry weight, max weight]
*/
#define TICK_ON "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_checked_ca.paa"
#define TICK_OFF "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_unchecked_ca.paa"

disableSerialization;
params [
    ["_target",objNull,[objNull]],
    ["_items",[],[[]]],
    ["_weight",[0,0],[[]]]
];

if (!life_admin_pitemsMode || {!(_target isEqualTo life_admin_piTarget)}) exitWith {}; //Panel closed / another player selected
private _display = findDisplay 2900;
if (isNull _display) exitWith {};
private _list = _display displayCtrl 2961;

//[sort key, name, class, quantity, icon]
private _rows = [];
{
    _x params [["_class","",[""]],["_qty",0,[0]]];
    if (_qty > 0 && {isClass (missionConfigFile >> "VirtualItems" >> _class)}) then {
        private _name = M_CONFIG(getText,"VirtualItems",_class,"displayName");
        if (isLocalized _name) then {_name = localize _name;};
        _rows pushBack [toLower _name,_name,_class,_qty,M_CONFIG(getText,"VirtualItems",_class,"icon")];
    };
} forEach _items;
_rows sort true;

private _held = _rows apply {_x select 2};
life_admin_piChecked = life_admin_piChecked select {_x in _held};

lbClear _list;
//Weight header row (does nothing when ticked)
_weight params [["_carry",0],["_max",0]];
private _index = _list lbAdd format ["- %1 (%2 / %3) -",localize "STR_Admin_PItems",_carry,_max];
_list lbSetData [_index,""];
_list lbSetColor [_index,[0.3843,0.7019,0.8862,1]];

if (_rows isEqualTo []) exitWith {
    _index = _list lbAdd localize "STR_Admin_PItemsNone";
    _list lbSetColor [_index,[0.6,0.6,0.6,1]];
};

{
    _x params ["","_name","_class","_qty","_icon"];
    _index = _list lbAdd format ["%1 [x%2]",_name,_qty];
    _list lbSetData [_index,_class];
    if !(_icon isEqualTo "") then {_list lbSetPicture [_index,_icon];}; //Item icon next to the name
    _list lbSetPictureRight [_index,[TICK_OFF,TICK_ON] select (_class in life_admin_piChecked)]; //Tick box on the right
} forEach _rows;

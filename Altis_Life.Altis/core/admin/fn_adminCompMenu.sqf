#include "..\..\script_macros.hpp"
/*
    File: fn_adminCompMenu.sqf

    Description:
    Sets up the Compensate dialog (compensate.hpp): fills the player list
    and pre-selects whoever is selected in the admin menu's player list.
*/
disableSerialization;
waitUntil {!isNull (findDisplay 9920)};

private _display = findDisplay 9920;
(_display displayCtrl 9921) ctrlSetStructuredText parseText localize "STR_Admin_Amount";

private _list = _display displayCtrl 9923;
lbClear _list;

//Whoever is selected in the admin menu underneath
private _adminSel = "";
private _adminList = CONTROL(2900,2902);
if (!isNull _adminList && {lbCurSel _adminList > -1}) then {_adminSel = _adminList lbData (lbCurSel _adminList);};

{
    private _side = switch (side _x) do {case west: {"Cop"}; case civilian: {"Civ"}; case independent: {"Medic"}; default {"Unknown"};};
    private _index = _list lbAdd format ["%1 - %2",_x getVariable ["realname",name _x],_side];
    _list lbSetData [_index,str _x];
    if ((str _x) isEqualTo _adminSel) then {_list lbSetCurSel _index;};
} forEach playableUnits;

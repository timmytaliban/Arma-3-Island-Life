#include "..\..\script_macros.hpp"
/*
    File: fn_adminPlayerItems.sqf

    Description:
    The admin menu's Player Virtual Items panel. Lists the virtual items the
    player selected on the right is carrying, with tick boxes (double-click
    a row to tick / untick). Enter a quantity and a short justification and
    press Remove: that quantity of each ticked item is removed (never more
    than they have).

    Virtual items live on the player's own machine, so requests go through
    the server (TON_fnc_adminPlayerItems, which checks your admin level).
    Their game removes the items, saves, tells them in chat, and sends back
    what they have left (fn_adminPlayerItemsList.sqf).

    PARAMETERS:
        0: STRING - "toggle"  Open / close the panel
                    "refresh" Load the selected player's items
                    "tick"    A row was double-clicked: tick / untick it
                    "remove"  Remove the ticked items
*/
#define MIN_ADMIN_LEVEL 4
#define TICK_ON "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_checked_ca.paa"
#define TICK_OFF "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_unchecked_ca.paa"

disableSerialization;
params [["_mode","",[""]]];

private _display = findDisplay 2900;
if (isNull _display) exitWith {};
if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {hint localize "STR_ANOTF_ErrorLevel";};

private _list = _display displayCtrl 2961;
private _target = lbData [2902,lbCurSel 2902];
_target = if (_target isEqualTo "") then {objNull} else {call compile format ["%1",_target]};
if (isNil "_target") then {_target = objNull;};

switch (_mode) do {
    case "toggle": {
        if (life_admin_pitemsMode) exitWith {["info"] call life_fnc_adminSetPanel;};
        ["pitems"] call life_fnc_adminSetPanel;
        (_display displayCtrl 2962) ctrlSetText "1";
        (_display displayCtrl 2966) ctrlSetText "";
        ["refresh"] call life_fnc_adminPlayerItems;
    };

    case "refresh": {
        life_admin_piTarget = _target;
        life_admin_piChecked = [];
        lbClear _list;
        if (isNull _target) exitWith {_list lbAdd localize "STR_ANOTF_SelectPlayer";};

        _list lbAdd localize "STR_Wanted_Loading";
        [player,_target,"query"] remoteExec ["TON_fnc_adminPlayerItems",RSERV];
    };

    case "tick": {
        private _index = lbCurSel _list;
        if (_index < 0) exitWith {};
        private _class = _list lbData _index;
        if (_class isEqualTo "") exitWith {};

        if (_class in life_admin_piChecked) then {
            life_admin_piChecked deleteAt (life_admin_piChecked find _class);
            _list lbSetPictureRight [_index,TICK_OFF];
        } else {
            life_admin_piChecked pushBack _class;
            _list lbSetPictureRight [_index,TICK_ON];
        };
    };

    case "remove": {
        if (isNull life_admin_piTarget) exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        if (life_admin_piChecked isEqualTo []) exitWith {hint localize "STR_Admin_PItemsNoneTicked";};

        private _text = ctrlText (_display displayCtrl 2962);
        if !([_text] call TON_fnc_isnumber) exitWith {hint localize "STR_NOTF_notNumberFormat";};
        private _amount = parseNumber _text;
        if (_amount <= 0) exitWith {hint localize "STR_NOTF_notNumberFormat";};

        private _justification = ctrlText (_display displayCtrl 2966);
        while {(_justification select [0,1]) isEqualTo " "} do {_justification = _justification select [1];};
        if (_justification isEqualTo "") exitWith {hint localize "STR_Police_RvNoJustification";};

        [player,life_admin_piTarget,"remove",+life_admin_piChecked,_amount,_justification] remoteExec ["TON_fnc_adminPlayerItems",RSERV];
        (_display displayCtrl 2966) ctrlSetText "";
    };
};

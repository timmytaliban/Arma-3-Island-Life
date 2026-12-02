#include "..\..\..\script_macros.hpp"
/*
    File: fn_saItems.sqf

    Description:
    The Super Admin Menu's Manage Virtual Items (centre): the selected
    player's virtual items for the side picked in the title bar dropdown,
    with tick boxes (double-click a row). Enter a quantity and a short
    justification and press Remove: that quantity of each ticked item is
    removed (never more than they have).
    Works online and offline (TON_fnc_saPlayerEdit): if they're online and
    playing that side their game removes them (and tells them in chat);
    otherwise their saved items for that side are changed in the database.
    The list comes back to fn_saPanelData.sqf.

    PARAMETERS:
        0: STRING - "toggle"  Open / close the panel
                    "refresh" Load the selected player's items for the side picked
                    "tick"    A row was double-clicked: tick / untick it
                    "remove"  Remove the ticked items
*/
#define MIN_ADMIN_LEVEL 4
#define TICK_ON "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_checked_ca.paa"
#define TICK_OFF "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_unchecked_ca.paa"

disableSerialization;
params [["_mode","",[""]]];

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {};
private _display = findDisplay 3100;
if (isNull _display) exitWith {};
private _list = _display displayCtrl 3130;

switch (_mode) do {
    case "toggle": {
        if (life_sa_panel isEqualTo "items") exitWith {["info"] call life_fnc_saSetPanel;};
        ["items"] call life_fnc_saSetPanel;
        (_display displayCtrl 3131) ctrlSetText "1";
        (_display displayCtrl 3133) ctrlSetText "";
        ["refresh"] call life_fnc_saItems;
    };

    case "refresh": {
        life_sa_itemsChecked = [];
        lbClear _list;
        if (life_sa_selected isEqualTo "") exitWith {_list lbAdd localize "STR_ANOTF_SelectPlayer";};
        _list lbAdd localize "STR_Wanted_Loading";
        [player,life_sa_selected,life_sa_side,"items",[]] remoteExec ["TON_fnc_saPlayerEdit",RSERV];
    };

    case "tick": {
        private _index = lbCurSel _list;
        if (_index < 0) exitWith {};
        private _class = _list lbData _index;
        if (_class isEqualTo "") exitWith {};

        if (_class in life_sa_itemsChecked) then {
            life_sa_itemsChecked deleteAt (life_sa_itemsChecked find _class);
            _list lbSetPictureRight [_index,TICK_OFF];
        } else {
            life_sa_itemsChecked pushBack _class;
            _list lbSetPictureRight [_index,TICK_ON];
        };
    };

    case "remove": {
        if (life_sa_selected isEqualTo "") exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        if (life_sa_itemsChecked isEqualTo []) exitWith {hint localize "STR_Admin_PItemsNoneTicked";};

        private _text = ctrlText (_display displayCtrl 3131);
        if !([_text] call TON_fnc_isnumber) exitWith {hint localize "STR_NOTF_notNumberFormat";};
        private _amount = parseNumber _text;
        if (_amount <= 0) exitWith {hint localize "STR_NOTF_notNumberFormat";};

        private _justification = ctrlText (_display displayCtrl 3133);
        while {(_justification select [0,1]) isEqualTo " "} do {_justification = _justification select [1];};
        if (_justification isEqualTo "") exitWith {hint localize "STR_Police_RvNoJustification";};

        [player,life_sa_selected,life_sa_side,"itemsRemove",[+life_sa_itemsChecked,_amount,_justification]] remoteExec ["TON_fnc_saPlayerEdit",RSERV];
        (_display displayCtrl 3133) ctrlSetText "";
    };
};

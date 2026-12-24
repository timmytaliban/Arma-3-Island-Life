#include "..\..\script_macros.hpp"
/*
    File: fn_adminVehicles.sqf

    Description:
    The Super Admin Menu's Manage Vehicles (centre, Super Admin Menu only):
    every vehicle the selected player owns for the side picked in the title
    bar dropdown (not destroyed), online or offline. Each row shows the name,
    plate, In garage / Out, fuel and damage, with a tick box on the right
    (double-click a row). For the ticked vehicles:
        Repair  - no damage
        Refuel  - full tank
        Delete  - removed from their garage for good (asks to confirm). If one is
                  out in the world it's removed there too (anyone inside is put out).
    Done on the server (TON_fnc_adminPlayerEdit, level 5) in the database, and on
    the vehicle itself if it's out. The list comes back to fn_adminPanelData.sqf.

    PARAMETERS:
        0: STRING - "toggle"  Open / close the panel
                    "refresh" Load the selected player's vehicles for the side picked
                    "tick"    A row was double-clicked: tick / untick it
                    "removeItems" Remove the ticked trunk items (whole stacks)
                    "repair" / "refuel"
                    "delete"  (must be spawned: asks to confirm)
*/
#define MIN_ADMIN_LEVEL 4
#define TICK_ON "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_checked_ca.paa"
#define TICK_OFF "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_unchecked_ca.paa"

disableSerialization;
params [["_mode","",[""]]];

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {};
private _display = findDisplay 3100;
if (isNull _display) exitWith {};
private _list = _display displayCtrl 3160;

switch (_mode) do {
    case "toggle": {
        if (life_sa_panel isEqualTo "vehicles") exitWith {["info"] call life_fnc_adminMenuPanel;};
        ["vehicles"] call life_fnc_adminMenuPanel;
        ["refresh"] call life_fnc_adminVehicles;
    };

    case "refresh": {
        life_sa_vehChecked = [];
        life_sa_trunkChecked = [];
        lbClear _list;
        if (life_sa_selected isEqualTo "") exitWith {_list lbAdd localize "STR_ANOTF_SelectPlayer";};
        _list lbAdd localize "STR_Wanted_Loading";
        [player,life_sa_selected,life_sa_side,"vehicles",[]] remoteExec ["TON_fnc_adminPlayerEdit",RSERV];
    };

    case "tick": {
        private _index = lbCurSel _list;
        if (_index < 0) exitWith {};
        private _data = _list lbData _index;
        if (_data isEqualTo "") exitWith {};

        //"v:<id>" = a vehicle, "i:<id>:<class>" = an item in its trunk
        private _isItem = (_data select [0,2]) isEqualTo "i:";
        private _checked = [life_sa_vehChecked,life_sa_trunkChecked] select _isItem;
        private _key = if (_isItem) then {_data select [2]} else {parseNumber (_data select [2])};

        if (_key in _checked) then {
            _checked deleteAt (_checked find _key);
            _list lbSetPictureRight [_index,TICK_OFF];
        } else {
            _checked pushBack _key;
            _list lbSetPictureRight [_index,TICK_ON];
        };
    };

    case "removeItems": {
        //Whole stacks of the ticked trunk items
        if (life_sa_selected isEqualTo "") exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        if (life_sa_trunkChecked isEqualTo []) exitWith {hint localize "STR_SA_VehNoItemsTicked";};
        private _pairs = life_sa_trunkChecked apply {
            private _parts = _x splitString ":";
            [parseNumber (_parts select 0),(_parts select [1]) joinString ":"]
        };
        [player,life_sa_selected,life_sa_side,"vehItemsRemove",[_pairs]] remoteExec ["TON_fnc_adminPlayerEdit",RSERV];
    };

    case "repair";
    case "refuel": {
        if (life_sa_selected isEqualTo "") exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        if (life_sa_vehChecked isEqualTo []) exitWith {hint localize "STR_SA_VehNoneTicked";};
        [player,life_sa_selected,life_sa_side,["vehRefuel","vehRepair"] select (_mode isEqualTo "repair"),[+life_sa_vehChecked]] remoteExec ["TON_fnc_adminPlayerEdit",RSERV];
    };

    case "delete": {
        if (life_sa_selected isEqualTo "") exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        if (life_sa_vehChecked isEqualTo []) exitWith {hint localize "STR_SA_VehNoneTicked";};
        private _ids = +life_sa_vehChecked;
        private _uid = life_sa_selected;
        private _flag = life_sa_side;

        private _yes = [
            format [localize "STR_SA_VehDeleteConfirm",count _ids],
            localize "STR_SA_ManageVehicles",
            localize "STR_Global_Yes",
            localize "STR_Global_No"
        ] call BIS_fnc_guiMessage;
        if (!_yes) exitWith {hint localize "STR_NOTF_ActionCancel";};
        [player,_uid,_flag,"vehDelete",[_ids]] remoteExec ["TON_fnc_adminPlayerEdit",RSERV];
    };
};

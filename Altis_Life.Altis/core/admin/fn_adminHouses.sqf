#include "..\..\script_macros.hpp"
/*
    File: fn_adminHouses.sqf

    Description:
    The Super Admin Menu's Manage Houses (centre, Super Admin Menu only), for
    the selected player (online or offline). Houses are civilian only, so the
    side dropdown doesn't change it. Two views:

      Houses - every house they own (name, grid, garage, number of storage boxes and placeables), and a map
               showing the selected one. Info: open it. Force Sale: sell it for them (house,
               garage and the virtual items in its storage are paid into their bank).
               Delete: the same, but nothing is paid. Both ask to confirm.

      Info   - that house's storage boxes and House Placeables (Config_Placeables.hpp, after the
               boxes) and what's in each. The button at the top
               switches between Virtual Items and Arma Gear (weapons, magazines,
               items, backpacks). Items have icons and tick boxes (double-click).
               Enter an amount and press Remove Items: up to that many of each
               ticked item is removed. Back to Houses returns to the list.

    Read / changed on the server (TON_fnc_adminPlayerEdit "houses" / "houseItemsRemove",
    level 5): boxes of an online owner are changed live in the world (and saved),
    otherwise in the database. The data comes back to fn_adminPanelData.sqf, which
    stores it (life_sa_houseData) and calls "render".

    PARAMETERS:
        0: STRING - "toggle"  Open / close the panel (Houses view)
                    "refresh" Ask the server for the selected player's houses
                    "render"  Draw the current view from life_sa_houseData
                    "info"    Open the house selected in the Houses view
                    "back"    Back to the Houses view
                    "show"    Switch the Info view between Virtual Items and Arma Gear
                    "select"  Houses view: a house was selected (map)
                    "sell" / "delete"  Force Sale / Delete the selected house (must be spawned: confirm)
                    "tick"    A row was double-clicked: tick / untick it
                    "remove"  Remove the ticked items
*/
#define MIN_ADMIN_LEVEL 4
#define TICK_ON "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_checked_ca.paa"
#define TICK_OFF "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_unchecked_ca.paa"
#define BLUE [0.3843,0.7019,0.8862,1]
#define GREY [0.6,0.6,0.6,1]

disableSerialization;
params [["_mode","",[""]]];

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {};
private _display = findDisplay 3100;
if (isNull _display) exitWith {};
private _list = _display displayCtrl 3180;

//Show the controls for the view, and move the list (Info view has the Virtual Items / Arma Gear button above it)
private _fnc_view = {
    private _info = life_sa_houseView isEqualTo "info";
    {(_display displayCtrl _x) ctrlShow !_info;} forEach [3182,3187,3188,3189]; //Info, map, Force Sale, Delete
    {(_display displayCtrl _x) ctrlShow _info;} forEach [3183,3184,3185,3186]; //Back to Houses, Show, amount, Remove Items
    private _pos = ctrlPosition _list;
    _pos set [1,[0.157,0.19] select _info];
    _pos set [3,[0.3,0.465] select _info]; //Houses view: the map is under the list
    _pos set [1,(_pos select 1) * safezoneH + safezoneY];
    _pos set [3,(_pos select 3) * safezoneH];
    _list ctrlSetPosition _pos;
    _list ctrlCommit 0;
    (_display displayCtrl 3184) ctrlSetText localize (["STR_SA_HouseShowVirtual","STR_SA_HouseShowGear"] select (life_sa_houseShow isEqualTo "gear"));
};

//Map (Houses view): centre on the selected house; the map's onDraw puts a red dot at life_sa_houseMapPos
private _fnc_mapShow = {
    private _house = life_sa_houseData param [life_sa_houseData findIf {(_x select 0) isEqualTo life_sa_houseId},[]];
    life_sa_houseMapPos = if (_house isEqualTo [] || {count (_house select 2) < 2}) then {[]} else {_house select 2};
    if (life_sa_houseMapPos isEqualTo []) exitWith {};
    private _map = _display displayCtrl 3187;
    _map ctrlMapAnimAdd [0.5,0.06,life_sa_houseMapPos];
    ctrlMapAnimCommit _map;
};

private _fnc_row = {
    params ["_text","_colour",["_data",""],["_pic",""]];
    private _index = _list lbAdd _text;
    _list lbSetData [_index,_data];
    _list lbSetColor [_index,_colour];
    if !(_pic isEqualTo "" || {(_pic select [0,1]) isEqualTo "#"}) then {_list lbSetPicture [_index,_pic];};
    _index
};

switch (_mode) do {
    case "toggle": {
        if (life_sa_panel isEqualTo "houses") exitWith {["info"] call life_fnc_adminMenuPanel;};
        ["houses"] call life_fnc_adminMenuPanel;
        life_sa_houseView = "list";
        life_sa_houseId = -1;
        life_sa_houseChecked = [];
        call _fnc_view;
        ["refresh"] call life_fnc_adminHouses;
    };

    case "refresh": {
        life_sa_houseData = [];
        lbClear _list;
        if (life_sa_selected isEqualTo "") exitWith {_list lbAdd localize "STR_ANOTF_SelectPlayer";};
        //Another player: back to their house list
        if !(life_sa_houseUid isEqualTo life_sa_selected) then {
            life_sa_houseUid = life_sa_selected;
            life_sa_houseView = "list";
            life_sa_houseId = -1;
            life_sa_houseChecked = [];
            call _fnc_view;
        };
        _list lbAdd localize "STR_Wanted_Loading";
        [player,life_sa_selected,"civ","houses",[]] remoteExec ["TON_fnc_adminPlayerEdit",RSERV];
    };

    case "info": {
        private _sel = lbCurSel _list;
        private _data = if (_sel < 0) then {""} else {_list lbData _sel};
        if !((_data select [0,2]) isEqualTo "h:") exitWith {hint localize "STR_SA_HouseSelectFirst";};
        life_sa_houseId = parseNumber (_data select [2]);
        life_sa_houseView = "info";
        life_sa_houseChecked = [];
        (_display displayCtrl 3185) ctrlSetText "1";
        call _fnc_view;
        ["render"] call life_fnc_adminHouses;
    };

    case "select": {
        //Houses view: a house was selected, show it on the map
        if !(life_sa_houseView isEqualTo "list") exitWith {};
        private _sel = lbCurSel _list;
        private _data = if (_sel < 0) then {""} else {_list lbData _sel};
        if !((_data select [0,2]) isEqualTo "h:") exitWith {};
        life_sa_houseId = parseNumber (_data select [2]);
        call _fnc_mapShow;
    };

    case "sell";
    case "delete": {
        //Must be spawned (asks to confirm)
        if (life_sa_selected isEqualTo "") exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        private _house = life_sa_houseData param [life_sa_houseData findIf {(_x select 0) isEqualTo life_sa_houseId},[]];
        if (_house isEqualTo [] || {!(life_sa_houseView isEqualTo "list")}) exitWith {hint localize "STR_SA_HouseSelectFirst";};
        private _hName = getText (configFile >> "CfgVehicles" >> (_house select 1) >> "displayName");
        if (_hName isEqualTo "") then {_hName = localize "STR_SA_House";};
        private _sell = _mode isEqualTo "sell";
        private _uid = life_sa_selected;
        private _houseId = life_sa_houseId;

        private _yes = [
            format [localize (["STR_SA_HouseDeleteConfirm","STR_SA_HouseSellConfirm"] select _sell),_hName,mapGridPosition (_house select 2)],
            localize (["STR_SA_HouseDelete","STR_SA_HouseForceSale"] select _sell),
            localize "STR_Global_Yes",
            localize "STR_Global_No"
        ] call BIS_fnc_guiMessage;
        if (!_yes) exitWith {hint localize "STR_NOTF_ActionCancel";};
        [player,_uid,"civ","houseSell",[_houseId,_sell]] remoteExec ["TON_fnc_adminPlayerEdit",RSERV];
    };

    case "back": {
        life_sa_houseView = "list";
        life_sa_houseChecked = [];
        call _fnc_view;
        ["render"] call life_fnc_adminHouses;
    };

    case "show": {
        life_sa_houseShow = ["gear","virtual"] select (life_sa_houseShow isEqualTo "gear");
        call _fnc_view;
        ["render"] call life_fnc_adminHouses;
    };

    case "tick": {
        private _index = lbCurSel _list;
        if (_index < 0) exitWith {};
        private _data = _list lbData _index;
        if !((_data select [0,2]) isEqualTo "t:") exitWith {};
        private _key = _data select [2];
        if (_key in life_sa_houseChecked) then {
            life_sa_houseChecked deleteAt (life_sa_houseChecked find _key);
            _list lbSetPictureRight [_index,TICK_OFF];
        } else {
            life_sa_houseChecked pushBack _key;
            _list lbSetPictureRight [_index,TICK_ON];
        };
    };

    case "remove": {
        if (life_sa_selected isEqualTo "") exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        if (life_sa_houseChecked isEqualTo []) exitWith {hint localize "STR_SA_HouseNoneTicked";};
        private _text = ctrlText (_display displayCtrl 3185);
        if !([_text] call TON_fnc_isnumber) exitWith {hint localize "STR_NOTF_notNumberFormat";};
        private _amount = floor (parseNumber _text);
        if (_amount <= 0) exitWith {hint localize "STR_NOTF_notNumberFormat";};

        //"boxId|kind|class" -> [box id, "v" or 0-3, class, false]; House Placeables "p<id>|kind|class" -> [id, kind, class, true]
        private _picks = life_sa_houseChecked apply {
            private _parts = _x splitString "|";
            private _kind = _parts select 1;
            private _store = _parts select 0;
            private _isPl = (_store select [0,1]) isEqualTo "p";
            [parseNumber ([_store,_store select [1]] select _isPl),[parseNumber _kind,"v"] select (_kind isEqualTo "v"),(_parts select [2]) joinString "|",_isPl]
        };
        [player,life_sa_selected,"civ","houseItemsRemove",[_picks,_amount]] remoteExec ["TON_fnc_adminPlayerEdit",RSERV];
    };

    case "render": {
        lbClear _list;

        //--- Houses view
        if (life_sa_houseView isEqualTo "list") exitWith {
            [format ["- %1 (%2) -",localize "STR_SA_ManageHouses",count life_sa_houseData],BLUE] call _fnc_row;
            if (life_sa_houseData isEqualTo []) exitWith {[localize "STR_SA_HouseNone",GREY] call _fnc_row;};
            {
                _x params ["_hId","_hClass","_pos","_garage","_boxes",["_placeables",[]]];
                private _hName = getText (configFile >> "CfgVehicles" >> _hClass >> "displayName");
                if (_hName isEqualTo "") then {_hName = localize "STR_SA_House";};
                private _grid = if (count _pos >= 2) then {mapGridPosition _pos} else {"?"};
                private _index = [format ["%1  |  %2 %3  |  %4 %5  |  %6 %7  |  %8 %9",_hName,localize "STR_SA_Grid",_grid,
                    localize "STR_SA_HouseGarage",localize (["STR_Global_No","STR_Global_Yes"] select _garage),localize "STR_SA_HouseBoxes",count _boxes,
                    localize "STR_SA_HousePlaceables",count _placeables],
                    [1,0.8,0.3,1],format ["h:%1",_hId]] call _fnc_row;
                if (_hId isEqualTo life_sa_houseId) then {_list lbSetCurSel _index;};
            } forEach life_sa_houseData;

            //Nothing (or a house that's gone) selected: the first house
            if ((life_sa_houseData findIf {(_x select 0) isEqualTo life_sa_houseId}) < 0 && {!(life_sa_houseData isEqualTo [])}) then {
                life_sa_houseId = (life_sa_houseData select 0) select 0;
                _list lbSetCurSel 1; //Row 0 is the title
            };
            call _fnc_mapShow;
        };

        //--- Info view: the house picked
        private _house = life_sa_houseData param [life_sa_houseData findIf {(_x select 0) isEqualTo life_sa_houseId},[]];
        if (_house isEqualTo []) exitWith {[localize "STR_SA_HouseGone",GREY] call _fnc_row;}; //Sold meanwhile
        _house params ["_hId","_hClass","_pos","_garage","_boxes",["_placeables",[]]];
        private _hName = getText (configFile >> "CfgVehicles" >> _hClass >> "displayName");
        if (_hName isEqualTo "") then {_hName = localize "STR_SA_House";};
        [format ["%1  |  %2 %3",_hName,localize "STR_SA_Grid",if (count _pos >= 2) then {mapGridPosition _pos} else {"?"}],[1,0.8,0.3,1]] call _fnc_row;
        if (_boxes isEqualTo [] && {_placeables isEqualTo []}) exitWith {[format ["      %1",localize "STR_SA_HouseNoBoxes"],GREY] call _fnc_row;};

        //Storage boxes, then House Placeables (Config_Placeables.hpp): [tick key prefix, name, icon, virtual items, gear, holds gear]
        //Placeables' prefix starts with "p" (their ids are separate from the boxes')
        private _stores = _boxes apply {
            _x params ["_bId","_bClass","_vItems",["_gear",[]]];
            //Storage box name: the virtual item it was placed from
            private _bItem = ["storagesmall","storagebig"] select (_bClass isEqualTo "B_supplyCrate_F");
            private _bName = M_CONFIG(getText,"VirtualItems",_bItem,"displayName");
            if (isLocalized _bName) then {_bName = localize _bName;};
            [str _bId,format ["%1 (id %2)",_bName,_bId],M_CONFIG(getText,"VirtualItems",_bItem,"icon"),_vItems,_gear,true]
        };
        {
            _x params ["_pId","_pType","_vItems",["_gear",[]]];
            private _pCfg = missionConfigFile >> "Placeables" >> "Objects" >> _pType;
            private _pName = getText (_pCfg >> "displayName");
            if (isLocalized _pName) then {_pName = localize _pName;};
            if (_pName isEqualTo "") then {_pName = _pType;};
            private _pItem = getText (_pCfg >> "item");
            private _info = if (getNumber (_pCfg >> "storage") > 0) then {""} else {format [" - %1",localize "STR_SA_HouseNoStorage"]};
            _stores pushBack ["p" + str _pId,format ["%1 (%2, id %3)%4",_pName,localize "STR_SA_HousePlaceable",_pId,_info],
                M_CONFIG(getText,"VirtualItems",_pItem,"icon"),_vItems,_gear,(getNumber (_pCfg >> "gearStorage")) isEqualTo 1];
        } forEach _placeables;

        //Keep only ticks for items that are still there
        private _present = [];
        {
            _x params ["_bId","_sName","_sIcon","_vItems","_gear","_holdsGear"];
            [format ["      %1",_sName],BLUE,"",_sIcon] call _fnc_row;
            //Placeables that hold no gear: say so in the Arma Gear view
            private _noGear = !_holdsGear && {life_sa_houseShow isEqualTo "gear"};

            //[sort key, name, amount, icon, tick key]
            private _rows = [];
            if (life_sa_houseShow isEqualTo "virtual") then {
                {
                    _x params ["_class","_qty"];
                    private _n = M_CONFIG(getText,"VirtualItems",_class,"displayName");
                    if (isLocalized _n) then {_n = localize _n;};
                    if (_n isEqualTo "") then {_n = _class;};
                    _rows pushBack [toLower _n,_n,_qty,M_CONFIG(getText,"VirtualItems",_class,"icon"),format ["%1|v|%2",_bId,_class]];
                } forEach _vItems;
            } else {
                if (_noGear) exitWith {};
                //Gear: [[classes],[counts]] for items, magazines, weapons, backpacks
                {
                    private _kind = _forEachIndex;
                    private _cfgName = ["CfgWeapons","CfgMagazines","CfgWeapons","CfgVehicles"] select _kind;
                    _x params [["_classes",[]],["_counts",[]]];
                    {
                        private _cfg = configFile >> _cfgName >> _x;
                        private _n = getText (_cfg >> "displayName");
                        if (_n isEqualTo "") then {_n = _x;};
                        _rows pushBack [toLower _n,_n,_counts param [_forEachIndex,1],getText (_cfg >> "picture"),format ["%1|%2|%3",_bId,_kind,_x]];
                    } forEach _classes;
                } forEach (_gear select {_x isEqualType []});
            };
            _rows sort true;

            if (_rows isEqualTo []) then {[format ["            %1",localize (["STR_SA_HouseBoxEmpty","STR_SA_HouseNoGear"] select _noGear)],GREY] call _fnc_row;};
            {
                _x params ["","_n","_qty","_icon","_key"];
                _present pushBack _key;
                private _index = [format ["            %1 [x%2]",_n,_qty],[0.85,0.85,0.85,1],"t:" + _key,_icon] call _fnc_row;
                _list lbSetPictureRight [_index,[TICK_OFF,TICK_ON] select (_key in life_sa_houseChecked)];
            } forEach _rows;
        } forEach _stores;
        life_sa_houseChecked = life_sa_houseChecked select {_x in _present};
    };
};

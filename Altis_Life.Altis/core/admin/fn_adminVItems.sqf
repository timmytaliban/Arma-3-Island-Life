#include "..\..\script_macros.hpp"
/*
    File: fn_adminVItems.sqf

    Description:
    The admin menu's Virtual Items mode. Swaps the centre panel between the
    player info and a list of every virtual item in Config_vItems.hpp,
    grouped by itemType (A-Z) and then by name (A-Z).

    PARAMETERS:
        0: STRING - "toggle" Switch the centre panel between player info and the item list
                    "filter" Refill the list with the items matching the search box (3039, on the title bar)
                    "hide"   Switch back to player info (menu opening, and the "Close vItems List" button)
                    "spawn"  Drop the selected item & amount on the ground in front of you
                    "give"   Give the selected item & amount to the player selected on the right
                             (goes through the server, TON_fnc_adminGiveItem; only given if it all fits)
*/
#define MIN_ADMIN_LEVEL 3
disableSerialization;
params [["_mode","",[""]]];

private _display = findDisplay 2900;
if (isNull _display) exitWith {};

if (_mode isEqualTo "hide") exitWith {["info"] call life_fnc_adminSetPanel;};

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {hint localize "STR_ANOTF_ErrorLevel";};

switch (_mode) do {
    case "toggle": {
        private _itemMode = !life_admin_vitemsMode;
        [["info","vitems"] select _itemMode] call life_fnc_adminSetPanel;

        //Fill the list (filtered by the search box, which keeps its text)
        if (_itemMode) then {["filter"] call life_fnc_adminVItems;};
    };

    case "filter": {
        //Every item, once: [type lower, name lower, type, name, class, icon], by type then name
        if (isNil "life_admin_vitemsAll") then {
            private _items = [];
            {
                private _class = configName _x;
                private _type = getText (_x >> "itemType");
                if (_type isEqualTo "") then {_type = "Item";};
                if (isLocalized _type) then {_type = localize _type;};
                private _name = getText (_x >> "displayName");
                if (isLocalized _name) then {_name = localize _name;};
                _items pushBack [toLower _type, toLower _name, _type, _name, _class, getText (_x >> "icon")];
            } forEach ("true" configClasses (missionConfigFile >> "VirtualItems"));
            _items sort true; //Case-insensitive
            life_admin_vitemsAll = _items;
        };

        //Keep the selected item selected if it's still shown
        private _list = _display displayCtrl 2913;
        private _selected = if (lbCurSel _list < 0) then {""} else {_list lbData (lbCurSel _list)};
        private _search = toLower (ctrlText (_display displayCtrl 3039));
        while {(_search select [0,1]) isEqualTo " "} do {_search = _search select [1];};

        lbClear _list;
        private _lastType = "";
        {
            _x params ["","_nameLower","_type","_name","_class","_icon"];
            //Matches the item's name or class name (e.g. "water" finds Water Bottle)
            if (_search isEqualTo "" || {_nameLower find _search > -1} || {(toLower _class) find _search > -1}) then {
                if !(_type isEqualTo _lastType) then {
                    private _index = _list lbAdd format ["- %1 -",_type];
                    _list lbSetData [_index,""];
                    _list lbSetColor [_index,[0.3843,0.7019,0.8862,1]];
                    _lastType = _type;
                };
                private _index = _list lbAdd _name;
                _list lbSetData [_index,_class];
                if !(_icon isEqualTo "") then {_list lbSetPicture [_index,_icon];};
                if (_class isEqualTo _selected) then {_list lbSetCurSel _index;};
            };
        } forEach life_admin_vitemsAll;
        if (lbSize _list isEqualTo 0) then {
            private _index = _list lbAdd localize "STR_Admin_VItemsNoMatch";
            _list lbSetData [_index,""];
            _list lbSetColor [_index,[0.6,0.6,0.6,1]];
        };
    };

    case "spawn";
    case "give": {
        private _list = _display displayCtrl 2913;
        private _item = if (lbCurSel _list < 0) then {""} else {_list lbData (lbCurSel _list)};
        if (_item isEqualTo "") exitWith {hint localize "STR_Admin_VItemsNoItem";};

        private _text = ctrlText (_display displayCtrl 2914);
        if !([_text] call TON_fnc_isnumber) exitWith {hint localize "STR_NOTF_notNumberFormat";};
        private _amount = parseNumber _text;
        if (_amount <= 0) exitWith {hint localize "STR_NOTF_notNumberFormat";};

        private _itemName = ITEM_NAME(_item);
        if (isLocalized _itemName) then {_itemName = localize _itemName;};

        if (_mode isEqualTo "spawn") then {
            //Same as dropping it from your inventory (fn_dropItem.sqf), so anyone can pick it up
            private _pos = player modelToWorld [0,1.5,0];
            _pos = [(_pos select 0),(_pos select 1),0];
            private _obj = ITEM_DROPMODEL(_item) createVehicle _pos;
            [_obj] remoteExecCall ["life_fnc_simDisable",RANY];
            _obj setPos _pos;
            _obj setVariable ["item",[_item,_amount],true];
            hint format [localize "STR_ANOTF_VItemSpawned",_amount,_itemName];
            ["STR_Admin_VItems",objNull,format ["Spawned %1x %2 at grid %3",_amount,_item,mapGridPosition player]] call life_fnc_adminLog;
        } else {
            private _target = [] call life_fnc_adminTarget;
            if (isNil "_target" || {isNull _target}) exitWith {hint localize "STR_ANOTF_SelectPlayer";};
            [player,_target,_item,_amount] remoteExec ["TON_fnc_adminGiveItem",RSERV];
        };
    };
};

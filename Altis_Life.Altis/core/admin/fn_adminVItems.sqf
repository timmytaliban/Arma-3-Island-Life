#include "..\..\script_macros.hpp"
/*
    File: fn_adminVItems.sqf

    Description:
    The admin menu's Virtual Items mode. Swaps the centre panel between the
    player info and a list of every virtual item in Config_vItems.hpp,
    grouped by itemType (A-Z) and then by name (A-Z).

    PARAMETERS:
        0: STRING - "toggle" Switch the centre panel between player info and the item list
                    "hide"   Switch back to player info (menu opening, and the "Close vItems List" button)
                    "spawn"  Drop the selected item & amount on the ground in front of you
                    "give"   Give the selected item & amount to the player selected on the right
                             (goes through the server, TON_fnc_adminGiveItem; only given if it all fits)
*/
#define MIN_ADMIN_LEVEL 4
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

        //Fill the list the first time it's shown
        private _list = _display displayCtrl 2913;
        if (_itemMode && {lbSize _list isEqualTo 0}) then {
            //[itemType, name, class, icon] for every item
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

            _items sort true; //By type, then by name (case-insensitive)

            private _lastType = "";
            {
                _x params ["","","_type","_name","_class","_icon"];
                if !(_type isEqualTo _lastType) then {
                    private _index = _list lbAdd format ["- %1 -",_type];
                    _list lbSetData [_index,""];
                    _list lbSetColor [_index,[0.3843,0.7019,0.8862,1]];
                    _lastType = _type;
                };
                private _index = _list lbAdd _name;
                _list lbSetData [_index,_class];
                if !(_icon isEqualTo "") then {_list lbSetPicture [_index,_icon];};
            } forEach _items;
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
            private _target = lbData [2902,lbCurSel 2902];
            _target = call compile format ["%1",_target];
            if (isNil "_target" || {isNull _target}) exitWith {hint localize "STR_ANOTF_SelectPlayer";};
            [player,_target,_item,_amount] remoteExec ["TON_fnc_adminGiveItem",RSERV];
        };
    };
};

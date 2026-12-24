#include "..\..\script_macros.hpp"
/*
    File: fn_adminSpawner.sqf

    Description:
    The Super Admin Menu's Virtual Item Spawner (centre): every virtual item
    (icon, name), A-Z. Select one, enter a quantity, then:
        Spawn - drop it on the ground in front of you (anyone can pick it up)
        Give  - to the player selected on the right, for the side picked in
                the title bar dropdown. Online and playing that side: straight
                into their inventory (only if it all fits). Otherwise: added to
                their saved items for that side (TON_fnc_adminPlayerEdit).

    PARAMETERS:
        0: STRING - "toggle" Open / close the panel
                    "filter" Refill the list from the search box (3145, title bar)
                    "spawn" / "give"
*/
#define MIN_ADMIN_LEVEL 2 //Same as its command (fn_adminCommands.sqf; server: fn_adminPlayerEdit.sqf LEVEL_SPAWNER)

disableSerialization;
params [["_mode","",[""]]];

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {};
private _display = findDisplay 3100;
if (isNull _display) exitWith {};
private _list = _display displayCtrl 3140;

if (_mode isEqualTo "toggle") exitWith {
    if (life_sa_panel isEqualTo "spawner") exitWith {["info"] call life_fnc_adminMenuPanel;};
    ["spawner"] call life_fnc_adminMenuPanel;
    (_display displayCtrl 3141) ctrlSetText "1";
    ["filter"] call life_fnc_adminSpawner;
};

//Fill the list with the items matching the search box (3145; name or class name, any case)
if (_mode isEqualTo "filter") exitWith {
    //Every item, once: [type lower, name lower, type, name, class, icon], by category (itemType) then name.
    //Same list (and variable) as the admin menu's Virtual Items (fn_adminVItems.sqf)
    if (isNil "life_admin_vitemsAll") then {
        private _items = [];
        {
            private _type = getText (_x >> "itemType");
            if (_type isEqualTo "") then {_type = "Item";};
            if (isLocalized _type) then {_type = localize _type;};
            private _name = getText (_x >> "displayName");
            if (isLocalized _name) then {_name = localize _name;};
            _items pushBack [toLower _type, toLower _name, _type, _name, configName _x, getText (_x >> "icon")];
        } forEach ("true" configClasses (missionConfigFile >> "VirtualItems"));
        _items sort true;
        life_admin_vitemsAll = _items;
    };

    private _selected = if (lbCurSel _list < 0) then {""} else {_list lbData (lbCurSel _list)};
    private _search = toLower (ctrlText (_display displayCtrl 3145));
    while {(_search select [0,1]) isEqualTo " "} do {_search = _search select [1];};

    lbClear _list;
    private _lastType = "";
    {
        _x params ["","_nameLower","_type","_name","_class","_icon"];
        if (_search isEqualTo "" || {_nameLower find _search > -1} || {(toLower _class) find _search > -1}) then {
            //Category header (not selectable as an item: no class)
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

private _item = if (lbCurSel _list < 0) then {""} else {_list lbData (lbCurSel _list)};
if (_item isEqualTo "") exitWith {hint localize "STR_Admin_VItemsNoItem";};
private _text = ctrlText (_display displayCtrl 3141);
if !([_text] call TON_fnc_isnumber) exitWith {hint localize "STR_NOTF_notNumberFormat";};
private _amount = floor (parseNumber _text);
if (_amount <= 0 || {_amount > 100000}) exitWith {hint localize "STR_NOTF_notNumberFormat";};
private _itemName = ITEM_NAME(_item);
if (isLocalized _itemName) then {_itemName = localize _itemName;};

switch (_mode) do {
    case "spawn": {
        //Same as dropping it from your inventory (fn_dropItem.sqf)
        private _pos = player modelToWorld [0,1.5,0];
        _pos = [_pos select 0,_pos select 1,0];
        private _obj = ITEM_DROPMODEL(_item) createVehicle _pos;
        [_obj] remoteExecCall ["life_fnc_simDisable",RANY];
        _obj setPos _pos;
        _obj setVariable ["item",[_item,_amount],true];
        hint format [localize "STR_ANOTF_VItemSpawned",_amount,_itemName];
        ["Super Admin: Virtual Item Spawner",objNull,format ["Spawned %1x %2 at grid %3",_amount,_item,mapGridPosition player]] call life_fnc_adminLog;
    };

    case "give": {
        if (life_sa_selected isEqualTo "") exitWith {hint localize "STR_ANOTF_SelectPlayer";};
        [player,life_sa_selected,life_sa_side,"itemsGive",[_item,_amount]] remoteExec ["TON_fnc_adminPlayerEdit",RSERV];
    };
};

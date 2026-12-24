#include "..\..\script_macros.hpp"
/*
    File: fn_adminPanelData.sqf

    Description:
    Receives a player's licenses or virtual items for one side and fills the
    Super Admin Menu's License Menu (3120) or Manage Virtual Items (3130)
    list. Sent by the server from the database (TON_fnc_adminPlayerEdit), or by
    the player's own game when they're online and playing that side.
    Ignored if another player / side / panel was picked meanwhile.

    PARAMETERS:
        0: STRING - "licenses" or "items"
        1: STRING - Player UID
        2: STRING - Side ("civ", "cop", "med")
        3: ARRAY  - licenses: [[license class, has it], ...]   items: [[item class, amount], ...]
        4: BOOL   - true = from the database (they're offline or playing another side)
        5: ARRAY  - (items, live only) [carry weight, max weight]
*/
#define TICK_ON "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_checked_ca.paa"
#define TICK_OFF "\A3\ui_f\data\GUI\RscCommon\RscCheckBox\CheckBox_unchecked_ca.paa"

disableSerialization;
params [
    ["_kind","",[""]],
    ["_uid","",[""]],
    ["_flag","",[""]],
    ["_data",[],[[]]],
    ["_fromDb",false,[false]],
    ["_weight",[],[[]]]
];

//Comes from the server or from the selected player's own game. It only fills a list (changes always
//go through TON_fnc_adminPlayerEdit, which checks level 5), and only for the player / side / panel open now
if !(_kind in ["licenses","items","vehicles","houses"]) exitWith {};
if (FETCH_CONST(life_adminlevel) < 1) exitWith {}; //Admin menu (each panel checks its own level)
if (!(_uid isEqualTo life_sa_selected) || {!(_flag isEqualTo life_sa_side) && {!(_kind isEqualTo "houses")}} || {!(life_sa_panel isEqualTo _kind)}) exitWith {}; //Houses are civilian only, whatever side is picked
private _display = findDisplay 3100;
[] call life_fnc_adminStatus; //Online / side may have changed since the panel opened
if (isNull _display) exitWith {};

private _fnc_header = {
    params ["_list","_text","_colour"];
    private _index = _list lbAdd _text;
    _list lbSetData [_index,""];
    _list lbSetColor [_index,_colour];
};

if (_kind isEqualTo "licenses") exitWith {
    private _list = _display displayCtrl 3120;
    private _selected = if (lbCurSel _list < 0) then {""} else {_list lbData (lbCurSel _list)};

    private _current = [];
    private _available = [];
    {
        _x params [["_class","",[""]],["_has",false,[false]]];
        if (isClass (missionConfigFile >> "Licenses" >> _class)) then {
            private _name = M_CONFIG(getText,"Licenses",_class,"displayName");
            if (isLocalized _name) then {_name = localize _name;};
            ([_available,_current] select _has) pushBack [toLower _name,_name,_class];
        };
    } forEach _data;
    _current sort true;
    _available sort true;

    lbClear _list;
    {
        _x params ["_header","_licenses","_has"];
        [_list,format ["- %1 -",localize _header],[0.3843,0.7019,0.8862,1]] call _fnc_header;
        if (_licenses isEqualTo []) then {[_list,format ["   %1",localize "STR_Admin_LicenseEmpty"],[0.6,0.6,0.6,1]] call _fnc_header;};
        {
            _x params ["","_name","_class"];
            private _index = _list lbAdd format ["   %1",_name];
            _list lbSetData [_index,_class];
            _list lbSetValue [_index,[0,1] select _has];
            if (_class isEqualTo _selected) then {_list lbSetCurSel _index;};
        } forEach _licenses;
    } forEach [["STR_Admin_LicenseCurrent",_current,true],["STR_Admin_LicenseAvailable",_available,false]];
};

//Houses: [[house id, house class, position, garage, [[box id, box class, virtual items, gear], ...]], ...]
//Stored, then drawn by fn_adminHouses.sqf (Houses list or one house's Info view)
if (_kind isEqualTo "houses") exitWith {
    life_sa_houseData = _data;
    ["render"] call life_fnc_adminHouses;
};

//Vehicles: [id, classname, plate, out, fuel 0-1, damage 0-1, found in the world, trunk virtual items [[class, amount], ...]]
//Each vehicle row (lbData "v:<id>") is followed by one row per item in its trunk (lbData "i:<id>:<class>"),
//with the item's icon. Both can be ticked (double-click): vehicles for Repair / Refuel / Delete,
//items for Remove Trunk Items.
if (_kind isEqualTo "vehicles") exitWith {
    private _list = _display displayCtrl 3160;
    life_sa_vehChecked = life_sa_vehChecked select {_x in (_data apply {_x select 0})};
    private _stillThere = [];
    {
        private _vid = _x select 0;
        {_stillThere pushBack format ["%1:%2",_vid,_x select 0];} forEach (_x param [7,[]]);
    } forEach _data;
    life_sa_trunkChecked = life_sa_trunkChecked select {_x in _stillThere};

    lbClear _list;
    [_list,format ["- %1 (%2) -",localize "STR_SA_ManageVehicles",count _data],[0.3843,0.7019,0.8862,1]] call _fnc_header;
    if (_data isEqualTo []) exitWith {[_list,localize "STR_SA_VehNone",[0.6,0.6,0.6,1]] call _fnc_header;};
    {
        _x params ["_id","_class","_plate","_out","_fuel","_damage","_inWorld",["_trunkItems",[]]];
        private _cfg = configFile >> "CfgVehicles" >> _class;
        private _name = getText (_cfg >> "displayName");
        if (_name isEqualTo "") then {_name = _class;};
        private _where = localize (["STR_SA_VehInGarage",["STR_SA_VehOutGone","STR_SA_VehOut"] select _inWorld] select _out);
        private _index = _list lbAdd format ["%1  |  %2 %3  |  %4  |  %5 %6%7  |  %8 %9%7",
            _name,localize "STR_SA_VehPlate",_plate,_where,
            localize "STR_SA_VehFuel",round (_fuel * 100),"%",
            localize "STR_SA_VehDamage",round (_damage * 100)];
        _list lbSetData [_index,format ["v:%1",_id]];
        private _pic = getText (_cfg >> "picture");
        if !(_pic isEqualTo "" || {(_pic select [0,1]) isEqualTo "#"}) then {_list lbSetPicture [_index,_pic];};
        if (_out) then {_list lbSetColor [_index,[1,0.8,0.3,1]];}; //Out in the world: orange
        _list lbSetPictureRight [_index,[TICK_OFF,TICK_ON] select (_id in life_sa_vehChecked)];

        //Its trunk: one row per virtual item, A-Z, indented and grey
        private _rows = _trunkItems apply {
            _x params ["_iClass","_qty"];
            private _n = M_CONFIG(getText,"VirtualItems",_iClass,"displayName");
            if (isLocalized _n) then {_n = localize _n;};
            if (_n isEqualTo "") then {_n = _iClass;};
            [toLower _n,_n,_iClass,_qty]
        };
        _rows sort true;
        if (_rows isEqualTo []) then {
            [_list,format ["        %1 %2",localize "STR_SA_VehTrunk",localize "STR_SA_VehTrunkEmpty"],[0.6,0.6,0.6,1]] call _fnc_header;
        };
        {
            _x params ["","_n","_iClass","_qty"];
            private _key = format ["%1:%2",_id,_iClass];
            private _row = _list lbAdd format ["        %1 [x%2]",_n,_qty];
            _list lbSetData [_row,"i:" + _key];
            _list lbSetColor [_row,[0.8,0.8,0.8,1]];
            private _icon = M_CONFIG(getText,"VirtualItems",_iClass,"icon");
            if !(_icon isEqualTo "") then {_list lbSetPicture [_row,_icon];};
            _list lbSetPictureRight [_row,[TICK_OFF,TICK_ON] select (_key in life_sa_trunkChecked)];
        } forEach _rows;
    } forEach _data;
};

//Items
private _list = _display displayCtrl 3130;
private _rows = [];
{
    _x params [["_class","",[""]],["_qty",0,[0]]];
    if (_qty > 0 && {isClass (missionConfigFile >> "VirtualItems" >> _class)}) then {
        private _name = M_CONFIG(getText,"VirtualItems",_class,"displayName");
        if (isLocalized _name) then {_name = localize _name;};
        _rows pushBack [toLower _name,_name,_class,_qty,M_CONFIG(getText,"VirtualItems",_class,"icon")];
    };
} forEach _data;
_rows sort true;
life_sa_itemsChecked = life_sa_itemsChecked select {_x in (_rows apply {_x select 2})};

lbClear _list;
private _title = localize "STR_Admin_PItems";
if (count _weight >= 2) then {_title = format ["%1 (%2 / %3)",_title,_weight select 0,_weight select 1];};
[_list,format ["- %1 -",_title],[0.3843,0.7019,0.8862,1]] call _fnc_header;
if (_rows isEqualTo []) exitWith {[_list,localize "STR_Admin_PItemsNone",[0.6,0.6,0.6,1]] call _fnc_header;};
{
    _x params ["","_name","_class","_qty","_icon"];
    private _index = _list lbAdd format ["%1 [x%2]",_name,_qty];
    _list lbSetData [_index,_class];
    if !(_icon isEqualTo "") then {_list lbSetPicture [_index,_icon];};
    _list lbSetPictureRight [_index,[TICK_OFF,TICK_ON] select (_class in life_sa_itemsChecked)];
} forEach _rows;

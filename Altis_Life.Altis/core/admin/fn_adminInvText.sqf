#include "..\..\script_macros.hpp"
/*
    File: fn_adminInvText.sqf

    Description:
    A player's inventory as structured text for the admin menus' player info:
        Virtual Inventory (weight)   - each item: icon, name [x amount], A-Z
        Player Inventory              - Hat, Glasses, Uniform, Uniform Storage, Vest, Vest Storage,
                                        Backpack, Backpack Storage, Weapons, Other Items: each item with
                                        its icon, name [x amount]
    Virtual items first, then gear.

    PARAMETERS:
        0: ARRAY - Virtual items [[class, amount], ...]
        1: ARRAY - Gear groups from fn_adminGearClasses.sqf [[title STR_ key, [class names]], ...]
        2: ARRAY - (Optional) [carry weight, max weight] for the Virtual Inventory title ([] = none)

    RETURNS:
        STRING - Structured text
*/
params [["_vItems",[],[[]]],["_gear",[],[[]]],["_weight",[],[[]]]];

private _fnc_lines = { //[[sort key, name, amount, icon], ...] -> lines
    params ["_rows"];
    _rows sort true;
    if (_rows isEqualTo []) exitWith {format ["<t color='#9A9A9A'>%1</t><br/>",localize "STR_Admin_LicenseEmpty"]};
    private _out = "";
    {
        _x params ["","_name","_qty","_icon"];
        private _img = if (_icon isEqualTo "" || {(_icon select [0,1]) isEqualTo "#"}) then {""} else {format ["<img image='%1'/> ",_icon]};
        _out = _out + format ["%1%2 [x%3]<br/>",_img,toString ((toArray _name) - [60,62,38]),_qty];
    } forEach _rows;
    _out
};

//Virtual items
private _vRows = [];
{
    _x params [["_class","",[""]],["_qty",0,[0]]];
    if (_qty > 0 && {isClass (missionConfigFile >> "VirtualItems" >> _class)}) then {
        private _name = M_CONFIG(getText,"VirtualItems",_class,"displayName");
        if (isLocalized _name) then {_name = localize _name;};
        _vRows pushBack [toLower _name,_name,_qty,M_CONFIG(getText,"VirtualItems",_class,"icon")];
    };
} forEach _vItems;

//Player Inventory: each group (Hat, Glasses, Uniform, Uniform Storage, ... Weapons, Other Items) with a small title,
//one line per kind of item with how many. Empty groups are left out. Storage A-Z; weapons keep their order
//(each weapon, then its attachments)
private _gearText = "";
{
    _x params ["_titleKey","_classes"];
    if !(_classes isEqualTo []) then {
        private _counts = [];
        private _order = [];
        {
            private _i = _order find _x;
            if (_i < 0) then {_order pushBack _x; _counts pushBack 1;} else {_counts set [_i,(_counts select _i) + 1];};
        } forEach _classes;
        private _rows = [];
        {
            private _class = _x;
            private _cfg = configNull;
            {
                if (isClass (configFile >> _x >> _class)) exitWith {_cfg = configFile >> _x >> _class;};
            } forEach ["CfgWeapons","CfgMagazines","CfgVehicles","CfgGlasses"];
            private _name = if (isNull _cfg) then {_class} else {getText (_cfg >> "displayName")};
            if (_name isEqualTo "") then {_name = _class;};
            //Sort key: A-Z, except Weapons (kept in order)
            private _key = if (_titleKey isEqualTo "STR_Admin_InvWeapons") then {_forEachIndex} else {toLower _name};
            _rows pushBack [_key,_name,_counts select _forEachIndex,if (isNull _cfg) then {""} else {getText (_cfg >> "picture")}];
        } forEach _order;
        _gearText = _gearText + format ["<t color='#B5B5B5' size='0.9'>%1</t><br/>%2",localize _titleKey,[_rows] call _fnc_lines];
    };
} forEach _gear;
if (_gearText isEqualTo "") then {_gearText = format ["<t color='#9A9A9A'>%1</t><br/>",localize "STR_Admin_LicenseEmpty"];};

private _title = localize "STR_Admin_InvVirtual";
if (count _weight >= 2) then {_title = format ["%1 (%2 / %3)",_title,_weight select 0,_weight select 1];};

format ["<t align='center' color='#62B3E2'>%1</t><br/>%2<t align='center' color='#62B3E2'>%3</t><br/>%4",
    _title,[_vRows] call _fnc_lines,localize "STR_Admin_InvGear",_gearText]

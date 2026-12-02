#include "..\..\script_macros.hpp"
/*
    File: fn_adminInfo.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Output information received to admin menu.
*/
private ["_ret","_unit","_prim","_sec","_vest","_uni","_bp","_attach","_steamName","_secondary"];
_ret = _this;
disableSerialization;

_unit = _ret select 3;
_prim = if (!(primaryWeapon _unit isEqualTo "")) then { FETCH_CONFIG2(getText,"CfgWeapons",primaryWeapon _unit,"displayName")} else {"None"};
_sec = if (!(handgunWeapon _unit isEqualTo "")) then { FETCH_CONFIG2(getText,"CfgWeapons",handgunWeapon _unit,"displayName")} else {"None"};
_vest = if (!(vest _unit isEqualTo "")) then { FETCH_CONFIG2(getText,"CfgWeapons",vest _unit,"displayName")} else {"None"};
_uni = if (!(uniform _unit isEqualTo "")) then { FETCH_CONFIG2(getText,"CfgWeapons",uniform _unit,"displayName")} else {"None"};
_bp = if (!(backpack _unit isEqualTo "")) then {FETCH_CONFIG2(getText,"CfgVehicles",backpack _unit,"displayName")} else {"None"};

_attach = [];
_secondary = [];
if (!(primaryWeapon _unit isEqualTo "")) then {
    {
        if (!(_x isEqualTo "")) then {
            _attach pushBack (FETCH_CONFIG2(getText,"CfgWeapons",_x,"displayName"));
        };
    } forEach (primaryWeaponItems _unit);
};

if (!(handgunItems _unit isEqualTo "")) then {
    {
        if (!(_x isEqualTo "")) then {
            _secondary pushBack (FETCH_CONFIG2(getText,"CfgWeapons",_x,"displayName"));
        };
    } forEach (handgunItems _unit);
};

_steamName = _ret select 4;
if (!((_ret select 4) isEqualType "")) then {
    _steamName = "Not a Steam User!";
};

if (count _attach isEqualTo 0) then {_attach = "None"};
if (count _secondary isEqualTo 0) then {_secondary = "None"};
//Name / Steam Name / Steam ID go in the read-only boxes at the top, so they can be selected and copied (Ctrl+C)
CONTROL(2900,2927) ctrlSetText (_unit getVariable ["realname",name _unit]);
CONTROL(2900,2928) ctrlSetText _steamName;
CONTROL(2900,2929) ctrlSetText (_ret select 5);

//Virtual inventory: weight, then each item (icon, name, quantity) like the Virtual Items list
_ret params ["","","","","","","",["_carry",0,[0]],["_maxWeight",0,[0]],["_vItems",[],[[]]]];
private _vText = format ["<t align='center'>Virtual Inventory (%1 / %2)</t><br/>",_carry,_maxWeight];
private _rows = [];
{
    _x params [["_class","",[""]],["_qty",0,[0]]];
    if (isClass (missionConfigFile >> "VirtualItems" >> _class)) then {
        private _name = M_CONFIG(getText,"VirtualItems",_class,"displayName");
        if (isLocalized _name) then {_name = localize _name;};
        _rows pushBack [toLower _name,_name,_qty,M_CONFIG(getText,"VirtualItems",_class,"icon")];
    };
} forEach _vItems;
_rows sort true;
if (_rows isEqualTo []) then {_vText = _vText + "None<br/>";};
{
    _x params ["","_name","_qty","_icon"];
    private _img = if (_icon isEqualTo "") then {""} else {format ["<img image='%1'/> ",_icon]};
    _vText = _vText + format ["%1%2 [x%3]<br/>",_img,_name,_qty];
} forEach _rows;

private _infoCtrl = CONTROL(2900,2903);
_infoCtrl ctrlSetStructuredText parseText format ["<t size='.7'>Player Side: %10<br/>Bank: %1<br/>Money: %2<br/>Uniform: %3<br/>Vest: %4<br/>Backpack: %5<br/>Primary: %6<br/>Handgun: %7<br/><t align='center'>Primary Attachments</t><br/>%8<br/><t align='center'>Secondary Attachments</t><br/>%9<br/>%11</t>",
[(_ret select 0)] call life_fnc_numberText,[(_ret select 1)] call life_fnc_numberText, _uni,_vest,_bp,_prim,_sec,_attach,_secondary,(_ret select 6),_vText];

//Modify Cash / Bank Money panel shows this player's current amount
life_admin_infoMoney = [_unit,_ret select 0,_ret select 1];
if !(life_admin_moneyMode isEqualTo "") then {["select"] call life_fnc_adminMoney;};

//Grow the text to fit so the panel can scroll (never smaller than the panel)
private _pos = ctrlPosition _infoCtrl;
_pos set [3,(ctrlTextHeight _infoCtrl) max (0.445 * safezoneH)];
_infoCtrl ctrlSetPosition _pos;
_infoCtrl ctrlCommit 0;

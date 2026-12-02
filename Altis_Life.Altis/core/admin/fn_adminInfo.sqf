#include "..\..\script_macros.hpp"
/*
    File: fn_adminInfo.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    A player's info, sent by their own game (TON_fnc_player_query), shown in
    the admin menu's player info: Name / Steam Name / Steam ID (copyable
    boxes), side, bank, cash, then their inventory: Virtual Inventory, then
    Arma Gear, each item line by line with its icon (fn_adminInvText.sqf).

    If the Super Admin Menu is open, it's for that instead: the live Steam
    name and virtual items are kept (life_sa_live) and its player info is
    redrawn (fn_saPlayerInfo.sqf).

    PARAMETERS:
        [bank, cash, owner, unit, Steam name, UID, side, carry weight, max weight, virtual items [[class, amount], ...]]
*/
disableSerialization;
_this params [["_bank",0],["_cash",0],"",["_unit",objNull],["_steamName",""],["_uid",""],["_side",""],["_carry",0,[0]],["_maxWeight",0,[0]],["_vItems",[],[[]]]];
if !(_steamName isEqualType "") then {_steamName = "Not a Steam User!";};

//Super Admin Menu
if !(isNull (findDisplay 3100)) exitWith {
    if !(_uid isEqualTo life_sa_selected) exitWith {};
    life_sa_live = [_uid,_steamName,_carry,_maxWeight,_vItems];
    if (life_sa_panel isEqualTo "info") then {["render"] call life_fnc_saPlayerInfo;};
};

//Name / Steam Name / Steam ID go in the read-only boxes at the top, so they can be selected and copied (Ctrl+C)
CONTROL(2900,2927) ctrlSetText (_unit getVariable ["realname",name _unit]);
CONTROL(2900,2928) ctrlSetText _steamName;
CONTROL(2900,2929) ctrlSetText _uid;

private _infoCtrl = CONTROL(2900,2903);
//Their gang (the gang their group is)
private _gangName = (group _unit) getVariable ["gang_name",""];
if !(_gangName isEqualType "") then {_gangName = "";};
_gangName = if (_gangName isEqualTo "") then {localize "STR_Admin_LicenseEmpty"} else {toString ((toArray _gangName) - [60,62,38])};

_infoCtrl ctrlSetStructuredText parseText format ["<t size='.7'>%5 %6<br/>Player Side: %1<br/>Bank: $%2<br/>Money: $%3<br/><br/>%4</t>",
    _side,[_bank] call life_fnc_numberText,[_cash] call life_fnc_numberText,
    [_vItems,[_unit] call life_fnc_adminGearClasses,[_carry,_maxWeight]] call life_fnc_adminInvText,localize "STR_Admin_InfoGang",_gangName];

//Modify Cash / Bank Money panel shows this player's current amount
life_admin_infoMoney = [_unit,_bank,_cash];
if !(life_admin_moneyMode isEqualTo "") then {["select"] call life_fnc_adminMoney;};

//Grow the text to fit so the panel can scroll (never smaller than the panel)
private _pos = ctrlPosition _infoCtrl;
_pos set [3,(ctrlTextHeight _infoCtrl) max (0.445 * safezoneH)];
_infoCtrl ctrlSetPosition _pos;
_infoCtrl ctrlCommit 0;

#include "\life_server\script_macros.hpp"
/*
    File: fn_adminGiveItem.sqf

    Description:
    Gives a player virtual items from the admin menu's Virtual Items mode.
    Checks the admin level in the database, then tells the player's game to
    add the items (life_fnc_adminItemReceive), which checks there's room.

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: OBJECT - The player receiving the items
        2: STRING - Virtual item class
        3: NUMBER - Amount
*/
#define MIN_ADMIN_LEVEL 4

params [
    ["_admin",objNull,[objNull]],
    ["_target",objNull,[objNull]],
    ["_item","",[""]],
    ["_amount",0,[0]]
];

if (isNull _target || {!isPlayer _target}) exitWith {};
if (_amount <= 0 || {!isClass (missionConfigFile >> "VirtualItems" >> _item)}) exitWith {};
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminGiveItem"] call TON_fnc_adminCheckLevel) exitWith {};

diag_log format ["TON_fnc_adminGiveItem: %1 (%2) gave %3 (%4) %5x %6",name _admin,getPlayerUID _admin,name _target,getPlayerUID _target,_amount,_item];

[_admin,_item,_amount] remoteExecCall ["life_fnc_adminItemReceive",owner _target];

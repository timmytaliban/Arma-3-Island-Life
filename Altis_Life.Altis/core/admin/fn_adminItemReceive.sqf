#include "..\..\script_macros.hpp"
/*
    File: fn_adminItemReceive.sqf

    Description:
    Runs on the receiving player's machine when an admin uses Give in the
    admin menu's Virtual Items mode. Sent by TON_fnc_adminPlayerEdit ("itemsGive") on the
    server (after it checked the admin's level). The items are only added
    if ALL of them fit; the admin is told either way.

    PARAMETERS:
        0: OBJECT - The admin
        1: STRING - Virtual item class
        2: NUMBER - Amount
*/
params [
    ["_admin",objNull,[objNull]],
    ["_item","",[""]],
    ["_amount",0,[0]]
];

//Only accept this from the server
if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (_item isEqualTo "" || {_amount <= 0} || {!isClass (missionConfigFile >> "VirtualItems" >> _item)}) exitWith {};

private _itemName = ITEM_NAME(_item);
if (isLocalized _itemName) then {_itemName = localize _itemName;};
private _myName = player getVariable ["realname",name player];
private _adminName = _admin getVariable ["realname",name _admin];

private _weight = ([_item] call life_fnc_itemWeight) * _amount;
if ((life_carryWeight + _weight) > life_maxWeight || {!([true,_item,_amount] call life_fnc_handleInv)}) exitWith {
    [1,"STR_ANOTF_VItemNoSpace",true,[_myName,_amount,_itemName]] remoteExecCall ["life_fnc_broadcast",_admin];
};

hint format [localize "STR_NOTF_VItemReceived",_adminName,_amount,_itemName];
[1,"STR_ANOTF_VItemGiven",true,[_amount,_itemName,_myName]] remoteExecCall ["life_fnc_broadcast",_admin];

#include "..\..\script_macros.hpp"
/*
    File: fn_adminPlayerItemsClient.sqf

    Description:
    Runs on the player in the admin menu's Player Virtual Items. Sent by
    TON_fnc_adminPlayerItems on the server (after it checked the admin's
    level), so it's only accepted from the server.
        "query"  - Send the admin this player's virtual items
        "remove" - Remove up to the given amount of each item, save, tell
                   this player in chat, then send the admin what's left

    PARAMETERS:
        0: OBJECT - The admin
        1: STRING - "query" or "remove"
        2: ARRAY  - Item classes to remove
        3: NUMBER - Amount of each to remove
        4: STRING - Justification
*/
params [
    ["_admin",objNull,[objNull]],
    ["_mode","query",[""]],
    ["_classes",[],[[]]],
    ["_amount",0,[0]],
    ["_justification","",[""]],
    ["_reply","",[""]] //"sa" = reply to the Super Admin Menu (life_fnc_saPanelData)
];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (isNull _admin) exitWith {};

if (_mode isEqualTo "remove" && {_amount > 0}) then {
    private _removed = [];
    {
        if (_x isEqualType "" && {isClass (missionConfigFile >> "VirtualItems" >> _x)}) then {
            private _take = (floor _amount) min (ITEM_VALUE(_x)); //Brackets needed: the macro is "missionNamespace getVariable [...]"
            if (_take > 0 && {[false,_x,_take] call life_fnc_handleInv}) then {
                private _name = ITEM_NAME(_x);
                if (isLocalized _name) then {_name = localize _name;};
                _removed pushBack format ["%1x %2",_take,_name];
            };
        };
    } forEach _classes;

    if !(_removed isEqualTo []) then {
        [3] call SOCK_fnc_updatePartial; //Save the inventory
        [format [localize "STR_NOTF_AdminRemovedItems",_admin getVariable ["realname",name _admin],_removed joinString ", ",_justification]] call life_fnc_adminChat;
    };
};

//What they have now -> the admin's list
private _items = ("true" configClasses (missionConfigFile >> "VirtualItems")) apply {[configName _x, ITEM_VALUE(configName _x)]};
_items = _items select {(_x select 1) > 0};
if (_reply isEqualTo "sa") exitWith {
    private _flag = switch (playerSide) do {case west: {"cop"}; case independent: {"med"}; default {"civ"};};
    ["items",getPlayerUID player,_flag,_items,false,[life_carryWeight,life_maxWeight]] remoteExecCall ["life_fnc_saPanelData",_admin];
};
[player,_items,[life_carryWeight,life_maxWeight]] remoteExecCall ["life_fnc_adminPlayerItemsList",_admin];

#include "..\..\script_macros.hpp"
/*
    File: fn_adminHouseRemoved.sqf

    Description:
    Runs on a player whose house a super admin force sold or deleted (Super
    Admin Menu, Manage Houses; sent by TON_fnc_adminPlayerEdit, so it's only
    accepted from the server). Same clean-up as selling it yourself
    (fn_sellHouse.sqf): the house is no longer in your keys / house list,
    its map marker goes, and a force sale pays you into the bank (saved).

    PARAMETERS:
        0: OBJECT - The house
        1: STRING - Its saved position (as in life_houses)
        2: STRING - Its map marker name
        3: NUMBER - Paid into the bank (0 = deleted, nothing paid)
        4: STRING - Admin's name
*/
params [
    ["_house",objNull,[objNull]],
    ["_posText","",[""]],
    ["_marker","",[""]],
    ["_amount",0,[0]],
    ["_adminName","",[""]]
];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};

if !(isNull _house) then {
    private _index = life_vehicles find _house;
    if (_index > -1) then {life_vehicles deleteAt _index;};
    _posText = str (getPosATL _house);
};
private _index = life_houses findIf {(_x select 0) isEqualTo _posText};
if (_index > -1) then {life_houses deleteAt _index;};
deleteMarkerLocal _marker;

if (_amount > 0) then {
    BANK = BANK + _amount;
    [1] call SOCK_fnc_updatePartial;
    hint format [localize "STR_NOTF_SAHouseSold",_adminName,[_amount] call life_fnc_numberText];
} else {
    hint format [localize "STR_NOTF_SAHouseDeleted",_adminName];
};

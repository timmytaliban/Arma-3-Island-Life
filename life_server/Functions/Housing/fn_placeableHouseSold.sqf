/*
    File: fn_placeableHouseSold.sqf

    Description:
    House Placeables: a player sold their house (client: core\housing\fn_sellHouse.sqf).
    Clears their placeables in it (fn_placeableHouseClear.sqf). Only their own: the
    UID is the sender's.

    PARAMETERS:
        0: OBJECT - The house
*/
params [["_house",objNull,[objNull]]];
if (isNull _house || {!isRemoteExecuted}) exitWith {};
private _sender = allPlayers param [allPlayers findIf {owner _x isEqualTo remoteExecutedOwner},objNull];
if (isNull _sender) exitWith {};
[_house,getPlayerUID _sender] call TON_fnc_placeableHouseClear;

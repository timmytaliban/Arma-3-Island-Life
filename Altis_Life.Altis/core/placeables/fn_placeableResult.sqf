#include "..\..\script_macros.hpp"
/*
    File: fn_placeableResult.sqf

    Description:
    House Placeables: the server's answer (life_server fn_placeableAdd.sqf /
    fn_placeableRemove.sqf). Only accepted from the server.
        "add"     Not placed: the item is given back.
        "remove"  Picked up: the item goes back in the inventory.

    PARAMETERS:
        0: STRING - "add" or "remove"
        1: BOOL   - Done
        2: STRING - Message (stringtable key)
        3: STRING - Goes in the message (%1)
        4: STRING - The virtual item (given back when "add" fails / "remove" succeeds)
*/
params [["_mode","",[""]],["_ok",false,[false]],["_key","",[""]],["_arg","",[""]],["_item","",[""]]];
if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};

life_placeable_pending = false;
private _giveBack = (_mode isEqualTo "add" && {!_ok}) || {_mode isEqualTo "remove" && {_ok}};
if (_giveBack && {!(_item isEqualTo "")}) then {
    //Pick Up checks for room first (fn_placeableMenu.sqf), so this only fails if the inventory filled up meanwhile
    if !([true,_item,1] call life_fnc_handleInv) then {hint localize "STR_Place_NoSpace";};
};

if (_key isEqualTo "") exitWith {};
private _msg = format [localize _key,_arg];
if (_ok) then {[_msg,[0.3,1,0.35,1],4] call life_fnc_hudMessage; systemChat _msg;} else {hint _msg;};

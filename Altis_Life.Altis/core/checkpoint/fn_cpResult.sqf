#include "..\..\script_macros.hpp"
/*
    File: fn_cpResult.sqf

    Description:
    The server's answer for the Checkpoint Builder / "Remove Checkpoints"
    (TON_fnc_checkpointPlace / TON_fnc_checkpointRemove). When an item was
    placed, its price comes out of the bank here. Only accepted from the server.

    PARAMETERS:
        0: BOOL   - Done
        1: NUMBER - Price to take from the bank (placed)
        2: STRING - Message (stringtable key)
        3: STRING - (Optional) Goes in the message (%1)
*/
params [["_ok",false,[false]],["_price",0,[0]],["_key","",[""]],["_arg","",[""]]];
if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};

life_cp_pending = false;
if (_ok && {_price > 0}) then {
    BANK = BANK - _price;
    [1] call SOCK_fnc_updatePartial;
};
if (_key isEqualTo "") exitWith {};
private _msg = format [localize _key,_arg];
if (_ok && {_price > 0}) then {_msg = format ["%1 (-$%2)",_msg,[_price] call life_fnc_numberText];};
if (_ok) then {systemChat _msg;} else {hint _msg;};

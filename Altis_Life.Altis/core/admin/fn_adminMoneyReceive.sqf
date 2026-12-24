#include "..\..\script_macros.hpp"
/*
    File: fn_adminMoneyReceive.sqf

    Description:
    Sets THIS player's cash or bank to an exact amount, and saves it.
    No message to the player. Used by the admin menu's Modify Cash Money /
    Modify Bank Money (fn_adminMoney.sqf): called directly for yourself, or
    sent by the server (TON_fnc_adminPlayerEdit, after it checked the admin's
    level). When remote executed, it's only accepted from the server.

    PARAMETERS:
        0: NUMBER - New amount
        1: STRING - "cash" or "bank"
        2: STRING - (Optional) "set" (default), "add" or "remove"
*/
params [["_amount",-1,[0]],["_mode","",[""]],["_op","set",["",false]]];

if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (_amount < 0 || {!(_mode in ["cash","bank"])}) exitWith {};
if (_op isEqualType false) then {_op = ["set","add"] select _op;}; //(true = "add", older callers)

//"set": exactly this. "add": added to what they have (never above 999,999,999). "remove": taken off (never below 0)
private _fnc_new = {
    params ["_now"];
    switch (_op) do {
        case "add": {(_now + round _amount) min 999999999};
        case "remove": {(_now - round _amount) max 0};
        default {round _amount};
    }
};
if (_mode isEqualTo "bank") then {
    BANK = [BANK] call _fnc_new;
    [1] call SOCK_fnc_updatePartial;
} else {
    CASH = [CASH] call _fnc_new;
    [0] call SOCK_fnc_updatePartial;
};

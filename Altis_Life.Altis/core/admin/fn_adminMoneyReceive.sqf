#include "..\..\script_macros.hpp"
/*
    File: fn_adminMoneyReceive.sqf

    Description:
    Sets THIS player's cash or bank to an exact amount, and saves it.
    No message to the player. Used by the admin menu's Modify Cash Money /
    Modify Bank Money (fn_adminMoney.sqf): called directly for yourself, or
    sent by the server (TON_fnc_adminSetMoney, after it checked the admin's
    level). When remote executed, it's only accepted from the server.

    PARAMETERS:
        0: NUMBER - New amount
        1: STRING - "cash" or "bank"
*/
params [["_amount",-1,[0]],["_mode","",[""]]];

if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (_amount < 0 || {!(_mode in ["cash","bank"])}) exitWith {};

if (_mode isEqualTo "bank") then {
    BANK = round _amount;
    [1] call SOCK_fnc_updatePartial;
} else {
    CASH = round _amount;
    [0] call SOCK_fnc_updatePartial;
};

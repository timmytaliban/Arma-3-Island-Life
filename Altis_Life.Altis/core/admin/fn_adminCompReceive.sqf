#include "..\..\script_macros.hpp"
/*
    File: fn_adminCompReceive.sqf

    Description:
    Runs on the compensated player's machine. Adds the money an admin gave
    them (sent by TON_fnc_adminCompensate on the server, after it checked
    the admin's level) and saves it straight away.

    PARAMETERS:
        0: STRING - Admin's name
        1: NUMBER - Amount
        2: STRING - "cash" or "bank"
*/
params [
    ["_adminName","",[""]],
    ["_amount",0,[0]],
    ["_mode","cash",[""]]
];

//Only accept this from the server, never from another client
if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (_amount <= 0) exitWith {};

if (_mode isEqualTo "bank") then {
    BANK = BANK + _amount;
    [1] call SOCK_fnc_updatePartial;
    hint format [localize "STR_NOTF_CompReceivedBank",_adminName,[_amount] call life_fnc_numberText];
} else {
    CASH = CASH + _amount;
    [0] call SOCK_fnc_updatePartial;
    hint format [localize "STR_NOTF_CompReceivedCash",_adminName,[_amount] call life_fnc_numberText];
};

#include "\life_server\script_macros.hpp"
/*
    File: fn_adminSetMoney.sqf

    Description:
    The admin menu's Modify Cash Money / Modify Bank Money. Money lives on
    the player's own machine, so after checking the admin level in the
    database the server tells that player's client to set it to the exact
    amount and save (life_fnc_adminMoneyReceive). No message to anyone;
    it's written to the server log.

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: OBJECT - The player whose money is changed
        2: NUMBER - New amount (0 - 999,999,999)
        3: STRING - "cash" or "bank"
*/
#define MIN_ADMIN_LEVEL 4

params [
    ["_admin",objNull,[objNull]],
    ["_target",objNull,[objNull]],
    ["_amount",-1,[0]],
    ["_mode","",[""]]
];

if (isNull _target || {!isPlayer _target}) exitWith {};
if (_amount < 0 || {_amount > 999999999} || {!(_mode in ["cash","bank"])}) exitWith {};
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminSetMoney"] call TON_fnc_adminCheckLevel) exitWith {};

[round _amount,_mode] remoteExecCall ["life_fnc_adminMoneyReceive",owner _target];

diag_log format ["TON_fnc_adminSetMoney: %1 (%2) set %3 (%4) %5 to $%6",
    _admin getVariable ["realname",name _admin],getPlayerUID _admin,
    _target getVariable ["realname",name _target],getPlayerUID _target,_mode,round _amount];

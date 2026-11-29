#include "\life_server\script_macros.hpp"
/*
    File: fn_adminCompensate.sqf

    Description:
    Gives a player money from the admin menu's Compensate dialog. The money
    lives on the player's own machine, so after checking the admin level
    in the database the server tells that player's client to add it and
    save (life_fnc_adminCompReceive). Then everyone is told who compensated
    who, and how much.

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: OBJECT - The player being compensated
        2: NUMBER - Amount
        3: STRING - "cash" or "bank"
*/
#define MIN_ADMIN_LEVEL 2

params [
    ["_admin",objNull,[objNull]],
    ["_target",objNull,[objNull]],
    ["_amount",0,[0]],
    ["_mode","cash",[""]]
];

if (isNull _target || {!isPlayer _target}) exitWith {};
if (_amount <= 0 || {!(_mode in ["cash","bank"])}) exitWith {};
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminCompensate"] call TON_fnc_adminCheckLevel) exitWith {};

private _adminName = _admin getVariable ["realname",name _admin];
private _targetName = _target getVariable ["realname",name _target];

[_adminName,_amount,_mode] remoteExecCall ["life_fnc_adminCompReceive",owner _target];

diag_log format ["TON_fnc_adminCompensate: %1 (%2) gave %3 (%4) $%5 (%6)",_adminName,getPlayerUID _admin,_targetName,getPlayerUID _target,_amount,_mode];
[0,"STR_ANOTF_Compensated",true,[_adminName,_targetName,[_amount] call life_fnc_numberText]] remoteExecCall ["life_fnc_broadcast",RCLIENT];

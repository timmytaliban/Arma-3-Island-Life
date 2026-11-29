#include "\life_server\script_macros.hpp"
/*
    File: fn_adminHeal.sqf

    Description:
    Admin menu Heal Player. Checks the admin level in the database, then
    heals the target on their own machine (life_fnc_adminHealReceive):
    damage, hunger, thirst, tazed and restrained.

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: OBJECT - The player to heal
*/
#define MIN_ADMIN_LEVEL 3

params [
    ["_admin",objNull,[objNull]],
    ["_target",objNull,[objNull]]
];

if (isNull _target || {!isPlayer _target} || {!alive _target}) exitWith {};
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminHeal"] call TON_fnc_adminCheckLevel) exitWith {};

[_admin getVariable ["realname",name _admin]] remoteExecCall ["life_fnc_adminHealReceive",owner _target];

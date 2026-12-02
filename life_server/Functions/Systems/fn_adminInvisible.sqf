#include "\life_server\script_macros.hpp"
/*
    File: fn_adminInvisible.sqf

    Description:
    Hides or unhides an admin for every player (hideObjectGlobal only works
    on the server). Called by the mission's fn_adminInvisible.sqf through
    the admin menu. TON_fnc_adminCheckLevel makes sure a client can only
    hide themselves, and only with the right admin level in the database.

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: BOOL   - true = hide, false = unhide
*/
#define MIN_ADMIN_LEVEL 2

params [
    ["_unit",objNull,[objNull]],
    ["_hide",false,[false]]
];

if !([_unit,MIN_ADMIN_LEVEL,"TON_fnc_adminInvisible"] call TON_fnc_adminCheckLevel) exitWith {};

_unit hideObjectGlobal _hide;

[1,["STR_ANOTF_InvisibleOff","STR_ANOTF_InvisibleOn"] select _hide,true] remoteExecCall ["life_fnc_broadcast",owner _unit];

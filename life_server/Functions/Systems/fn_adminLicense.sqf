#include "\life_server\script_macros.hpp"
/*
    File: fn_adminLicense.sqf

    Description:
    Admin menu License Menu. Checks the admin level in the database, then
    asks the target's game to query / give / remove a license
    (life_fnc_adminLicenseClient), which replies to the admin with the
    target's current licenses.

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: OBJECT - The player
        2: STRING - "query", "give" or "remove"
        3: STRING - License class, for give / remove
*/
#define MIN_ADMIN_LEVEL 4

params [
    ["_admin",objNull,[objNull]],
    ["_target",objNull,[objNull]],
    ["_mode","query",[""]],
    ["_license","",[""]]
];

if (isNull _target || {!isPlayer _target} || {!(_mode in ["query","give","remove"])}) exitWith {};
if (!(_mode isEqualTo "query") && {!isClass (missionConfigFile >> "Licenses" >> _license)}) exitWith {};
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminLicense"] call TON_fnc_adminCheckLevel) exitWith {};

if !(_mode isEqualTo "query") then {
    [_admin,"License Menu",_target,format ["%1 license %2",_mode,_license]] call TON_fnc_adminLogWrite;
};

[_admin,_mode,_license] remoteExecCall ["life_fnc_adminLicenseClient",owner _target];

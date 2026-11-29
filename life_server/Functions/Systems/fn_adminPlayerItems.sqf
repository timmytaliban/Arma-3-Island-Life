#include "\life_server\script_macros.hpp"
/*
    File: fn_adminPlayerItems.sqf

    Description:
    Admin menu Player Virtual Items. Checks the admin level in the database,
    then asks the player's game to list / remove virtual items
    (life_fnc_adminPlayerItemsClient), which replies to the admin.
    Removals are logged with the justification.

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: OBJECT - The player
        2: STRING - "query" or "remove"
        3: ARRAY  - Item classes to remove
        4: NUMBER - Amount of each to remove
        5: STRING - Justification
*/
#define MIN_ADMIN_LEVEL 4

params [
    ["_admin",objNull,[objNull]],
    ["_target",objNull,[objNull]],
    ["_mode","query",[""]],
    ["_classes",[],[[]]],
    ["_amount",0,[0]],
    ["_justification","",[""]]
];

if (isNull _target || {!isPlayer _target} || {!(_mode in ["query","remove"])}) exitWith {};
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminPlayerItems"] call TON_fnc_adminCheckLevel) exitWith {};

if (_mode isEqualTo "remove") then {
    _classes = (_classes select {_x isEqualType ""}) select [0,50];
    _justification = _justification select [0,100];
    diag_log format ["TON_fnc_adminPlayerItems: %1 (%2) removed up to %3 of %4 from %5 (%6). Justification: %7",name _admin,getPlayerUID _admin,_amount,_classes,name _target,getPlayerUID _target,_justification];
};

[_admin,_mode,_classes,_amount,_justification] remoteExecCall ["life_fnc_adminPlayerItemsClient",owner _target];

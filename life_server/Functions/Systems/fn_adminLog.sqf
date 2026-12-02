#include "\life_server\script_macros.hpp"
/*
    File: fn_adminLog.sqf

    Description:
    Admin action logs sent by clients (life_fnc_adminLog: every command run
    from the admin menu, and panel actions the server doesn't log itself).
    Checks the request really comes from that player and that they're an
    admin in the database, then writes it to the RPT (TON_fnc_adminLogWrite).
    If not, it's written as REJECTED instead.
    Server functions that already checked the admin level call
    TON_fnc_adminLogWrite directly (it's not callable from clients).

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: STRING - What was done (STR_ key or text)
        2: OBJECT or STRING - (Optional) Target player, or a name / description
        3: STRING - (Optional) Details
*/
params [
    ["_admin",objNull,[objNull]],
    ["_action","",[""]],
    ["_target",objNull,[objNull,""]],
    ["_details","",[""]]
];
if (isNull _admin || {_action isEqualTo ""}) exitWith {};

//TON_fnc_adminCheckLevel also checks the sender is that player, and logs why if not
private _allowed = !isRemoteExecuted || {[_admin,1,"TON_fnc_adminLog"] call TON_fnc_adminCheckLevel};

[_admin,_action,_target,_details,!_allowed] call TON_fnc_adminLogWrite;

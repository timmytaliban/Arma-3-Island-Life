#include "..\..\script_macros.hpp"
/*
    File: fn_adminLog.sqf

    Description:
    Logs an admin menu action in the server's RPT file (TON_fnc_adminLog on
    the server, which writes "[ADMIN LOG] Admin: ... | Action: ... | Target: ... | Details: ...").
    Every command run from the admin menu is logged by fn_adminExecute.sqf;
    call this for things done inside a panel that the server doesn't
    already log itself.

    PARAMETERS:
        0: STRING - What was done ("ESP", "Teleport", ...)
        1: OBJECT or STRING - (Optional) Target player, or a name / description
        2: STRING - (Optional) Details

    EXAMPLE:
        ["ESP",objNull,"Players ON"] call life_fnc_adminLog;
*/
params [["_action","",[""]],["_target",objNull,[objNull,""]],["_details","",[""]]];
if (_action isEqualTo "" || {FETCH_CONST(life_adminlevel) < 1}) exitWith {};

[player,_action,_target,_details] remoteExec ["TON_fnc_adminLog",RSERV];

#include "..\..\..\script_macros.hpp"
/*
    File: fn_saGangsData.sqf

    Description:
    Receives the gang list from the server (TON_fnc_saGangs) for the Super
    Admin Menu's Manage Gangs and draws it (fn_saGangs.sqf "render").
    Only accepted from the server.

    PARAMETERS:
        0: ARRAY - [[gang id, name, leader UID, [[UID, name, online], ...], max members, bank], ...]
*/
params [["_gangs",[],[[]]]];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (FETCH_CONST(life_adminlevel) < 4) exitWith {};
life_sa_gangData = _gangs;
if (life_sa_panel isEqualTo "gangs" && {!isNull (findDisplay 3100)}) then {["render"] call life_fnc_saGangs;};

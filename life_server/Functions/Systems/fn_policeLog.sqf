/*
    File: fn_policeLog.sqf

    Description:
    Police Logs: a police action sent by a client. Only accepted for police, for the
    actions below, and from the officer's own game (or, where it happens on the other
    player's game, from that player's). Written by TON_fnc_policeLogWrite.

    PARAMETERS:
        0: OBJECT - The officer
        1: STRING - Action (STR_PLog_<this>)
        2: OBJECT - (Optional) Who / what it was done to
        3: STRING or ARRAY - (Optional) Details, or items [[virtual item, amount], ...]
*/
#define FROM_OFFICER ["ticket","ticketPaid","arrest","searchPerson","searchVehicle","searchStorage","searchHouse","door","restrain","release","cash"]
#define FROM_TARGET ["taze","ticketRefused"]
#define MAX_LENGTH 200
#define MAX_ITEMS 50

params [
    ["_cop",objNull,[objNull]],
    ["_id","",[""]],
    ["_target",objNull,[objNull]],
    ["_details","",["",[]]]
];
if (isNull _cop || {!isPlayer _cop} || {!((side (group _cop)) isEqualTo west)}) exitWith {};

private _from = if (_id in FROM_OFFICER) then {_cop} else {[objNull,_target] select (_id in FROM_TARGET)};
if (isNull _from || {!isPlayer _from}) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _from))}) exitWith {};

if (_details isEqualType "") then {
    _details = _details select [0,MAX_LENGTH];
} else {
    _details = (_details select {
        _x isEqualType [] && {count _x >= 2} && {(_x select 0) isEqualType ""} && {(_x select 1) isEqualType 0} && {isClass (missionConfigFile >> "VirtualItems" >> (_x select 0))}
    }) select [0,MAX_ITEMS];
    _details = _details apply {[_x select 0,_x select 1]};
};
[_cop,_id,_target,_details] call TON_fnc_policeLogWrite;

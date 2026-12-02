#include "\life_server\script_macros.hpp"
/*
    File: fn_policeRevoke.sqf

    Description:
    Server side of the Police Menu's Revoke License. Only accepted from a
    cop of high enough rank (read from the database), and only from that
    cop's own machine. Asks the civilian's game to list / revoke licenses
    (life_fnc_policeRevokeClient). On a revoke, tells everyone in chat and
    logs it with the justification.

    PARAMETERS:
        0: OBJECT - The cop
        1: OBJECT - The civilian
        2: STRING - "query" or "revoke"
        3: ARRAY  - License classes to revoke
        4: STRING - Justification
*/
#define MIN_COP_LEVEL 2
#define MAX_JUSTIFICATION 200

params [
    ["_cop",objNull,[objNull]],
    ["_target",objNull,[objNull]],
    ["_mode","query",[""]],
    ["_classes",[],[[]]],
    ["_justification","",[""]]
];

if (isNull _cop || {!(side _cop isEqualTo west)} || {isNull _target} || {!isPlayer _target} || {!(side _target isEqualTo civilian)}) exitWith {}; //Civilians only (their game holds their civilian licenses)
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _cop))}) exitWith {};
if !(_mode in ["query","revoke"]) exitWith {};

//Cop rank from the database
private _rank = [format ["SELECT coplevel FROM players WHERE pid='%1'",getPlayerUID _cop],2] call DB_fnc_asyncCall;
_rank = if (count _rank isEqualTo 0) then {0} else {_rank select 0};
if (_rank isEqualType "") then {_rank = parseNumber _rank;};
if (_rank < MIN_COP_LEVEL) exitWith {};

if (_mode isEqualTo "revoke") then {
    _classes = (_classes select {_x isEqualType ""}) select [0,30];
    _justification = _justification select [0,MAX_JUSTIFICATION];
    if (_classes isEqualTo [] || {_justification isEqualTo ""}) exitWith {_mode = "";};

    private _copName = _cop getVariable ["realname",name _cop];
    private _civName = _target getVariable ["realname",name _target];
    diag_log format ["TON_fnc_policeRevoke: %1 (%2) revoked %3 from %4 (%5). Justification: %6",_copName,getPlayerUID _cop,_classes,_civName,getPlayerUID _target,_justification];
    //Chat for everyone (only the civilian gets the hint, from life_fnc_policeRevokeClient)
    private _names = (_classes select {isClass (missionConfigFile >> "Licenses" >> _x)}) apply {
        private _name = M_CONFIG(getText,"Licenses",_x,"displayName");
        [_name,localize _name] select (isLocalized _name)
    };
    [0,"STR_Police_RvBroadcast",true,[_copName,_civName,_names joinString ", ",_justification]] remoteExecCall ["life_fnc_broadcast",RCLIENT];
};
if (_mode isEqualTo "") exitWith {};

[_cop,_mode,_classes,_justification] remoteExecCall ["life_fnc_policeRevokeClient",owner _target];

#include "..\..\script_macros.hpp"
/*
    File: fn_policeRevokeClient.sqf

    Description:
    Runs on the civilian in the Police Menu's Revoke License. Sent by
    TON_fnc_policeRevoke on the server (after it checked the cop), so it's
    only accepted from the server.
        "query"  - Send the cop the civilian licenses this player holds
        "revoke" - Remove the given licenses, save, tell the player why,
                   then send the cop what they still hold

    PARAMETERS:
        0: OBJECT - The cop
        1: STRING - "query" or "revoke"
        2: ARRAY  - License classes to revoke
        3: STRING - Justification
*/
params [
    ["_cop",objNull,[objNull]],
    ["_mode","query",[""]],
    ["_classes",[],[[]]],
    ["_justification","",[""]]
];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (isNull _cop) exitWith {};

private _flag = "civ"; //Civilian licenses only, whatever side the player is on
private _civLicenses = (format ["getText(_x >> 'side') isEqualTo '%1'",_flag] configClasses (missionConfigFile >> "Licenses")) apply {configName _x};

if (_mode isEqualTo "revoke") then {
    private _revoked = [];
    {
        if (_x isEqualType "" && {_x in _civLicenses} && {LICENSE_VALUE(_x,_flag)}) then {
            missionNamespace setVariable [LICENSE_VARNAME(_x,_flag),false];
            private _name = M_CONFIG(getText,"Licenses",_x,"displayName");
            _revoked pushBack ([_name,localize _name] select (isLocalized _name));
        };
    } forEach _classes;

    if !(_revoked isEqualTo []) then {
        [2] call SOCK_fnc_updatePartial;
        hint format [localize "STR_NOTF_PoliceRevokedYou",_cop getVariable ["realname",name _cop],_revoked joinString ", ",_justification];
    };
};

//Licenses still held -> the cop's list
private _held = _civLicenses select {LICENSE_VALUE(_x,_flag)};
[player,_held] remoteExecCall ["life_fnc_policeRevokeList",_cop];

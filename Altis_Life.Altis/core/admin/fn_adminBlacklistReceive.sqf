/*
    File: fn_adminBlacklistReceive.sqf

    Description:
    Runs on a player when an admin blacklists them from BLUFOR (or removes
    it) through the admin menu. Sent by TON_fnc_adminPlayerEdit on the server,
    so it's only accepted from the server.
    If they're playing as a cop right now and get blacklisted, they're sent
    out of the cop slot, the same as joining as a blacklisted cop (fn_initCop.sqf).

    PARAMETERS:
        0: BOOL   - Blacklisted
        1: STRING - Admin's name
*/
params [
    ["_blacklisted",false,[false]],
    ["_adminName","",[""]]
];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};

life_blacklisted = _blacklisted;

if (_blacklisted && {playerSide isEqualTo west}) exitWith {
    [] spawn {
        hint localize "STR_NOTF_AdminBlacklistedCop";
        uiSleep 5;
        ["Blacklisted",false,true] call BIS_fnc_endMission;
    };
};

hint format [localize (["STR_NOTF_AdminBlacklistRemoved","STR_NOTF_AdminBlacklisted"] select _blacklisted),_adminName];

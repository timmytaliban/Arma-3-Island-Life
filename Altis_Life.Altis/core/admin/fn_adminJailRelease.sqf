/*
    File: fn_adminJailRelease.sqf

    Description:
    Runs on a player an admin let out of jail (admin menu Jail panel: Release /
    Unjail; sent by TON_fnc_adminJailStatus on the server, so it's only
    accepted from the server).
        "police" - out of a police jail: its countdown ends now (fn_jailMe.sqf),
                   they're put at jail_release. Their wanted record isn't changed.
        "admin"  - out of an admin jail (fn_adminJailReceive.sqf): its countdown
                   stops and they're put at jail_release.

    PARAMETERS:
        0: STRING - "police" or "admin"
*/
params [["_mode","",[""]]];

if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};

switch (_mode) do {
    case "police": {
        if (life_is_arrested && {!life_admin_jailed}) then {life_admin_release = true;}; //fn_jailMe.sqf's loop releases them
    };

    case "admin": {
        if !(life_admin_jailed) exitWith {};
        life_admin_jailId = (missionNamespace getVariable ["life_admin_jailId",0]) + 1; //Stops the admin jail loop
        life_admin_jailed = false;
        life_is_arrested = false;
        player forceWalk false;
        player setPos (getMarkerPos "jail_release");
        hintSilent "";
        hint localize "STR_NOTF_AdminJailUnjailed";
    };
};

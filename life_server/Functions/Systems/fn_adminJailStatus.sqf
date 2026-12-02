#include "\life_server\script_macros.hpp"
/*
    File: fn_adminJailStatus.sqf

    Description:
    Admin menu Jail panel (also in the Super Admin Menu): a player's jail status,
    and letting them out. Checks the admin level in the database. Works by UID,
    so offline players too (Super Admin Menu).
        "status"  - send their status to the admin
        "release" - out of a police jail: saved as not arrested; if they're online
                    their jail countdown ends now (life_fnc_adminJailRelease)
        "unjail"  - out of an admin jail: removed from the admin_jail table; if
                    they're online they're let out now
    Then replies to the admin (life_fnc_adminJailInfo) with:
        police jailed (saved "arrested"), admin jail [seconds left, reason, admin] or []

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: STRING - Player UID
        2: STRING - "status", "release" or "unjail"
*/
#define MIN_ADMIN_LEVEL 1

params [
    ["_admin",objNull,[objNull]],
    ["_uid","",[""]],
    ["_mode","status",[""]]
];

if (_uid isEqualTo "" || {count _uid > 17} || {((toArray _uid) findIf {_x < 48 || {_x > 57}}) > -1}) exitWith {};
if !(_mode in ["status","release","unjail"]) exitWith {};
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminJailStatus"] call TON_fnc_adminCheckLevel) exitWith {};

private _unit = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _uid},objNull];
private _targetText = if (isNull _unit) then {format ["%1 (offline)",_uid]} else {_unit};

switch (_mode) do {
    case "release": {
        [format ["UPDATE players SET arrested='0' WHERE pid='%1'",_uid],1] call DB_fnc_asyncCall;
        if !(isNull _unit) then {["police"] remoteExecCall ["life_fnc_adminJailRelease",owner _unit];};
        [_admin,"Jail (Release from police jail)",_targetText,""] call TON_fnc_adminLogWrite;
        uiSleep 1.5; //Let their game save it before reading it back
    };
    case "unjail": {
        [format ["DELETE FROM admin_jail WHERE pid='%1'",_uid],1] call DB_fnc_asyncCall;
        if !(isNull _unit) then {["admin"] remoteExecCall ["life_fnc_adminJailRelease",owner _unit];};
        [_admin,"Jail (Unjail from admin jail)",_targetText,""] call TON_fnc_adminLogWrite;
        uiSleep 0.5;
    };
};

//Police jail: the saved "arrested" (their game saves it when jailed / released)
private _arrested = [format ["SELECT arrested FROM players WHERE pid='%1'",_uid],2] call DB_fnc_asyncCall;
_arrested = if (_arrested isEqualType [] && {count _arrested > 0}) then {
    private _v = _arrested select 0;
    if (_v isEqualType "") then {_v = parseNumber _v;};
    if (_v isEqualType true) then {_v} else {_v isEqualTo 1}
} else {false};

//Admin jail: time left, reason, admin
private _adminJail = [];
private _row = [format ["SELECT TIMESTAMPDIFF(SECOND, NOW(), release_at), reason, admin_name FROM admin_jail WHERE pid='%1' AND release_at > NOW()",_uid],2] call DB_fnc_asyncCall;
if (_row isEqualType [] && {count _row >= 3}) then {
    _row params ["_seconds","_reason","_adminName"];
    if (_seconds isEqualType "") then {_seconds = parseNumber _seconds;};
    if (_seconds > 0) then {_adminJail = [_seconds,_reason,_adminName];};
};

[_uid,_arrested,_adminJail] remoteExecCall ["life_fnc_adminJailInfo",owner _admin];

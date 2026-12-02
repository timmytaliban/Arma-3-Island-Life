#include "\life_server\script_macros.hpp"
/*
    File: fn_adminLicense.sqf

    Description:
    Admin menu License Menu. Checks the admin level in the database, then
    queries / gives / removes a license for the chosen side:

      - The side the player is playing right now: their game holds those
        licenses, so it's asked to make the change and save it
        (life_fnc_adminLicenseClient), and replies with their licenses.
      - Any other side: their game doesn't have those licenses loaded, so
        the server reads / changes that side's column in the database
        (civ_licenses / cop_licenses / med_licenses) directly. Their game
        only ever saves its own side's column, so this isn't overwritten;
        they get it next time they play that side.

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: OBJECT - The player
        2: STRING - "query", "give" or "remove"
        3: STRING - License class, for give / remove
        4: STRING - Side: "civ", "cop" or "med" ("" = the side they're playing)
*/
#define MIN_ADMIN_LEVEL 3

params [
    ["_admin",objNull,[objNull]],
    ["_target",objNull,[objNull]],
    ["_mode","query",[""]],
    ["_license","",[""]],
    ["_flag","",[""]]
];

if (isNull _target || {!isPlayer _target} || {!(_mode in ["query","give","remove"])}) exitWith {};
if (!(_mode isEqualTo "query") && {!isClass (missionConfigFile >> "Licenses" >> _license)}) exitWith {};

private _playing = switch (side _target) do {case west: {"cop"}; case independent: {"med"}; default {"civ"};};
if (_flag isEqualTo "") then {_flag = _playing;};
if !(_flag in ["civ","cop","med"]) exitWith {};
if (!(_mode isEqualTo "query") && {!(M_CONFIG(getText,"Licenses",_license,"side") isEqualTo _flag)}) exitWith {}; //License must be for that side

if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminLicense"] call TON_fnc_adminCheckLevel) exitWith {};

if !(_mode isEqualTo "query") then {
    [_admin,"License Menu",_target,format ["%1 %2 license %3%4",_mode,_flag,_license,["", " (saved, not playing that side)"] select !(_flag isEqualTo _playing)]] call TON_fnc_adminLogWrite;
};

//Side they're playing: their game does it
if (_flag isEqualTo _playing) exitWith {
    [_admin,_mode,_license,_flag] remoteExecCall ["life_fnc_adminLicenseClient",owner _target];
};

//Another side: straight from / to the database
private _uid = getPlayerUID _target;
private _column = format ["%1_licenses",_flag];
private _row = [format ["SELECT %1 FROM players WHERE pid='%2'",_column,_uid],2] call DB_fnc_asyncCall;
private _saved = []; //[[variable name, has it (bool)], ...]
if !(count _row isEqualTo 0) then {
    _saved = [_row select 0] call DB_fnc_mresToArray;
    if (_saved isEqualType "") then {_saved = call compile format ["%1",_saved];};
    if !(_saved isEqualType []) then {_saved = [];};
    _saved = _saved apply {[_x select 0,[_x select 1,1] call DB_fnc_bool]};
};

if (_mode in ["give","remove"]) then {
    private _var = LICENSE_VARNAME(_license,_flag);
    private _has = _mode isEqualTo "give";
    private _index = _saved findIf {(_x select 0) isEqualTo _var};
    if (_index > -1) then {(_saved select _index) set [1,_has];} else {_saved pushBack [_var,_has];};

    private _value = [_saved apply {[_x select 0,[_x select 1] call DB_fnc_bool]}] call DB_fnc_mresArray;
    [format ["UPDATE players SET %1='%2' WHERE pid='%3'",_column,_value,_uid],1] call DB_fnc_asyncCall;
};

//Reply with every license for that side: [[class, has it], ...]
private _owned = (_saved select {_x select 1}) apply {_x select 0};
private _entries = [];
{
    _entries pushBack [configName _x,(LICENSE_VARNAME(configName _x,_flag)) in _owned];
} forEach (format ["getText(_x >> 'side') isEqualTo '%1'",_flag] configClasses (missionConfigFile >> "Licenses"));

[_target,_entries,_flag,true] remoteExecCall ["life_fnc_adminLicenseList",owner _admin];

#include "\life_server\script_macros.hpp"
/*
    File: fn_adminPlayerInfo.sqf

    Description:
    Super Admin Menu: a player's whole saved record from the database (works
    whether they're online or not), every side. Admin level 5 only, checked
    in the database. Sent back to life_fnc_adminPlayerInfo ("receive").

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: STRING - The player's UID (Steam ID)

    SENDS: ["receive", uid, record] where record is
        [name, aliases, cash, bank, cop level, medic level, admin level, donor level,
         blacklisted, arrested, civ alive, civ position,
         [civ licenses, cop licenses, med licenses]   each [[variable name, has it], ...],
         [civ stats, cop stats, med stats]            each [hunger, thirst, damage],
         playtime [cop, med, civ] (minutes), first joined, last seen,
         [civ vehicles, cop vehicles, med vehicles]   counts (not destroyed),
         [civ gear, cop gear, med gear]               as saved (fn_saveGear.sqf; virtual items are the last entry),
         [wanted, bounty], gang name ("" = none)]
        or [] if there's no such player.
*/
#define MIN_ADMIN_LEVEL 1 //The admin menu: every admin level

params [["_admin",objNull,[objNull]],["_uid","",[""]]];

//Steam IDs are digits only (also keeps the query safe)
if (_uid isEqualTo "" || {count _uid > 17} || {((toArray _uid) findIf {_x < 48 || {_x > 57}}) > -1}) exitWith {};
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminPlayerInfo"] call TON_fnc_adminCheckLevel) exitWith {};

//Built with + (not format): the date pattern has % signs
private _query = "SELECT name, aliases, cash, bankacc, coplevel, mediclevel, adminlevel, donorlevel, blacklist, arrested, civ_alive, civ_position, "
    + "civ_licenses, cop_licenses, med_licenses, civ_stats, cop_stats, med_stats, playtime, civ_gear, cop_gear, med_gear, "
    + "DATE_FORMAT(insert_time,'%Y-%m-%d %H:%i'), DATE_FORMAT(last_seen,'%Y-%m-%d %H:%i') "
    + "FROM players WHERE pid='" + _uid + "'";
private _row = [_query,2] call DB_fnc_asyncCall;
if (!(_row isEqualType []) || {_row isEqualTo []}) exitWith {["receive",_uid,[]] remoteExecCall ["life_fnc_adminPlayerInfo",owner _admin];};

private _fnc_array = { //Saved array text -> array ([] if it can't be read)
    params ["_value"];
    if (_value isEqualType []) exitWith {_value};
    private _out = [_value] call DB_fnc_mresToArray;
    if (_out isEqualType "") then {_out = call compile format ["%1",_out];};
    if (isNil "_out" || {!(_out isEqualType [])}) then {_out = [];};
    _out
};
private _fnc_num = {params ["_v"]; if (_v isEqualType "") then {parseNumber _v} else {_v}};
private _fnc_licenses = {
    params ["_v"];
    ([_v] call _fnc_array) apply {[_x select 0,[_x select 1,1] call DB_fnc_bool]}
};

_row params ["_name","_aliases","_cash","_bank","_copLvl","_medLvl","_adminLvl","_donorLvl","_blacklist","_arrested","_civAlive","_civPos",
    "_civLic","_copLic","_medLic","_civStats","_copStats","_medStats","_playtime","_civGear","_copGear","_medGear","_created","_lastSeen"];

//Vehicles they own that aren't destroyed, per side
private _vehCounts = [0,0,0];
{
    _x params ["_side","_count"];
    private _index = ["civ","cop","med"] find _side;
    if (_index > -1) then {_vehCounts set [_index,[_count] call _fnc_num];};
} forEach ([format ["SELECT side, COUNT(*) FROM vehicles WHERE pid='%1' AND alive='1' GROUP BY side",_uid],2,true] call DB_fnc_asyncCall);

//Wanted: an active wanted record and its bounty
private _wantedRow = [format ["SELECT wantedBounty FROM wanted WHERE active='1' AND wantedID='%1'",_uid],2] call DB_fnc_asyncCall;
private _wanted = if (_wantedRow isEqualType [] && {count _wantedRow > 0}) then {[true,[_wantedRow select 0] call _fnc_num]} else {[false,0]};

//Their gang: the active gang listing them as a member (built with +: the LIKE pattern has % signs)
private _gangRow = [("SELECT name FROM gangs WHERE active='1' AND members LIKE '%" + _uid + "%' LIMIT 1"),2] call DB_fnc_asyncCall;
private _gang = if (_gangRow isEqualType [] && {count _gangRow > 0} && {(_gangRow select 0) isEqualType ""}) then {_gangRow select 0} else {""};

private _record = [
    _name,
    [_aliases] call _fnc_array,
    [_cash] call _fnc_num, [_bank] call _fnc_num,
    [_copLvl] call _fnc_num, [_medLvl] call _fnc_num, [_adminLvl] call _fnc_num, [_donorLvl] call _fnc_num,
    ([_blacklist] call _fnc_num) isEqualTo 1, ([_arrested] call _fnc_num) isEqualTo 1, ([_civAlive] call _fnc_num) isEqualTo 1,
    [_civPos] call _fnc_array,
    [[_civLic] call _fnc_licenses,[_copLic] call _fnc_licenses,[_medLic] call _fnc_licenses],
    [[_civStats] call _fnc_array,[_copStats] call _fnc_array,[_medStats] call _fnc_array],
    [_playtime] call _fnc_array,
    _created, _lastSeen,
    _vehCounts,
    [[_civGear] call _fnc_array,[_copGear] call _fnc_array,[_medGear] call _fnc_array],
    _wanted,
    _gang
];

["receive",_uid,_record] remoteExecCall ["life_fnc_adminPlayerInfo",owner _admin];

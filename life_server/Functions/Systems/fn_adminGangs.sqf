#include "\life_server\script_macros.hpp"
/*
    File: fn_adminGangs.sqf

    Description:
    Super Admin Menu "Manage Gangs" (admin level 5, checked in the database).
    Every active gang with its leader and members (online or not), and:
        "disband" - Force Disband: like the leader disbanding it (TON_fnc_removeGang):
                    inactive in the database, online members are told and leave the group
        "kick"    - Kick a member: removed from the member list (database and the
                    gang's group in game); if online they're put out of the group
        "promote" - Promote a member to leader (database and the gang's group in game)
    Changes are made in the database and, if the gang is in the game right now
    (a member is online), on its group too, the same way the gang menu does.
    Replies with the updated list (life_fnc_adminGangsData).

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: STRING - "list", "disband", "kick" or "promote"
        2: NUMBER - Gang id (not for "list")
        3: STRING - Member UID (kick / promote)

    REPLIES: [[gang id, name, leader UID, [[UID, name, online], ...], max members, bank], ...] (A-Z by name)
*/
#define MIN_ADMIN_LEVEL 4

params [
    ["_admin",objNull,[objNull]],
    ["_mode","list",[""]],
    ["_gangId",-1,[0]],
    ["_memberUid","",[""]]
];

if !(_mode in ["list","disband","kick","promote"]) exitWith {};
if (!(_memberUid isEqualTo "") && {count _memberUid > 17 || {((toArray _memberUid) findIf {_x < 48 || {_x > 57}}) > -1}}) exitWith {};
if !([_admin,MIN_ADMIN_LEVEL,"TON_fnc_adminGangs"] call TON_fnc_adminCheckLevel) exitWith {};

private _fnc_array = {
    params ["_v"];
    private _out = [_v] call DB_fnc_mresToArray;
    if (_out isEqualType "") then {_out = call compile format ["%1",_out];};
    if (isNil "_out" || {!(_out isEqualType [])}) then {[]} else {_out}
};
private _fnc_num = {params ["_v"]; if (_v isEqualType "") then {parseNumber _v} else {_v}};
//The gang's group in the game (exists while a member is online)
private _fnc_group = {
    params ["_id"];
    private _index = allGroups findIf {(_x getVariable ["gang_id",-1]) isEqualTo _id};
    if (_index < 0) then {grpNull} else {allGroups select _index}
};
private _fnc_unit = {
    params ["_uid"];
    allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _uid},objNull]
};

//--- Changes
if !(_mode isEqualTo "list") then {
    _gangId = round _gangId;
    private _row = [format ["SELECT name, owner, members FROM gangs WHERE id='%1' AND active='1'",_gangId],2] call DB_fnc_asyncCall;
    if (!(_row isEqualType []) || {count _row < 3}) exitWith {};
    _row params ["_name","_owner","_members"];
    _members = ([_members] call _fnc_array) select {_x isEqualType ""};
    private _group = [_gangId] call _fnc_group;
    private _unit = if (_memberUid isEqualTo "") then {objNull} else {[_memberUid] call _fnc_unit};
    private _who = if (isNull _unit) then {_memberUid} else {format ["%1 (%2)",_unit getVariable ["realname",name _unit],_memberUid]};

    switch (_mode) do {
        case "disband": {
            [format ["UPDATE gangs SET active='0' WHERE id='%1'",_gangId],1] call DB_fnc_asyncCall;
            ["CALL deleteOldGangs",1] call DB_fnc_asyncCall;
            if !(isNull _group) then {
                [_group] remoteExecCall ["life_fnc_gangDisbanded",units _group];
                [_group] spawn {uiSleep 5; deleteGroup (_this select 0);};
            };
            [_admin,"Super Admin: Manage Gangs (Force Disband)",format ["Gang %1 (id %2)",_name,_gangId],format ["%1 members",count _members]] call TON_fnc_adminLogWrite;
        };

        case "kick": {
            if !(_memberUid in _members) exitWith {};
            if (_memberUid isEqualTo _owner) exitWith {[1,"STR_SA_GangKickLeader",true,[]] remoteExecCall ["life_fnc_broadcast",owner _admin];};
            _members = _members - [_memberUid];
            [format ["UPDATE gangs SET members='%1' WHERE id='%2'",[_members] call DB_fnc_mresArray,_gangId],1] call DB_fnc_asyncCall;
            if !(isNull _group) then {
                _group setVariable ["gang_members",_members,true];
                if (!isNull _unit && {(group _unit) isEqualTo _group}) then {[_unit,_group] remoteExec ["TON_fnc_clientGangKick",_unit];};
            };
            [_admin,"Super Admin: Manage Gangs (Kick)",format ["Gang %1 (id %2)",_name,_gangId],_who] call TON_fnc_adminLogWrite;
        };

        case "promote": {
            if !(_memberUid in _members) exitWith {};
            if (_memberUid isEqualTo _owner) exitWith {};
            [format ["UPDATE gangs SET owner='%1' WHERE id='%2'",_memberUid,_gangId],1] call DB_fnc_asyncCall;
            if !(isNull _group) then {
                _group setVariable ["gang_owner",_memberUid,true];
                if (!isNull _unit && {(group _unit) isEqualTo _group}) then {
                    _group selectLeader _unit;
                    [_unit,_group] remoteExec ["TON_fnc_clientGangLeader",_unit];
                };
            };
            [_admin,"Super Admin: Manage Gangs (Promote to Leader)",format ["Gang %1 (id %2)",_name,_gangId],_who] call TON_fnc_adminLogWrite;
        };
    };
    uiSleep 0.5; //Let the database changes land before the list is read again
};

//--- The list
private _rows = ["SELECT id, name, owner, members, maxmembers, bank FROM gangs WHERE active='1' ORDER BY name",2,true] call DB_fnc_asyncCall;
if !(_rows isEqualType []) then {_rows = [];};

//Names of everyone in a gang, in one query
private _allUids = [];
private _gangs = _rows apply {
    _x params ["_id","_name","_owner","_members","_max","_bank"];
    _members = ([_members] call _fnc_array) select {_x isEqualType ""};
    if !(_owner in _members) then {_members = [_owner] + _members;};
    _allUids append _members;
    [[_id] call _fnc_num,_name,_owner,_members,[_max] call _fnc_num,[_bank] call _fnc_num]
};
_allUids = (_allUids arrayIntersect _allUids) select {count _x <= 17 && {((toArray _x) findIf {_x < 48 || {_x > 57}}) < 0}};
private _names = [];
if !(_allUids isEqualTo []) then {
    _names = [format ["SELECT pid, name FROM players WHERE pid IN (%1)",(_allUids apply {format ["'%1'",_x]}) joinString ","],2,true] call DB_fnc_asyncCall;
    if !(_names isEqualType []) then {_names = [];};
};
private _onlineUids = allPlayers apply {getPlayerUID _x};

private _out = _gangs apply {
    _x params ["_id","_name","_owner","_members","_max","_bank"];
    [_id,_name,_owner,_members apply {
        private _uid = _x;
        private _n = _names param [_names findIf {(_x select 0) isEqualTo _uid},[]];
        [_uid,_n param [1,_uid],_uid in _onlineUids]
    },_max,_bank]
};

[_out] remoteExecCall ["life_fnc_adminGangsData",owner _admin];

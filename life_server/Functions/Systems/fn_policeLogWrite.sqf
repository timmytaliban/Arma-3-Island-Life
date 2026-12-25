#include "\life_server\script_macros.hpp"
/*
    File: fn_policeLogWrite.sqf

    Description:
    Police Logs: writes one police action to the server's RPT (look for
    "[POLICE LOG]") and keeps it for the Police Logs panel in the admin menu and
    the Police Menu (TON_fnc_policeLogRequest): the last 500 since the server started.

    Server only (NOT in CfgRemoteExec, so clients can't write fake lines). Called by
    TON_fnc_policeLog (actions sent by clients) and by the server functions that do
    the action themselves (checkpoints, evidence, burning plants).

    PARAMETERS:
        0: OBJECT - The officer
        1: STRING - What was done: the end of its name's stringtable key, STR_PLog_<this>
        2: OBJECT or STRING - (Optional) Who / what it was done to. objNull or "" = nothing
        3: STRING or ARRAY  - (Optional) Details, or items [[class, amount], ...] (virtual items or gear; [] = "Nothing illegal found")
        4: STRING - (Optional) Name of one thing placed / removed. The same action by the same officer within
                    MERGE_SECONDS in the same grid is added to that line ("4x Barrier, 1x Cone") instead of a new one
*/
#define LOG_KEEP 500
#define MERGE_SECONDS 300

params [
    ["_cop",objNull,[objNull]],
    ["_id","",[""]],
    ["_target",objNull,[objNull,""]],
    ["_details","",["",[]]],
    ["_thing","",[""]]
];
if (isNull _cop || {_id isEqualTo ""} || {!((side (group _cop)) isEqualTo west)}) exitWith {}; //Police only (e.g. not an admin removing a checkpoint)
private _action = localize ("STR_PLog_" + _id);
private _name = _cop getVariable ["realname",name _cop];
private _uid = getPlayerUID _cop;
private _grid = mapGridPosition _cop;

//"Mike (7656...)", "Hatchback (owner: Mike)", "House (owner: Mike)", ...
private _fnc_target = {
    params ["_obj"];
    if (isNull _obj) exitWith {""};
    if (_obj isKindOf "CAManBase") exitWith {format ["%1 (%2)",_obj getVariable ["realname",name _obj],getPlayerUID _obj]};
    private _label = getText (configFile >> "CfgVehicles" >> (typeOf _obj) >> "displayName");
    private _owner = "";
    private _placeable = _obj getVariable ["life_placeable",[]];
    private _owners = _obj getVariable ["vehicle_info_owners",[]];
    if (_owners isEqualType [] && {!(_owners isEqualTo [])}) then {
        _owner = ((_owners select {_x isEqualType [] && {count _x > 1}}) apply {_x select 1}) joinString ", ";
    } else {
        if !(_placeable isEqualTo []) then {
            _label = getText (missionConfigFile >> "Placeables" >> "Objects" >> (_placeable select 1) >> "displayName");
            if (isLocalized _label) then {_label = localize _label;};
            _owner = _placeable param [3,""];
        } else {
            //A house, or a storage box in one
            private _house = if (_obj isKindOf "House_F") then {_obj} else {[objNull,nearestObject [_obj,"House"]] select ((_obj getVariable ["container_id",-1]) > -1)};
            if (!isNull _house) then {_owner = (_house getVariable ["house_owner",[]]) param [1,""];};
        };
    };
    if (_owner isEqualTo "") then {_label} else {format [localize "STR_PLog_Owner",_label,_owner]}
};
private _targetText = if (_target isEqualType "") then {_target} else {[_target] call _fnc_target};

//Items: "2x Lockpick, 1x MX 6.5 mm"
if (_details isEqualType []) then {
    _details = if (_details isEqualTo []) then {localize "STR_PLog_Nothing"} else {
        (_details apply {
            _x params ["_class","_n"];
            if (_class isEqualTo "money") exitWith {format ["$%1 %2",[_n] call life_fnc_numberText,localize "STR_Admin_EspCash"]};
            private _cfgs = [missionConfigFile >> "VirtualItems" >> _class,configFile >> "CfgWeapons" >> _class,configFile >> "CfgMagazines" >> _class,configFile >> "CfgVehicles" >> _class,configFile >> "CfgGlasses" >> _class];
            private _i = _cfgs findIf {isClass _x};
            private _label = if (_i < 0) then {_class} else {getText ((_cfgs select _i) >> "displayName")};
            if (isLocalized _label) then {_label = localize _label;};
            format ["%1x %2",_n,_label]
        }) joinString ", "
    };
};

diag_log format ["[POLICE LOG] Officer: %1 (%2) | Action: %3 | Target: %4 | Details: %5 | Grid: %6",
    _name,_uid,_action,[_targetText,"-"] select (_targetText isEqualTo ""),[[_details,_thing] select (_details isEqualTo ""),"-"] select ((_details + _thing) isEqualTo ""),_grid];

//Real time = when the mission started + time since
(missionStart + [0,0,0,0,0,0]) params ["","","","_h","_m","_s"];
private _secs = round ((_h * 3600) + (_m * 60) + _s + time) mod 86400;
private _fnc_two = {params ["_n"]; [str _n,"0" + str _n] select (_n < 10)};
private _clock = format ["%1:%2:%3",[floor (_secs / 3600)] call _fnc_two,[floor ((_secs mod 3600) / 60)] call _fnc_two,[_secs mod 60] call _fnc_two];

//Entry: [time, officer, officer's UID, action, target, details, grid] for the panels, then [last changed, things placed] (not sent)
if (isNil "life_police_logs") then {life_police_logs = [];};
private _things = [];
if !(_thing isEqualTo "") then {
    private _i = life_police_logs findIf {
        (_x select 2) isEqualTo _uid && {(_x select 3) isEqualTo _action} && {(_x select 6) isEqualTo _grid}
            && {!((_x select 8) isEqualTo [])} && {(time - (_x select 7)) < MERGE_SECONDS}
    };
    if (_i > -1) then {
        _things = (life_police_logs deleteAt _i) select 8;
    };
    private _t = _things findIf {(_x select 0) isEqualTo _thing};
    if (_t < 0) then {_things pushBack [_thing,1];} else {(_things select _t) set [1,((_things select _t) select 1) + 1];};
    _details = (_things apply {format ["%1x %2",_x select 1,_x select 0]}) joinString ", ";
};
life_police_logs pushBack [_clock,_name,_uid,_action,_targetText,_details,_grid,time,_things];
if (count life_police_logs > LOG_KEEP) then {life_police_logs deleteAt 0;};

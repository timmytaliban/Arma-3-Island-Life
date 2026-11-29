#include "\life_server\script_macros.hpp"
/*
    File: fn_policeDatabase.sqf

    Description:
    Server side of the Police Menu's Database command. Only answers cops,
    and only the cop who sent the request.

    Notes are kept on the server for this session only (lost on restart),
    in TON_police_notes: uid -> [[time, officer, text], ...]. When a note is
    added, every cop gets the updated notes (life_fnc_policeDbNotes).

    PARAMETERS:
        0: OBJECT - The cop
        1: STRING - "wanted"  Reply with the online wanted players (life_fnc_policeDbList)
                    "lookup"  Reply with a player's record (life_fnc_policeDbInfo)
                    "addnote" Add a note to a player
        2: STRING - Player UID (lookup / addnote)
        3: STRING - Note text (addnote)
*/
#define MAX_NOTE_LENGTH 300
#define MAX_NOTES_PER_PLAYER 50

params [
    ["_cop",objNull,[objNull]],
    ["_mode","",[""]],
    ["_uid","",[""]],
    ["_text","",[""]]
];

if (isNull _cop || {!(side _cop isEqualTo west)}) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _cop))}) exitWith {};
private _owner = owner _cop;

if (isNil "TON_police_notes") then {TON_police_notes = createHashMap;};

switch (_mode) do {
    case "wanted": {
        //Online civilians with an active wanted record (same as the wanted menu)
        private _uids = (playableUnits select {side _x isEqualTo civilian}) apply {getPlayerUID _x};
        if (_uids isEqualTo []) exitWith {[[]] remoteExecCall ["life_fnc_policeDbList",_owner];};

        private _in = (_uids apply {format ["'%1'",_x]}) joinString ", ";
        private _result = [format ["SELECT wantedID, wantedName FROM wanted WHERE active='1' AND wantedID in (%1)",_in],2,true] call DB_fnc_asyncCall;
        [_result] remoteExecCall ["life_fnc_policeDbList",_owner];
    };

    case "lookup": {
        if (_uid isEqualTo "") exitWith {};

        //Wanted + warrants
        private _wantedRow = [format ["SELECT wantedCrimes, wantedBounty FROM wanted WHERE active='1' AND wantedID='%1'",_uid],2] call DB_fnc_asyncCall;
        private _wanted = !(count _wantedRow isEqualTo 0);
        private _crimes = [];
        private _bounty = 0;
        if (_wanted) then {
            _crimes = [_wantedRow select 0] call DB_fnc_mresToArray;
            if (_crimes isEqualType "") then {_crimes = call compile format ["%1",_crimes];};
            if !(_crimes isEqualType []) then {_crimes = [];};
            _bounty = _wantedRow select 1;
            if (_bounty isEqualType "") then {_bounty = parseNumber _bounty;};
        };

        //Civilian licenses, as saved in the database: [[variable name, has it], ...]
        private _licRow = [format ["SELECT civ_licenses FROM players WHERE pid='%1'",_uid],2] call DB_fnc_asyncCall;
        private _licenses = [];
        if !(count _licRow isEqualTo 0) then {
            _licenses = [_licRow select 0] call DB_fnc_mresToArray;
            if (_licenses isEqualType "") then {_licenses = call compile format ["%1",_licenses];};
            if !(_licenses isEqualType []) then {_licenses = [];};
            _licenses = _licenses apply {[_x select 0, [_x select 1,1] call DB_fnc_bool]};
        };

        //Civilian vehicles they own that aren't destroyed: [[classname, plate, out of the garage], ...]
        //(active = 0 is in the garage, the same as the garage menu uses; active = 1 is out in the world)
        private _vehRows = [format ["SELECT classname, plate, active FROM vehicles WHERE pid='%1' AND alive='1' AND side='civ' ORDER BY active, classname",_uid],2,true] call DB_fnc_asyncCall;
        private _vehicles = _vehRows apply {
            _x params [["_class","",[""]],["_plate",0,[0,""]],["_active",0,[0,false,""]]];
            if (_active isEqualType "") then {_active = parseNumber _active;};
            [_class, [str _plate,_plate] select (_plate isEqualType ""), [_active,1] call DB_fnc_bool]
        };

        [_uid,_wanted,_crimes,_licenses,TON_police_notes getOrDefault [_uid,[]],_bounty,_vehicles] remoteExecCall ["life_fnc_policeDbInfo",_owner];
    };

    case "addnote": {
        if (_uid isEqualTo "" || {_text isEqualTo ""}) exitWith {};
        _text = _text select [0,MAX_NOTE_LENGTH];

        systemTime params ["","","","_h","_m"];
        private _time = format ["%1%2:%3%4",["","0"] select (_h < 10),_h,["","0"] select (_m < 10),_m];

        private _notes = TON_police_notes getOrDefault [_uid,[]];
        _notes pushBack [_time,_cop getVariable ["realname",name _cop],_text];
        if (count _notes > MAX_NOTES_PER_PLAYER) then {_notes deleteAt 0;};
        TON_police_notes set [_uid,_notes];

        diag_log format ["TON_fnc_policeDatabase: %1 (%2) added a note to %3: %4",name _cop,getPlayerUID _cop,_uid,_text];
        [_uid,_notes] remoteExecCall ["life_fnc_policeDbNotes",west]; //Everyone viewing that player sees it
    };
};

#include "..\..\script_macros.hpp"
/*
    File: fn_policePatrol.sqf

    Description:
    The Police Menu's Patrol Missions. Settings in Config_Master.hpp:
        blufor_patrols[]          patrol points: objects placed in the mission (their variable name) or map markers
        patrol_radius             metres around the point that count as being there (100)
        patrol_time               seconds to stay there for the full reward (120)
        patrol_reward_multiplier  reward = distance to the point when it's given (m) x this
        patrol_early_share        share of the reward for leaving before the time is up (0.5)
        patrol_recent_exclude     the next point can't be one of the last this many completed (2)

    Begin Patrol: a random point is given (not one of the recent ones), with a
    marker, its area on the map and a task. The reward is worked out from how far
    away it is. Reach the area, then stay inside it for patrol_time: full reward.
    Leave before that: patrol_early_share of it. Either way the next point is given
    straight away. End Patrol (or dying / leaving the police) stops it; nothing is
    paid for the point in progress.

    PARAMETERS:
        0: STRING - "toggle"  Open / close the panel
                    "refresh" Update the panel's status
                    "show"    Centre the panel's map on the patrol point
                    "begin" / "end"
*/
#define MARKER "life_patrol_point"
#define MARKER_AREA "life_patrol_area"

disableSerialization;
params [["_mode","",[""]]];

private _display = findDisplay 9950;

//Where a patrol point is: an object placed in the mission with that variable name (like the delivery
//points), or a map marker with that name. [0,0,0] if neither exists
private _fnc_pointPos = {
    params ["_name"];
    private _obj = missionNamespace getVariable [_name,objNull];
    if (_obj isEqualType objNull && {!isNull _obj}) exitWith {getPosATL _obj};
    getMarkerPos _name
};

//Marker, area and task gone
private _fnc_clear = {
    deleteMarkerLocal MARKER;
    deleteMarkerLocal MARKER_AREA;
    if !(isNull life_police_patrolTask) then {player removeSimpleTask life_police_patrolTask; life_police_patrolTask = taskNull;};
};

switch (_mode) do {
    case "toggle": {
        if (isNull _display) exitWith {};
        if (life_police_patrolMode) exitWith {["overview"] call life_fnc_policePlaceholder;};
        ["patrol"] call life_fnc_policeSetPanel;
        ["refresh"] call life_fnc_policePatrol;
        ["show"] call life_fnc_policePatrol; //Map on the patrol point (or on them if there isn't one)
    };

    case "refresh": {
        if (isNull _display || {!life_police_patrolMode}) exitWith {};
        private _text = format ["<t size='1.1'>%1 <t color='%2'>%3</t></t><br/>",
            localize "STR_Police_PatrolStatus",["#FF4D4D","#3BFF5C"] select life_police_patrolActive,
            localize (["STR_Police_PatrolInactive","STR_Police_PatrolActive"] select life_police_patrolActive)];
        if (life_police_patrolActive && {!(life_police_patrolPoint isEqualTo "")}) then {
            private _pos = [life_police_patrolPoint] call _fnc_pointPos;
            _text = _text + format ["<t color='#B5B5B5'>%1</t> %2 m<br/><t color='#B5B5B5'>%3</t> $%4<br/><t color='#B5B5B5'>%5</t> %6<br/>",
                localize "STR_Police_PatrolDistance",round (player distance2D _pos),
                localize "STR_Police_PatrolReward",[life_police_patrolReward] call life_fnc_numberText,
                localize "STR_Police_PatrolState",life_police_patrolState];
        };
        _text = _text + format ["<t color='#B5B5B5'>%1</t> $%2",localize "STR_Police_PatrolEarned",[life_police_patrolEarned] call life_fnc_numberText];
        _text = _text + format ["<br/><br/><t color='#9A9A9A' size='0.9'>%1</t>",format [localize "STR_Police_PatrolHelp",(LIFE_SETTINGS(getNumber,"patrol_time")) / 60]];
        _text = format ["<t size='0.9'>%1</t>",_text];
        (_display displayCtrl 9980) ctrlSetStructuredText parseText _text;
        (_display displayCtrl 9981) ctrlEnable !life_police_patrolActive;
        (_display displayCtrl 9982) ctrlEnable life_police_patrolActive;
    };

    case "show": {
        if !(life_police_patrolMode) exitWith {};
        //Centre the map on the patrol point (or on the officer if there isn't one)
        if (isNull _display) exitWith {};
        private _map = _display displayCtrl 9983;
        private _pos = if (life_police_patrolActive && {!(life_police_patrolMapPos isEqualTo [])}) then {life_police_patrolMapPos} else {getPosATL player};
        _map ctrlMapAnimAdd [0.5,0.08,_pos];
        ctrlMapAnimCommit _map;
    };

    case "end": {
        if !(life_police_patrolActive) exitWith {};
        life_police_patrolActive = false; //The patrol loop stops and cleans up
        call _fnc_clear;
        hint localize "STR_Police_PatrolEnded";
        ["refresh"] call life_fnc_policePatrol;
    };

    case "begin": {
        if (life_police_patrolActive) exitWith {};
        if !(playerSide isEqualTo west) exitWith {};
        private _points = LIFE_SETTINGS(getArray,"blufor_patrols") select {!(([_x] call _fnc_pointPos) isEqualTo [0,0,0])};
        if (_points isEqualTo []) exitWith {hint localize "STR_Police_PatrolNoPoints";};

        life_police_patrolActive = true;
        ["refresh"] call life_fnc_policePatrol;

        [_points,_fnc_clear,_fnc_pointPos] spawn {
            params ["_points","_fnc_clear","_fnc_pointPos"];
            private _radius = LIFE_SETTINGS(getNumber,"patrol_radius") max 5;
            private _holdTime = LIFE_SETTINGS(getNumber,"patrol_time") max 1;
            private _mult = LIFE_SETTINGS(getNumber,"patrol_reward_multiplier");
            private _share = LIFE_SETTINGS(getNumber,"patrol_early_share");
            private _exclude = LIFE_SETTINGS(getNumber,"patrol_recent_exclude") max 0;
            private _fnc_stop = {!life_police_patrolActive || {!alive player} || {!(playerSide isEqualTo west)}};

            while {!(call _fnc_stop)} do {
                //--- Next point: not one of the last few completed (if there are enough points to choose from)
                private _recent = life_police_patrolRecent select [((count life_police_patrolRecent) - _exclude) max 0,_exclude];
                private _choices = _points - _recent;
                if (_choices isEqualTo []) then {_choices = _points - [life_police_patrolRecent param [(count life_police_patrolRecent) - 1,""]];};
                if (_choices isEqualTo []) then {_choices = _points;};
                private _point = selectRandom _choices;
                private _pos = [_point] call _fnc_pointPos;
                private _reward = round ((player distance2D _pos) * _mult);
                life_police_patrolPoint = _point;
                life_police_patrolMapPos = _pos;
                life_police_patrolReward = _reward;
                life_police_patrolState = localize "STR_Police_PatrolEnRoute";

                //Marker, its area, and a task pointing at it
                call _fnc_clear;
                private _m = createMarkerLocal [MARKER,_pos];
                _m setMarkerTypeLocal "mil_objective";
                _m setMarkerColorLocal "ColorBLUFOR";
                _m setMarkerTextLocal localize "STR_Police_PatrolMarker";
                private _a = createMarkerLocal [MARKER_AREA,_pos];
                _a setMarkerShapeLocal "ELLIPSE";
                _a setMarkerSizeLocal [_radius,_radius];
                _a setMarkerBrushLocal "SolidFull";
                _a setMarkerAlphaLocal 0.25;
                _a setMarkerColorLocal "ColorBLUFOR";
                life_police_patrolTask = player createSimpleTask [localize "STR_Police_PatrolTaskTitle"];
                life_police_patrolTask setSimpleTaskDescription [
                    format [localize "STR_Police_PatrolTaskDesc",_radius,[_holdTime,"MM:SS"] call BIS_fnc_secondsToString,[_reward] call life_fnc_numberText],
                    localize "STR_Police_PatrolTaskTitle",localize "STR_Police_PatrolTaskTitle"];
                life_police_patrolTask setSimpleTaskDestination _pos;
                life_police_patrolTask setTaskState "Assigned";
                player setCurrentTask life_police_patrolTask;
                ["TaskAssigned",["",format [localize "STR_Police_PatrolNew",round (player distance2D _pos),[_reward] call life_fnc_numberText]]] call BIS_fnc_showNotification;
                ["show"] call life_fnc_policePatrol; //The panel's map follows the new point (if it's open)
                ["refresh"] call life_fnc_policePatrol;

                //--- Getting there
                waitUntil {uiSleep 1; ["refresh"] call life_fnc_policePatrol; (call _fnc_stop) || {(player distance2D _pos) <= _radius}};
                if (call _fnc_stop) exitWith {};

                //--- Staying there
                private _end = diag_tickTime + _holdTime;
                [localize "STR_Police_PatrolArrived",[0.3,1,0.35,1],3] call life_fnc_hudMessage;
                waitUntil {
                    uiSleep 1;
                    private _left = (_end - diag_tickTime) max 0;
                    life_police_patrolState = format [localize "STR_Police_PatrolHolding",[_left,"MM:SS"] call BIS_fnc_secondsToString];
                    hintSilent format [localize "STR_Police_PatrolCountdown",[_left,"MM:SS"] call BIS_fnc_secondsToString];
                    ["refresh"] call life_fnc_policePatrol;
                    (call _fnc_stop) || {(player distance2D _pos) > _radius} || {diag_tickTime >= _end}
                };
                hintSilent "";
                if (call _fnc_stop) exitWith {};

                //--- Paid: full, or the early share for leaving before the time was up
                private _full = diag_tickTime >= _end;
                private _pay = round ([_reward * _share,_reward] select _full);
                BANK = BANK + _pay;
                [1] call SOCK_fnc_updatePartial;
                life_police_patrolCount = life_police_patrolCount + 1;
                life_police_patrolEarned = life_police_patrolEarned + _pay;
                life_police_patrolRecent pushBack _point;
                if (count life_police_patrolRecent > 10) then {life_police_patrolRecent deleteAt 0;};
                [format [localize (["STR_Police_PatrolPaidEarly","STR_Police_PatrolPaidFull"] select _full),[_pay] call life_fnc_numberText],
                    [[1,0.7,0.3,1],[0.3,1,0.35,1]] select _full,4] call life_fnc_hudMessage;
                hint format [localize (["STR_Police_PatrolPaidEarly","STR_Police_PatrolPaidFull"] select _full),[_pay] call life_fnc_numberText];
                uiSleep 2;
            };

            //Stopped (End Patrol, death, not a cop any more)
            if (life_police_patrolActive) then {
                life_police_patrolActive = false;
                hint localize "STR_Police_PatrolEnded";
            };
            call _fnc_clear;
            life_police_patrolPoint = "";
            life_police_patrolMapPos = [];
            ["refresh"] call life_fnc_policePatrol;
        };
    };
};

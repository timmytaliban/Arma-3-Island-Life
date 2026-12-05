#include "..\..\script_macros.hpp"
/*
    File: fn_restrain.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Restrains the client. Runs on the restrained player until "restrained" is false.
    Used by police restraints, admin restraints and civilian zipties
    (core\civilian\fn_ziptieAction.sqf; those also set "ziptied").
    While "restrainedDown" is true (Lie Down, civilian interaction menu) the
    player stays in Acts_ExecutionVictim_Loop instead of standing.

    PARAMETERS:
        0: OBJECT - Who restrained them
        1: BOOL   - (Optional) Zipties (civilian) instead of police restraints
*/
#define DOWN_ANIM "Acts_ExecutionVictim_Loop"
#define STAND_ANIM "AmovPercMstpSnonWnonDnon_Ease"
private ["_cop","_player","_vehicle"];
_cop = [_this,0,objNull,[objNull]] call BIS_fnc_param;
private _ziptie = [_this,1,false,[false]] call BIS_fnc_param;
_player = player;
_vehicle = vehicle player;
if (isNull _cop) exitWith {};

//Monitor excessive restrainment
//Police: let go after 5 minutes with no cop within 30m. Zipties: with no other player within 30m.
[] spawn {
    private "_time";
    for "_i" from 0 to 1 step 0 do {
        _time = time;
        waitUntil {(time - _time) > (5 * 60)};

        if (!(player getVariable ["restrained",false])) exitWith {};
        private _zip = player getVariable ["ziptied",false];
        private _alone = if (_zip) then {
            (allPlayers findIf {!(_x isEqualTo player) && {alive _x} && {_x distance player < 30}}) < 0
        } else {
            !([west,getPos player,30] call life_fnc_nearUnits)
        };
        if (_alone && (player getVariable ["restrained",false]) && isNull objectParent player) exitWith {
            player setVariable ["restrained",false,true];
            player setVariable ["Escorting",false,true];
            player setVariable ["transporting",false,true];
            player setVariable ["ziptied",false,true];
            player setVariable ["restrainedDown",false,true];
            detach player;
            titleText[localize (["STR_Cop_ExcessiveRestrain","STR_Ziptie_Excessive"] select _zip),"PLAIN"];
        };
    };
};

titleText[format [localize (["STR_Cop_Restrained","STR_Ziptie_Restrained"] select _ziptie),_cop getVariable ["realname",name _cop]],"PLAIN"];

life_disable_getIn = true;
life_disable_getOut = false;

while {player getVariable  "restrained"} do {
    private _down = player getVariable ["restrainedDown",false];
    private _anim = [STAND_ANIM,DOWN_ANIM] select _down;
    if (isNull objectParent player) then {
        if (_down) then {
            //Lying down: switchMove (no transition into it), shown to everyone
            if !((animationState player) == (toLower DOWN_ANIM)) then {
                player switchMove DOWN_ANIM;
                [player,DOWN_ANIM,true] remoteExecCall ["life_fnc_animSync",RCLIENT];
            };
        } else {
            //Standing up again from lying down: out of it first, then the normal restrained pose
            if ((animationState player) == (toLower DOWN_ANIM)) then {
                player switchMove "";
                [player,"",true] remoteExecCall ["life_fnc_animSync",RCLIENT];
            };
            player playMove STAND_ANIM;
        };
    };

    _state = vehicle player;
    waitUntil {
        animationState player != _anim || !(player getVariable "restrained") || vehicle player != _state
        || {!((player getVariable ["restrainedDown",false]) isEqualTo _down)}
        || {(player getVariable ["Escorting",false]) && {!isNull attachedTo player} && {!alive attachedTo player}}
    };

    if (!alive player) exitWith {
        player setVariable ["restrained",false,true];
        player setVariable ["Escorting",false,true];
        player setVariable ["transporting",false,true];
        player setVariable ["ziptied",false,true];
        player setVariable ["restrainedDown",false,true];
        detach _player;
    };

    if (!alive _cop) then {
        player setVariable ["Escorting",false,true];
        detach player;
    };

    //Whoever was escorting me died: let go of their body
    if ((player getVariable ["Escorting",false]) && {!isNull attachedTo player} && {!alive attachedTo player}) then {
        player setVariable ["Escorting",false,true];
        detach player;
    };

    if (!(isNull objectParent player) && life_disable_getIn) then {
        player action["eject",vehicle player];
    };

    if (!(isNull objectParent player) && !(vehicle player isEqualTo _vehicle)) then {
        _vehicle = vehicle player;
    };

    if (isNull objectParent player && life_disable_getOut) then {
        player moveInCargo _vehicle;
    };

    if (!(isNull objectParent player) && life_disable_getOut && (driver (vehicle player) isEqualTo player)) then {
        player action["eject",vehicle player];
        player moveInCargo _vehicle;
    };

    if (!(isNull objectParent player) && life_disable_getOut) then {
        _turrets = [[-1]] + allTurrets _vehicle;
        {
            if (_vehicle turretUnit [_x select 0] isEqualTo player) then {
                player action["eject",vehicle player];
                sleep 1;
                player moveInCargo _vehicle;
            };
        }forEach _turrets;
    };
};

//disableUserInput false;

if (alive player) then {
    if ((animationState player) == (toLower DOWN_ANIM)) then {
        //Was lying down: back on their feet, for everyone
        player switchMove "";
        [player,"",true] remoteExecCall ["life_fnc_animSync",RCLIENT];
    } else {
        player switchMove "AmovPercMstpSlowWrflDnon_SaluteIn";
    };
    player setVariable ["Escorting",false,true];
    player setVariable ["transporting",false,true];
    player setVariable ["ziptied",false,true];
    player setVariable ["restrainedDown",false,true];
    detach player;
};

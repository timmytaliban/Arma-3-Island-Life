#include "..\..\script_macros.hpp"
/*
    File: fn_adminFly.sqf

    Description:
    Admin Powers "Fly Mode" toggle (noclip). While on, your position is held
    every frame (no gravity) and moved by your keys, so you can fly through
    walls / terrain and still turn and look around with the mouse as normal.
    Also turns God Mode on; turning Fly Mode off puts God Mode back the way it was.

    Controls (while on):
        Mouse       turn / look (you fly the way you're looking)
        W / S       forward / back
        A / D       left / right
        Space / C   up / down
        Shift       faster

    Turning it off sets you down on the surface below you. It also switches
    off on death / respawn.

    PARAMETERS:
        0: STRING - "toggle" (default) or "off"
*/
#define MIN_ADMIN_LEVEL 2
#define FLY_SPEED 12        //Metres per second
#define FLY_FAST 4          //Speed multiplier while holding Shift
#define FLY_KEYS [17,31,30,32,57,46,42] //DIK: W, S, A, D, Space, C, Left Shift

params [["_mode","toggle",[""]]];

private _fnc_off = {
    if (!isNil "life_admin_flyEH") then {removeMissionEventHandler ["EachFrame",life_admin_flyEH]; life_admin_flyEH = nil;};
    if (!isNil "life_admin_flyKeyDown") then {(findDisplay 46) displayRemoveEventHandler ["KeyDown",life_admin_flyKeyDown]; life_admin_flyKeyDown = nil;};
    if (!isNil "life_admin_flyKeyUp") then {(findDisplay 46) displayRemoveEventHandler ["KeyUp",life_admin_flyKeyUp]; life_admin_flyKeyUp = nil;};

    if (life_admin_fly && {alive player}) then {
        //Set down on whatever surface is below (ground, roof, ...)
        private _pos = getPosASL player;
        private _hit = lineIntersectsSurfaces [_pos, _pos vectorAdd [0,0,-5000], player, objNull, true, 1];
        if !(_hit isEqualTo []) then {player setPosASL ((_hit select 0) select 0);} else {player setPosATL [_pos select 0,_pos select 1,0];};
        player setVelocity [0,0,0];
    };

    //God Mode back to how it was before flying
    if (life_admin_fly && {!life_admin_flyGodBefore}) then {
        life_god = false;
        player allowDamage true;
    };
    life_admin_fly = false;
    life_admin_flyKeys = [];
};

if (_mode isEqualTo "off") exitWith {call _fnc_off;};

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

if (life_admin_fly) exitWith {
    call _fnc_off;
    ["STR_Admin_Fly",false] call life_fnc_adminToggleMsg;
};

if (!alive player || {!(isNull objectParent player)}) exitWith {hint localize "STR_ANOTF_FlyNotNow";};

//God Mode on (remember if it already was)
life_admin_flyGodBefore = life_god;
life_god = true;
player allowDamage false;

life_admin_fly = true;
life_admin_flyKeys = [];
life_admin_flyPos = getPosASL player; //Where we hold the player each frame
life_admin_flyLast = diag_tickTime;

//Track which fly keys are held (and stop them doing their normal thing, like walking)
life_admin_flyKeyDown = (findDisplay 46) displayAddEventHandler ["KeyDown",{
    params ["","_key"];
    if (life_admin_fly && {_key in FLY_KEYS}) then {life_admin_flyKeys pushBackUnique _key; true} else {false};
}];
life_admin_flyKeyUp = (findDisplay 46) displayAddEventHandler ["KeyUp",{
    params ["","_key"];
    life_admin_flyKeys = life_admin_flyKeys - [_key];
    false
}];

//Every frame: move the held position by the keys (along where you're looking), then hold the player there
life_admin_flyEH = addMissionEventHandler ["EachFrame",{
    if (!life_admin_fly) exitWith {};
    if (!alive player || {!(isNull objectParent player)}) exitWith {["off"] call life_fnc_adminFly;};

    //Time since the last frame (diag_tickTime works on every Arma 3 version)
    private _dt = (diag_tickTime - life_admin_flyLast) min 0.1;
    life_admin_flyLast = diag_tickTime;

    if !(dialog) then { //Don't move while a menu is open
        private _keys = life_admin_flyKeys;
        private _fwd = (positionCameraToWorld [0,0,1]) vectorDiff (positionCameraToWorld [0,0,0]);
        private _right = vectorNormalized ([_fwd select 1, -(_fwd select 0), 0]);
        private _move = [0,0,0];
        if (17 in _keys) then {_move = _move vectorAdd _fwd;};                //W
        if (31 in _keys) then {_move = _move vectorDiff _fwd;};               //S
        if (32 in _keys) then {_move = _move vectorAdd _right;};              //D
        if (30 in _keys) then {_move = _move vectorDiff _right;};             //A
        if (57 in _keys) then {_move = _move vectorAdd [0,0,1];};             //Space
        if (46 in _keys) then {_move = _move vectorDiff [0,0,1];};            //C

        if !(_move isEqualTo [0,0,0]) then {
            private _speed = FLY_SPEED * ([1,FLY_FAST] select (42 in _keys)) * _dt;
            life_admin_flyPos = life_admin_flyPos vectorAdd ((vectorNormalized _move) vectorMultiply _speed);
        };
    };

    //Hold position (cancels gravity); the mouse still turns the body as normal
    player setVelocity [0,0,0];
    player setPosASL life_admin_flyPos;
}];

["STR_Admin_Fly",true,localize "STR_ANOTF_FlyOn"] call life_fnc_adminToggleMsg; //(The hint also lists the controls)
closeDialog 0; //Back to the game to fly

/*
    File: fn_drugSmoke.sqf

    Description:
    Smoke coming off a player for a few seconds after they take a drug
    (Config_Buffs.hpp useSmoke / useSmokeTime). Runs on every player's game
    (particles only exist on the machine that makes them), sent by the player
    who took it (fn_useBuffItem.sqf).

    It's the editor's Smoke module (ModuleEffectsSmoke_F) done by script,
    with these module settings:
        Colour            from the drug (RGBA)
        Effect size       0.1
        Particle density  0.25
        Particle life     5
        Particle size     0.25
        Effect expansion  0.25
        Particle speed    1
        Particle lifting  1
        Wind effect       1
    The smoke follows the player (on their head) and stops after the time given.

    PARAMETERS:
        0: OBJECT - The player
        1: ARRAY  - Colour [red, green, blue, alpha] (0 - 1)
        2: NUMBER - Seconds
*/
#define EFFECT_SIZE 0.1
#define DENSITY 0.25
#define LIFETIME 5
#define SIZE 0.25
#define EXPANSION 0.25
#define SPEED 1
#define LIFTING 1
#define WIND 1

params [["_unit",objNull,[objNull]],["_colour",[1,1,1,0.5],[[]]],["_time",5,[0]]];

if (!hasInterface || {isNull _unit} || {!alive _unit}) exitWith {};
if !(count _colour isEqualTo 4 && {(_colour findIf {!(_x isEqualType 0)}) < 0}) exitWith {};
_time = (_time max 1) min 30;
if (_unit distance (positionCameraToWorld [0,0,0]) > 1500) exitWith {}; //Too far away to see

_colour params ["_r","_g","_b","_a"];
private _fnc_col = {params ["_m","_alpha"]; [_m * _r,_m * _g,_m * _b,_alpha * _a]};

private _emitter = "#particlesource" createVehicleLocal (getPosATL _unit);
_emitter setParticleParams [
    ["\A3\Data_F\ParticleEffects\Universal\Universal_02",8,0,40,1],"","Billboard",1,LIFETIME,
    [0,0,0],[0,0,2 * SPEED],0,0.05,0.04 * LIFTING,0.05 * WIND,
    [SIZE + 1,1.8 * SIZE + 15], //Sizes over its life
    [[0.7,0.7] call _fnc_col,[0.7,0.6] call _fnc_col,[0.7,0.45] call _fnc_col,[0.84,0.28] call _fnc_col,[0.84,0.16] call _fnc_col,
     [0.84,0.09] call _fnc_col,[0.84,0.06] call _fnc_col,[1,0.02] call _fnc_col,[1,0] call _fnc_col],
    [1,0.55,0.35],0.1,0.08 * EXPANSION,"","",""
];
_emitter setParticleRandom [LIFETIME / 2,[0.5 * EFFECT_SIZE,0.5 * EFFECT_SIZE,0.2 * EFFECT_SIZE],[0.3,0.3,0.5],1,0,[0,0,0,0.06],0,0];
_emitter setDropInterval (1 / (DENSITY * 10));
_emitter attachTo [_unit,[0,0.1,0.1],"head"];

[_emitter,_unit,_time] spawn {
    params ["_emitter","_unit","_time"];
    private _end = diag_tickTime + _time;
    waitUntil {uiSleep 0.25; diag_tickTime >= _end || {isNull _unit} || {!alive _unit}};
    deleteVehicle _emitter;
};

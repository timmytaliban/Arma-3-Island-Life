/*
    File: fn_plantBurnFx.sqf

    Description:
    Planting System: fire, smoke and a glow where a plant is burning, with no damage (the server,
    life_server fn_plantBurn.sqf, sends it to every player and
    deletes the plant once the smoke has cleared). Only on this computer. Full fire for the first 60% of the
    time, then it dies down until it's out; the smoke (two sources)
    lingers a little longer. Skipped if the player is far away.

    PARAMETERS:
        0: ARRAY  - Position (ATL)
        1: NUMBER - Seconds the fire burns
        2: NUMBER - Seconds the smoke lingers after that
*/
params [["_pos",[],[[]],3],["_seconds",30,[0]],["_smokeSeconds",10,[0]]];
if (!hasInterface || {count _pos < 3}) exitWith {};
if ((player distance _pos) > 2000) exitWith {};
if (!isRemoteExecuted || {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};

//First particle effect (CfgCloudlets) that exists
private _fnc_effect = {
    params ["_classes","_pos"];
    private _class = _classes param [_classes findIf {isClass (configFile >> "CfgCloudlets" >> _x)},""];
    if (_class isEqualTo "") exitWith {objNull};
    private _src = "#particlesource" createVehicleLocal _pos;
    _src setPosATL _pos;
    _src setParticleClass _class;
    _src
};

//Fire: drawn with our own particle settings, not a fire class (those burn anyone standing in them).
//These have no damage, so nobody gets hurt.
private _fire = "#particlesource" createVehicleLocal _pos;
_fire setPosATL _pos;
_fire setParticleParams [
    ["\A3\data_f\ParticleEffects\Universal\Universal",16,10,32], "", "Billboard",
    1, 0.9,                         //Timer period, lifetime (s)
    [0,0,0.05], [0,0,0.35],         //Position (from the source), velocity (rises)
    0, 0.05, 0.04, 0.03,            //Rotation, weight, volume, rubbing
    [0.24,0.36,0.16],               //Size over its life (metres)
    [[1,1,1,0.9],[1,0.8,0.6,0.7],[1,0.6,0.4,0]], //Colour: bright, then fades
    [1], 0.01, 0.01, "", "", ""
];
_fire setParticleRandom [0.3,[0.15,0.15,0.03],[0.05,0.05,0.1],10,0.06,[0,0,0,0],0,0];
_fire setDropInterval 0.015;
//Smoke: two sources (twice the smoke), a little apart
private _smoke = [
    [["MediumDestructionSmoke","SmallDestructionSmoke"],_pos vectorAdd [0.3,0.2,0.3]] call _fnc_effect,
    [["MediumDestructionSmoke","SmallDestructionSmoke"],_pos vectorAdd [-0.3,-0.2,0.5]] call _fnc_effect
];

private _light = "#lightpoint" createVehicleLocal _pos;
_light setPosATL (_pos vectorAdd [0,0,1]);
_light setLightColor [1,0.55,0.25];
_light setLightAmbient [1,0.4,0.15];
_light setLightBrightness 1.2;
_light setLightAttenuation [1,0,0,0.6];

[_fire,_smoke,_light,_seconds,_smokeSeconds] spawn {
    params ["_fire","_smoke","_light","_seconds","_smokeSeconds"];
    private _start = diag_tickTime;
    //Full fire for the first 60%, then it dies down with the plant (fewer flames, dimmer glow) until it's gone
    while {(diag_tickTime - _start) < _seconds} do {
        private _pct = (diag_tickTime - _start) / _seconds;
        private _strength = 1 - (((_pct - 0.6) / 0.4) max 0); //1 until 60%, then down to 0
        _fire setDropInterval (0.015 + (0.1 * (1 - _strength)));
        _light setLightBrightness ((0.9 + random 0.6) * _strength);
        uiSleep 0.1;
    };
    deleteVehicle _fire;
    deleteVehicle _light;
    uiSleep _smokeSeconds; //Smoke lingers after the fire is out (the plant is deleted when it clears)
    {deleteVehicle _x;} forEach _smoke;
};

/*
    File: fn_plantBurnFx.sqf

    Description:
    Planting System: fire, smoke and a glow where a plant is burning (the server,
    life_server fn_plantBurn.sqf, sends it to every player and sinks the plant into
    the ground meanwhile). Only on this computer. The fire stops after the given
    seconds; the smoke lingers a little longer. Skipped if the player is far away.

    PARAMETERS:
        0: ARRAY  - Position (ATL)
        1: NUMBER - Seconds the fire burns
*/
params [["_pos",[],[[]],3],["_seconds",8,[0]]];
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

private _fire = [["MediumDestructionFire","SmallDestructionFire"],_pos] call _fnc_effect;
private _smoke = [["MediumDestructionSmoke","SmallDestructionSmoke"],_pos vectorAdd [0,0,0.3]] call _fnc_effect;

private _light = "#lightpoint" createVehicleLocal _pos;
_light setPosATL (_pos vectorAdd [0,0,1]);
_light setLightColor [1,0.55,0.25];
_light setLightAmbient [1,0.4,0.15];
_light setLightBrightness 1.2;
_light setLightAttenuation [1,0,0,0.6];

[_fire,_smoke,_light,_seconds] spawn {
    params ["_fire","_smoke","_light","_seconds"];
    private _start = diag_tickTime;
    //The glow flickers, then dies down over the last two seconds
    while {(diag_tickTime - _start) < _seconds} do {
        private _left = _seconds - (diag_tickTime - _start);
        _light setLightBrightness ((0.9 + random 0.6) * ((_left / 2) min 1));
        uiSleep 0.1;
    };
    deleteVehicle _fire;
    deleteVehicle _light;
    uiSleep 6; //Smoke lingers
    deleteVehicle _smoke;
};

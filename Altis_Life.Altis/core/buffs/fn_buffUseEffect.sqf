/*
    File: fn_buffUseEffect.sqf

    Description:
    A small screen effect on THIS player when a buff item kicks in
    (Config_Buffs.hpp useEffect / useEffectTime). Starts strong and fades out.
    Spawn it: [name, seconds] spawn life_fnc_buffUseEffect;

        ""        Nothing
        "blur"    Blurry vision
        "chroma"  Colour fringing (red / blue edges)
        "bright"  Short bright flash, colours boosted
        "wobble"  Wavy, watery distortion

    To add one: add a case below (create, adjust, commit; fade it back to
    normal over _time; then destroy).

    PARAMETERS:
        0: STRING - Effect name
        1: NUMBER - (Optional) Seconds to fade, default 3
*/
params [["_effect","",[""]],["_time",3,[0]]];
if (_time <= 0) then {_time = 3;};

//[ppEffect type, priority, start values, normal values]
private _settings = switch (toLower _effect) do {
    case "blur":   {["DynamicBlur", 400, [2.5], [0]]};
    case "chroma": {["ChromAberration", 200, [0.04,0.04,true], [0,0,true]]};
    case "bright": {["ColorCorrections", 1500, [1.4,1.2,0,[0,0,0,0],[1.4,1.4,1.4,1.3],[0.3,0.3,0.3,0]], [1,1,0,[0,0,0,0],[1,1,1,1],[0.3,0.3,0.3,0]]]};
    case "wobble": {["WetDistortion", 300, [1,0.3,0.3,4.1,3.7,2.5,1.85,0.0054,0.0041,0.05,0.0070,1,1,1,1], [0,0,0,4.1,3.7,2.5,1.85,0.0054,0.0041,0.05,0.0070,1,1,1,1]]};
    default {[]};
};
if (_settings isEqualTo []) exitWith {};
_settings params ["_type","_priority","_startValues","_endValues"];

//Find a free priority (another effect may be using it)
private _handle = -1;
while {_handle < 0} do {
    _handle = ppEffectCreate [_type,_priority];
    _priority = _priority + 1;
};

_handle ppEffectEnable true;
_handle ppEffectAdjust _startValues;
_handle ppEffectCommit 0;
uiSleep 0.1;
_handle ppEffectAdjust _endValues;
_handle ppEffectCommit _time;
waitUntil {ppEffectCommitted _handle};
uiSleep 0.1;
_handle ppEffectEnable false;
ppEffectDestroy _handle;

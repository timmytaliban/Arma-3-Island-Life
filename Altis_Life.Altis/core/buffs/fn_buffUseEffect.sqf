/*
    File: fn_buffUseEffect.sqf

    Description:
    A small screen effect on THIS player when a buff item kicks in
    (Config_Buffs.hpp useEffect / useEffectTime). Starts strong and fades out.
    Spawn it: [name, seconds, buff] spawn life_fnc_buffUseEffect;

        ""        Nothing
        "blur"    Blurry vision
        "chroma"  Colour fringing (red / blue edges)
        "bright"  Short bright flash, colours boosted
        "wobble"  Wavy, watery distortion
        Subtle (for the longer after-effects):
        "tint_green"   Green tint
        "chroma_light" Light colour fringing
        "tint_dull"    Dull, washed-out warm tint

    To add one: add a case below (create, adjust, commit; fade it back to
    normal over _time; then destroy).

    PARAMETERS:
        0: STRING - Effect name
        1: NUMBER - (Optional) How long it lasts in seconds, default 3. Up to 8: fades out over that
                    time. Longer (drugs): full strength, then fades out over the last 5 s
        2: STRING - (Optional) The buff it belongs to: ends when that buff ends (Heal, death, wearing off...)
*/
params [["_effect","",[""]],["_time",3,[0]],["_buff","",[""]]];
//Still going? Ends as soon as its buff isn't active any more (worn off, cancelled, Heal removes it, death clears them) or the player dies
private _fnc_stop = {!alive player || {!(_buff isEqualTo "") && {(life_buffs findIf {(_x select 0) isEqualTo _buff}) < 0}}};
if (_time <= 0) then {_time = 3;};

//[ppEffect type, priority, start values, normal values]
private _settings = switch (toLower _effect) do {
    case "blur":   {["DynamicBlur", 400, [2.5], [0]]};
    case "chroma": {["ChromAberration", 200, [0.04,0.04,true], [0,0,true]]};
    case "bright": {["ColorCorrections", 1500, [1.4,1.2,0,[0,0,0,0],[1.4,1.4,1.4,1.3],[0.3,0.3,0.3,0]], [1,1,0,[0,0,0,0],[1,1,1,1],[0.3,0.3,0.3,0]]]};
    case "wobble": {["WetDistortion", 300, [1,0.3,0.3,4.1,3.7,2.5,1.85,0.0054,0.0041,0.05,0.0070,1,1,1,1], [0,0,0,4.1,3.7,2.5,1.85,0.0054,0.0041,0.05,0.0070,1,1,1,1]]};
    //Subtle, for the longer after-effects (useAfterEffect)
    case "tint_green":   {["ColorCorrections", 1510, [1,1.05,0,[0.15,0.5,0.1,0.12],[1,1,1,0.85],[0.299,0.587,0.114,0]], [1,1,0,[0,0,0,0],[1,1,1,1],[0.299,0.587,0.114,0]]]};
    case "chroma_light": {["ChromAberration", 210, [0.01,0.01,true], [0,0,true]]};
    case "tint_dull":    {["ColorCorrections", 1520, [0.92,1.05,0,[0.35,0.2,0.1,0.1],[1,1,1,0.5],[0.299,0.587,0.114,0]], [1,1,0,[0,0,0,0],[1,1,1,1],[0.299,0.587,0.114,0]]]};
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

//Short effects (8 s or less): start strong and fade out over the whole time.
//Longer ones (the drugs, e.g. 30 s): ease in over 1 s, stay at full strength, fade out over the last 5 s.
//It ends straight away if its buff stops (or the player dies): _fnc_stop.
private _long = _time > 8;
private _fade = [_time,5] select _long;
private _hold = [0,(_time - 6) max 0] select _long;

_handle ppEffectEnable true;
if (_long) then {
    _handle ppEffectAdjust _endValues;
    _handle ppEffectCommit 0;
    uiSleep 0.05;
    _handle ppEffectAdjust _startValues;
    _handle ppEffectCommit 1;
    private _until = diag_tickTime + 1 + _hold;
    waitUntil {uiSleep 0.25; diag_tickTime >= _until || {call _fnc_stop}};
} else {
    _handle ppEffectAdjust _startValues;
    _handle ppEffectCommit 0;
    uiSleep 0.1;
};
_handle ppEffectAdjust _endValues;
_handle ppEffectCommit ([_fade,0] select (call _fnc_stop));
waitUntil {uiSleep 0.1; ppEffectCommitted _handle || {call _fnc_stop}};
if (call _fnc_stop) then {_handle ppEffectAdjust _endValues; _handle ppEffectCommit 0;};
waitUntil {ppEffectCommitted _handle};
uiSleep 0.1;
_handle ppEffectEnable false;
ppEffectDestroy _handle;

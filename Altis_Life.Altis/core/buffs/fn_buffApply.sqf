/*
    File: fn_buffApply.sqf

    Description:
    Gives THIS player a buff from config\Config_Buffs.hpp, following its
    stacking rules (reuse, group, cancels[], blockedBy[]). Its effects
    (stamina, weapon sway, thirst / hunger speed) last for its duration, then
    wear off. All buffs end on death. Shows an icon to the right of the HUD.

    PARAMETERS:
        0: STRING - Buff class (Config_Buffs.hpp)
        1: NUMBER - (Optional) Duration in seconds instead of the config's

    EXAMPLES:
        ["vitamins"] call life_fnc_buffApply;
        ["steroids",60] call life_fnc_buffApply; //1 minute

    RETURNS:
        BOOL - true if applied (false = blocked; the reason is shown as a hint)
*/
params [["_buff","",[""]],["_duration",-1,[0]]];

private _cfg = missionConfigFile >> "Buffs" >> _buff;
private _reason = [_buff] call life_fnc_buffCanApply;
if !(_reason isEqualTo "") exitWith {hint _reason; false};
if (_duration <= 0) then {_duration = getNumber (_cfg >> "duration");};
if (_duration <= 0) exitWith {false};

//End buffs in the same group, the ones this cancels, and the ones this ends (their cancelledBy[])
private _group = toLower getText (_cfg >> "group");
private _cancels = (getArray (_cfg >> "cancels")) apply {toLower _x};
life_buffs = life_buffs select {
    private _class = _x select 0;
    (_class isEqualTo _buff) || {!(toLower _class in _cancels) && {!(toLower _buff in ((getArray (missionConfigFile >> "Buffs" >> _class >> "cancelledBy")) apply {toLower _x}))} && {_group isEqualTo "" || {!((toLower getText (missionConfigFile >> "Buffs" >> _class >> "group")) isEqualTo _group)}}}
};

//Already active: refresh or extend
private _index = life_buffs findIf {(_x select 0) isEqualTo _buff};
if (_index > -1) then {
    private _entry = life_buffs select _index;
    if ((toLower getText (_cfg >> "reuse")) isEqualTo "extend") then {
        private _end = (_entry select 1) + _duration;
        private _max = getNumber (_cfg >> "maxDuration");
        if (_max > 0) then {_end = _end min (time + _max);};
        _entry set [1,_end];
    } else {
        _entry set [1,time + _duration];
    };
} else {
    life_buffs pushBack [_buff,time + _duration];
};

[] call life_fnc_buffRefresh;

//One loop handles every buff (stamina, wearing off, HUD blinking); it stops when there are none
if (isNil "life_buff_loopHandle" || {scriptDone life_buff_loopHandle}) then {
    life_buff_loopHandle = [] spawn life_fnc_buffLoop;
};
true

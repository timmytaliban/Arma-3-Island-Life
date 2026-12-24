#include "..\..\script_macros.hpp"
/*
    File: fn_plantProgress.sqf

    Description:
    Planting System: a timed action (planting, harvesting, burning) with a green
    bar above the HUD and the kneeling medic animation, like healing (fn_useMedical.sqf).
    Moving (W/A/S/D), being tazed / knocked out / restrained, surrendering, getting
    in a vehicle or dying interrupts it (red message). Spawn it.

    PARAMETERS:
        0: STRING - Bar label (stringtable key)
        1: NUMBER - Seconds
        2: ANY    - Passed to the code
        3: CODE   - Run when it finishes (_this = param 2)
        4: CODE   - (Optional) Run when it's interrupted (_this = param 2)
*/
#define ANIM "AinvPknlMstpSnonWnonDnon_medic_1"
#define RED [1,0.25,0.25,1]
params [["_label","",[""]],["_duration",1,[0]],["_args",[]],["_onDone",{},[{}]],["_onFail",{},[{}]]];
disableSerialization;

life_action_inUse = true;
life_hudBarActive = true; //Stops other HUD messages replacing the bar (life_fnc_hudMessage)
"progressBarHeal" cutRsc ["life_progress_heal","PLAIN"];
private _ui = uiNamespace getVariable ["life_progress_heal",displayNull];
private _bar = _ui displayCtrl 38211;
private _text = _ui displayCtrl 38212;
{(_ui displayCtrl _x) ctrlShow true;} forEach [38211,38213];
_bar ctrlSetTextColor [0.2,0.75,0.25,0.85];
_text ctrlSetTextColor [1,1,1,1];
_label = localize _label;

private _start = diag_tickTime;
private _animNext = 0;
private _interrupted = false;
life_interrupted = false; //Set by the key handler when W/A/S/D is pressed during an action
_duration = _duration max 0.5;

for "_i" from 0 to 1 step 0 do {
    if (!alive player || {life_interrupted} || {life_istazed} || {life_isknocked} || {player getVariable ["restrained",false]}
        || {player getVariable ["playerSurrender",false]} || {!(isNull objectParent player)}) exitWith {_interrupted = true;};

    if (!(animationState player isEqualTo toLower ANIM) && {diag_tickTime >= _animNext}) then {
        _animNext = diag_tickTime + 1;
        [player,ANIM,true] remoteExecCall ["life_fnc_animSync",RCLIENT];
        player switchMove ANIM;
        player playMoveNow ANIM;
    };

    private _pct = ((diag_tickTime - _start) / _duration) min 1;
    _bar progressSetPosition _pct;
    _text ctrlSetText format ["%1 (%2%3)",_label,round (_pct * 100),"%"];
    if (_pct >= 1) exitWith {};
    uiSleep 0.1;
};

life_action_inUse = false;
life_interrupted = false;
life_hudBarActive = false;
"progressBarHeal" cutText ["","PLAIN"];

if (_interrupted) exitWith {
    if (alive player && {!life_istazed} && {!life_isknocked} && {!(player getVariable ["restrained",false])}) then {player playActionNow "stop";};
    if (alive player) then {[localize "STR_Plant_Interrupted",RED] call life_fnc_hudMessage;};
    _args call _onFail;
};

player playActionNow "stop";
_args call _onDone;

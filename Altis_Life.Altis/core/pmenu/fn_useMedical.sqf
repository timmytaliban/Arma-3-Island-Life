#include "..\..\script_macros.hpp"
/*
    File: fn_useMedical.sqf

    Description:
    Uses a healing item (from fn_useItem.sqf). Plays the medic animation with
    a green "Healing" bar above the HUD. Moving (W/A/S/D), being tazed / knocked
    out / restrained, surrendering or getting in a vehicle interrupts it: a red
    "Healing interrupted" message shows and the item is given back. When it
    finishes, a green message shows in the same spot (life_fnc_hudMessage).
    The item is taken when it starts (back if interrupted). The heal is
    applied at the end (nothing happens if the player dies first).
    (Buff items like vitamins / steroids use fn_useBuffItem.sqf instead.)

        "bandage"     5 s  +20% health. Does NOT fix damaged arms / legs.
        "painkillers" 3 s  Fixes damaged arms / legs only (no health).
        "medkit"     12 s  Full health and fixes everything.

    Health in Arma is overall damage (damage player, 0 = healthy, 1 = dead)
    plus separate damage per body part (hit points). They're healed separately
    here, so a bandage never touches arm / leg damage.

    PARAMETERS:
        0: STRING - Item class ("bandage", "painkillers" or "medkit")
*/
#define ANIM_MEDIC "AinvPknlMstpSnonWnonDnon_medic_1"
#define GREEN [0.3,1,0.35,1]
#define RED [1,0.25,0.25,1]
params [["_item","",[""]]];

//[seconds, animations to cycle through]
private _settings = switch (_item) do {
    case "bandage":     {[5,  [ANIM_MEDIC]]};
    case "painkillers": {[3,  [ANIM_MEDIC]]};
    case "medkit":      {[12, [ANIM_MEDIC,"AinvPknlMstpSnonWnonDnon_medic1","AinvPknlMstpSnonWnonDnon_medic2"]]};
    default {[]};
};
if (_settings isEqualTo []) exitWith {};
_settings params ["_duration","_anims"];

if (life_action_inUse) exitWith {hint localize "STR_NOTF_ActionDelay";};
if !(isNull objectParent player) exitWith {hint localize "STR_ISTR_MedNotInVehicle";};
if !([false,_item,1] call life_fnc_handleInv) exitWith {};

life_action_inUse = true;
closeDialog 0;

[_duration,_anims,_item] spawn {
    disableSerialization;
    params ["_duration","_anims","_item"];

    private _label = localize "STR_ISTR_Healing";

    life_hudBarActive = true; //Stops other HUD messages replacing the bar (life_fnc_hudMessage)
    "progressBarHeal" cutRsc ["life_progress_heal","PLAIN"];
    private _ui = uiNamespace getVariable ["life_progress_heal",displayNull];
    private _bar = _ui displayCtrl 38211;
    private _text = _ui displayCtrl 38212;
    {(_ui displayCtrl _x) ctrlShow true;} forEach [38211,38213]; //A message (life_fnc_hudMessage) may have hidden them
    _bar ctrlSetTextColor [0.2,0.75,0.25,0.85]; //Green (a buff item may have recoloured it)
    _text ctrlSetTextColor [1,1,1,1];

    private _start = diag_tickTime;
    private _animIndex = 0;
    private _animSwitch = _start; //When to move on to the next animation (cycled evenly over the time)
    private _animEvery = _duration / (count _anims);
    private _animNext = 0; //Don't restart the animation more than once a second
    private _interrupted = false;
    life_interrupted = false; //Set by the key handler when W/A/S/D is pressed during an action

    for "_i" from 0 to 1 step 0 do {
        private _elapsed = diag_tickTime - _start;
        if (!alive player) exitWith {};

        //Interruptions: moving, tazed / knocked out, restrained, surrendering, getting in a vehicle
        if (life_interrupted || {life_istazed} || {life_isknocked} || {player getVariable ["restrained",false]}
            || {player getVariable ["playerSurrender",false]} || {!(isNull objectParent player)}) exitWith {_interrupted = true;};

        //Animation: switch to the next one when it's time, and keep it playing
        if (diag_tickTime >= _animSwitch) then {
            _animIndex = (floor (_elapsed / _animEvery)) min ((count _anims) - 1);
            _animSwitch = _start + ((_animIndex + 1) * _animEvery);
        };
        private _anim = _anims select _animIndex;
        if (!(animationState player isEqualTo toLower _anim) && {diag_tickTime >= _animNext}) then {
            _animNext = diag_tickTime + 1;
            [player,_anim,true] remoteExecCall ["life_fnc_animSync",RCLIENT];
            player switchMove _anim;
            player playMoveNow _anim;
        };

        private _pct = (_elapsed / _duration) min 1;
        _bar progressSetPosition _pct;
        _text ctrlSetText format ["%1 (%2%3)",_label,round (_pct * 100),"%"];
        if (_pct >= 1) exitWith {};
        uiSleep 0.1;
    };

    life_action_inUse = false;
    life_interrupted = false;
    life_hudBarActive = false;
    if (!alive player) exitWith {"progressBarHeal" cutText ["","PLAIN"];};

    if (_interrupted) exitWith {
        //Not used up: give the item back
        [true,_item,1] call life_fnc_handleInv;
        if (alive player && {!life_istazed} && {!life_isknocked} && {!(player getVariable ["restrained",false])}) then {player playActionNow "stop";};
        [localize "STR_ISTR_HealInterrupted",RED] call life_fnc_hudMessage;
    };

    player playActionNow "stop";

    switch (_item) do {
        case "bandage": {
            //+20% health, but arms / legs keep their damage
            (getAllHitPointsDamage player) params [["_names",[]],["_selections",[]],["_values",[]]];
            private _saved = [];
            {
                private _lower = toLower _x;
                if (("arm" in _lower) || {"hand" in _lower} || {"leg" in _lower}) then {_saved pushBack [_x,_values select _forEachIndex];};
            } forEach _names;

            //Other body parts heal by 20% too (so a bandage still helps e.g. a chest wound)
            private _others = [];
            {
                private _lower = toLower _x;
                if !(("arm" in _lower) || {"hand" in _lower} || {"leg" in _lower}) then {_others pushBack [_x,((_values select _forEachIndex) - 0.2) max 0];};
            } forEach _names;

            player setDamage (((damage player) - 0.2) max 0); //setDamage also resets every body part...
            {player setHitPointDamage _x;} forEach (_others + _saved); //...so put them back afterwards
            [localize "STR_ISTR_BandageUsed",GREEN] call life_fnc_hudMessage;
        };

        case "painkillers": {
            //Arms / legs only; overall health stays the same
            {
                private _lower = toLower _x;
                if (("arm" in _lower) || {"hand" in _lower} || {"leg" in _lower}) then {player setHitPointDamage [_x,0];};
            } forEach ((getAllHitPointsDamage player) param [0,[]]);
            [localize "STR_ISTR_PainkillersUsed",GREEN] call life_fnc_hudMessage;
        };

        case "medkit": {
            player setDamage 0; //Full health, every body part
            [localize "STR_ISTR_MedkitUsed",GREEN] call life_fnc_hudMessage;
        };
    };

    [] call life_fnc_hudUpdate;
};

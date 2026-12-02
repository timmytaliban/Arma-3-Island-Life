#include "..\..\script_macros.hpp"
/*
    File: fn_useBuffItem.sqf

    Description:
    Uses an item that gives a buff (vitamins, steroids, drugs, ...), from
    fn_useItem.sqf. Any virtual item with buff = "..." in Config_vItems.hpp
    comes here. How it's used is set per buff in config\Config_Buffs.hpp:

        useTime        Seconds the progress bar takes
        useAnims[]     Animations, cycled evenly over the time ({} = none)
        useLabel       Bar text, %1 = the item's name ("Taking %1")
        barColour[]    Bar colour RGBA
        useEffect      Small screen effect when it kicks in: "", "blur", "chroma", "bright", "wobble"
        useEffectTime  Seconds the effect lasts
        useAfterEffect (Optional) A longer, subtle effect at the same time: "tint_green", "chroma_light", "tint_dull"
        useAfterEffectTime  Seconds it lasts. Both end early if the buff ends (Heal, death, wearing off, cancelled)
        useSmoke[]     (Optional) Smoke coming off them for useSmokeTime seconds, colour RGBA (fn_drugSmoke.sqf)

    Moving (W/A/S/D), being tazed / knocked out / restrained, surrendering or
    getting in a vehicle interrupts it: a red message shows and the item is
    given back. When it finishes, the buff starts (life_fnc_buffApply), the
    effect plays and a green message shows above the HUD.

    PARAMETERS:
        0: STRING - Item class
*/
#define GREEN [0.3,1,0.35,1]
#define RED [1,0.25,0.25,1]
params [["_item","",[""]]];

private _buff = M_CONFIG(getText,"VirtualItems",_item,"buff");
private _cfg = missionConfigFile >> "Buffs" >> _buff;
if (_buff isEqualTo "" || {!isClass _cfg}) exitWith {hint localize "STR_ISTR_NotUsable";};

if (life_action_inUse) exitWith {hint localize "STR_NOTF_ActionDelay";};
if !(isNull objectParent player) exitWith {hint localize "STR_ISTR_MedNotInVehicle";};

//Not allowed right now (Config_Buffs.hpp blockedBy / reuse): don't use up the item
private _reason = [_buff] call life_fnc_buffCanApply;
if !(_reason isEqualTo "") exitWith {hint _reason;};

if !([false,_item,1] call life_fnc_handleInv) exitWith {};

life_action_inUse = true;
closeDialog 0;

[_item,_buff,_cfg] spawn {
    disableSerialization;
    params ["_item","_buff","_cfg"];

    //Settings (with defaults if left out)
    private _duration = [3,getNumber (_cfg >> "useTime")] select (isNumber (_cfg >> "useTime"));
    _duration = _duration max 0.1;
    private _anims = [["AinvPknlMstpSnonWnonDnon_medic_1"],getArray (_cfg >> "useAnims")] select (isArray (_cfg >> "useAnims"));
    private _labelKey = [getText (_cfg >> "useLabel"),"STR_ISTR_TakingItem"] select ((getText (_cfg >> "useLabel")) isEqualTo "");
    private _barColour = getArray (_cfg >> "barColour");
    if !(count _barColour isEqualTo 4) then {_barColour = [0.2,0.75,0.25,0.85];};

    private _itemName = localize M_CONFIG(getText,"VirtualItems",_item,"displayName");
    private _label = format [[_labelKey,localize _labelKey] select (isLocalized _labelKey),_itemName];

    //Progress bar (same spot as the healing bar, own colour / text)
    life_hudBarActive = true; //Stops other HUD messages replacing the bar (life_fnc_hudMessage)
    "progressBarHeal" cutRsc ["life_progress_heal","PLAIN"];
    private _ui = uiNamespace getVariable ["life_progress_heal",displayNull];
    private _bar = _ui displayCtrl 38211;
    private _text = _ui displayCtrl 38212;
    {(_ui displayCtrl _x) ctrlShow true;} forEach [38211,38213]; //A message may have hidden them
    _bar ctrlSetTextColor _barColour; //Progress bar colour
    _text ctrlSetTextColor [1,1,1,1];

    private _start = diag_tickTime;
    private _animIndex = 0;
    private _animSwitch = _start;
    private _animEvery = _duration / ((count _anims) max 1);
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
        if !(_anims isEqualTo []) then {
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

    private _stopAnim = !(_anims isEqualTo []) && {!life_istazed} && {!life_isknocked} && {!(player getVariable ["restrained",false])};

    if (_interrupted) exitWith {
        [true,_item,1] call life_fnc_handleInv; //Not used up: give it back
        if (_stopAnim) then {player playActionNow "stop";};
        [localize "STR_ISTR_UseInterrupted",RED] call life_fnc_hudMessage;
    };

    if (_stopAnim) then {player playActionNow "stop";};

    if ([_buff] call life_fnc_buffApply) then {
        //Visual effects, both end when the buff does: the main one, and a longer subtle one (useAfterEffect)
        [getText (_cfg >> "useEffect"),getNumber (_cfg >> "useEffectTime"),_buff] spawn life_fnc_buffUseEffect;
        //Smoke coming off them for a few seconds, seen by everyone (fn_drugSmoke.sqf)
        if (count (getArray (_cfg >> "useSmoke")) isEqualTo 4) then {
            [player,getArray (_cfg >> "useSmoke"),[5,getNumber (_cfg >> "useSmokeTime")] select (isNumber (_cfg >> "useSmokeTime"))] remoteExecCall ["life_fnc_drugSmoke",RCLIENT];
        };
        if !((getText (_cfg >> "useAfterEffect")) isEqualTo "") then {
            [getText (_cfg >> "useAfterEffect"),getNumber (_cfg >> "useAfterEffectTime"),_buff] spawn life_fnc_buffUseEffect;
        };

        private _name = getText (_cfg >> "displayName");
        if (isLocalized _name) then {_name = localize _name;};
        private _ends = (life_buffs select (life_buffs findIf {(_x select 0) isEqualTo _buff})) select 1;
        [format [localize "STR_Buff_Applied",_name,ceil (((_ends - time) max 0) / 60)],GREEN] call life_fnc_hudMessage;
    } else {
        [true,_item,1] call life_fnc_handleInv; //Blocked after all (e.g. another buff started meanwhile): give it back
    };

    [] call life_fnc_hudUpdate;
};

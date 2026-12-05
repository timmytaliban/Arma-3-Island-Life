#include "..\..\script_macros.hpp"
/*
    File: fn_ziptieAction.sqf

    Description:
    Civilian restraint actions (civilian interaction menu, fn_civInteractionMenu.sqf).
    Zipties work like police restraints (fn_restrain.sqf runs on the target);
    the target also gets "ziptied" so fn_restrain.sqf knows they're zipties.

    PARAMETERS:
        0: STRING - "restrain"   Ziptie the target (uses 1 Ziptie)
                    "unrestrain" Free the target, from zipties OR police restraints
                    "liedown"    Restrained target: lie down / stand up (Acts_ExecutionVictim_Loop)
                    "disarm"     Restrained target: take their primary, handgun and launcher, radio and GPS
                    "putincar"   Restrained target: into the passenger seat of the nearest car, helicopter or boat
                    "pullout"    Restrained players out of the vehicle (1)
        1: OBJECT - The target player (the vehicle for "pullout")
*/
params [["_mode","",[""]],["_unit",objNull,[objNull]]];

if (isNull _unit) exitWith {};
if (!alive player || {player getVariable ["restrained",false]} || {life_istazed} || {life_isknocked}) exitWith {};

//Vehicle: pull the restrained players out
if (_mode isEqualTo "pullout") exitWith {
    if (player distance _unit > 10) exitWith {};
    private _crew = (crew _unit) select {_x getVariable ["restrained",false]};
    if (_crew isEqualTo []) exitWith {hint localize "STR_Ziptie_NoneInVeh";};
    {
        _x setVariable ["transporting",false,true];
        _x setVariable ["Escorting",false,true];
        [_x] remoteExecCall ["life_fnc_pulloutVeh",_x];
    } forEach _crew;
};

if (!isPlayer _unit || {!alive _unit} || {_unit isEqualTo player}) exitWith {};
//Close enough? (an escorted player is attached, so they're always close)
if (player distance _unit > 4) exitWith {hint localize "STR_Ziptie_TooFar";};
private _name = _unit getVariable ["realname",name _unit];
private _restrained = _unit getVariable ["restrained",false];

switch (_mode) do {
    case "restrain": {
        if (_restrained) exitWith {hint format [localize "STR_Ziptie_Already",_name];};
        if !(isNull objectParent _unit) exitWith {};
        if (speed _unit > 1) exitWith {hint format [localize "STR_Ziptie_Moving",_name];};
        if ((ITEM_VALUE("ziptie")) < 1) exitWith {hint localize "STR_Ziptie_NoZiptie";};
        if !([false,"ziptie",1] call life_fnc_handleInv) exitWith {};

        _unit setVariable ["playerSurrender",false,true];
        _unit setVariable ["ziptied",true,true];
        _unit setVariable ["restrainedDown",false,true];
        _unit setVariable ["restrained",true,true];
        [player,true] remoteExec ["life_fnc_restrain",_unit];
        hint format [localize "STR_Ziptie_Done",_name];
    };

    case "unrestrain": {
        if (!_restrained) exitWith {};
        if (player getVariable ["escortingPlayer",objNull] isEqualTo _unit) then {[] call life_fnc_stopEscorting;};
        _unit setVariable ["restrained",false,true];
        _unit setVariable ["Escorting",false,true];
        _unit setVariable ["transporting",false,true];
        _unit setVariable ["ziptied",false,true];
        _unit setVariable ["restrainedDown",false,true];
        detach _unit;
        hint format [localize "STR_Ziptie_Freed",_name];
    };

    case "liedown": {
        if (!_restrained) exitWith {};
        if (_unit getVariable ["Escorting",false]) exitWith {hint localize "STR_Ziptie_StopEscortFirst";};
        if !(isNull objectParent _unit) exitWith {};
        _unit setVariable ["restrainedDown",!(_unit getVariable ["restrainedDown",false]),true];
    };

    case "disarm": {
        if (!_restrained) exitWith {};
        [player] remoteExecCall ["life_fnc_ziptieDisarmed",_unit];
        hint format [localize "STR_Ziptie_Disarmed",_name];
    };

    case "putincar": {
        if (!_restrained) exitWith {};
        _unit setVariable ["restrainedDown",false,true];
        [_unit] call life_fnc_putInCar;
    };
};

#include "..\..\script_macros.hpp"
/*
    File: fn_escortAction.sqf
    Author: Bryan "Tonic" Boardwine

    Description: Attaches the desired person(_unit) to the player(player) and "escorts them".
*/
private ["_unit"];
_unit = [_this,0,objNull,[objNull]] call BIS_fnc_param;

if (!isNull(player getVariable ["escortingPlayer",objNull])) exitWith {};
if (isNil "_unit" || isNull _unit || !isPlayer _unit) exitWith {};
if (playerSide isEqualTo west && {!(side _unit in [civilian,independent])}) exitWith {}; //Police: civilians and medics
if (!(playerSide isEqualTo west) && {!(_unit getVariable ["restrained",false])}) exitWith {}; //Civilians (zipties): only restrained players
if (player distance _unit > 3) exitWith {};

_unit attachTo [player,[0.1,1.1,0]];
player setVariable ["escortingPlayer",_unit];
player setVariable ["isEscorting",true];
_unit setVariable ["transporting",false,true];
_unit setVariable ["restrainedDown",false,true]; //Back on their feet (Lie Down, fn_ziptieAction.sqf)
_unit setVariable ["Escorting",true,true];
player reveal _unit;

[_unit] spawn {
    _unit = _this select 0;
    waitUntil {(!(_unit getVariable ["Escorting",false]))};
    player setVariable ["escortingPlayer",nil];
    player setVariable ["isEscorting",false];
};
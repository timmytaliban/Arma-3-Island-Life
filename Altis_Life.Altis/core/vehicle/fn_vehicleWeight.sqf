/*
    File: fn_vehicleWeight.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Calculates Vehicle Weight.
*/
private ["_vehicle","_weight","_used"];
_vehicle = [_this,0,objNull,[objNull]] call BIS_fnc_param;
if (isNull _vehicle) exitWith {};

_weight = -1;
_used = (_vehicle getVariable "Trunk") select 1;
_weight = if ((_vehicle getVariable ["life_placeable",[]]) isEqualTo []) then {
    [(typeOf _vehicle)] call life_fnc_vehicleWeightCfg
} else {
    //House Placeables: their own storage (Config_Placeables.hpp storage; 0 = none)
    private _space = getNumber (missionConfigFile >> "Placeables" >> "Objects" >> ((_vehicle getVariable "life_placeable") select 1) >> "storage");
    [_space,-1] select (_space <= 0)
};

if (isNil "_used") then {_used = 0};
//Workbenches (crafting placeables): their Tools / Ingredients take up storage space too (Config_Crafting.hpp)
private _slots = _vehicle getVariable ["life_craft_slots",[]];
if !(_slots isEqualTo []) then {_used = _used + ([_slots param [0,[]]] call life_fnc_craftWeight) + ([_slots param [1,[]]] call life_fnc_craftWeight);};
[_weight,_used];

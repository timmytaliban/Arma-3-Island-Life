#include "..\..\script_macros.hpp"
/*
    File: fn_plantSeed.sqf

    Description:
    Planting System: plants a seed (Y menu > Use, from fn_useItem.sqf) one metre in
    front of the player. Checks the spot (fn_plantCanPlace.sqf), plays the planting
    bar (plantTime), then the seed is used up and the server plants it
    (TON_fnc_plantPlace). If the server refuses, the seed is given back (fn_plantResult.sqf).
    The seed isn't used up if the spot is no good.

    PARAMETERS:
        0: STRING - The seed (virtual item)

    RETURNS:
        BOOL - true if the item is a seed (whether or not it was planted)
*/
params [["_seed","",[""]]];
private _cfg = missionConfigFile >> "Planting";
private _plant = ("true" configClasses (_cfg >> "Plants")) findIf {getText (_x >> "seed") isEqualTo _seed};
if (_plant isEqualTo -1) exitWith {false};
private _type = configName (("true" configClasses (_cfg >> "Plants")) select _plant);

//Planting switched off (Config_Master.hpp enable_planting): the seed does nothing
if !((getNumber (missionConfigFile >> "Life_Settings" >> "enable_planting")) isEqualTo 1) exitWith {hint localize "STR_Plant_Disabled"; true};

closeDialog 0;
if (life_action_inUse || {life_plant_pending}) exitWith {hint localize "STR_NOTF_ActionDelay"; true};
if !(isNull objectParent player) exitWith {hint localize "STR_Plant_InVehicle"; true};
if (player getVariable ["restrained",false] || {life_istazed} || {life_isknocked}) exitWith {true};
if (ITEM_VALUE(_seed) < 1) exitWith {true};

//Standing on something (a roof, a floor, a rock...): not on the ground
if (((getPosATL player) select 2) > 0.5) exitWith {hint localize "STR_Plant_InBuilding"; true};

private _pos = player modelToWorld [0,1,0];
_pos set [2,0];
private _why = [_pos] call life_fnc_plantCanPlace;
if !(_why isEqualTo []) exitWith {hint format [localize (_why select 0),_why select 1]; true};

[
    "STR_Plant_Planting",
    getNumber (_cfg >> "plantTime"),
    [_seed,_type,_pos],
    {
        params ["_seed","_type","_pos"];
        if (life_plant_pending) exitWith {};
        //Check again: someone may have planted there meanwhile
        private _why = [_pos] call life_fnc_plantCanPlace;
        if !(_why isEqualTo []) exitWith {hint format [localize (_why select 0),_why select 1];};
        if !([false,_seed,1] call life_fnc_handleInv) exitWith {};
        life_plant_pending = true;
        [player,_type,_pos] remoteExecCall ["TON_fnc_plantPlace",RSERV];
        [] spawn {uiSleep 10; life_plant_pending = false;}; //In case the server never answers
    }
] spawn life_fnc_plantProgress;
true

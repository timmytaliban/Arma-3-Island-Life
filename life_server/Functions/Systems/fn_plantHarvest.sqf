/*
    File: fn_plantHarvest.sqf

    Description:
    Planting System: a civilian harvests a grown plant (client: core\planting\fn_plantMenu.sqf,
    after the harvest bar). Checks the plant is still there, grown and close by, rolls
    each harvestItems amount (random between the lowest and highest) and a
    seedReturnChance for the seed back (mission Config_Planting.hpp). If it all fits in
    the player's free inventory weight the plant is removed and the player's game adds
    the items (life_fnc_plantResult); if not, nothing happens to the plant.

    PARAMETERS:
        0: OBJECT - The player
        1: OBJECT - The plant
        2: NUMBER - The player's free inventory weight
*/
params [["_unit",objNull,[objNull]],["_plant",objNull,[objNull]],["_freeWeight",0,[0]]];

if (isNull _unit || {!isPlayer _unit} || {!alive _unit}) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _unit))}) exitWith {};
private _owner = owner _unit;
private _fnc_fail = {
    params ["_key"];
    ["harvest",false,_key,"",[]] remoteExecCall ["life_fnc_plantResult",_owner];
};

if (isNull _plant || {(_plant getVariable ["life_plant",[]]) isEqualTo []}) exitWith {["STR_Plant_Gone"] call _fnc_fail;};
if !(side _unit isEqualTo civilian) exitWith {};
private _cfg = missionConfigFile >> "Planting";
if ((_unit distance2D _plant) > ((getNumber (_cfg >> "useDistance")) + 3)) exitWith {["STR_Plant_TooFar"] call _fnc_fail;};

(_plant getVariable "life_plant") params ["_type","_uid","_name","_planted"];
private _plantCfg = _cfg >> "Plants" >> _type;
if !(isClass _plantCfg) exitWith {["STR_Plant_Gone"] call _fnc_fail;};
private _age = serverTime - _planted;
if (_age < getNumber (_plantCfg >> "growTime")) exitWith {["STR_Plant_NotReady"] call _fnc_fail;};
if (_age >= getNumber (_plantCfg >> "rotTime")) exitWith {deleteVehicle _plant; ["STR_Plant_Gone"] call _fnc_fail;};

//Roll the harvest
private _items = [];
{
    _x params [["_item","",[""]],["_min",0,[0]],["_max",0,[0]]];
    if (_max < _min) then {_max = _min;};
    private _amount = _min + floor (random ((_max - _min) + 1));
    if (_amount > 0) then {_items pushBack [_item,_amount];};
} forEach getArray (_plantCfg >> "harvestItems");
if ((random 1) < getNumber (_cfg >> "seedReturnChance")) then {_items pushBack [getText (_plantCfg >> "seed"),1];};

//It must all fit in the player's inventory, or the plant is left alone
private _weight = 0;
{_weight = _weight + ((getNumber (missionConfigFile >> "VirtualItems" >> (_x select 0) >> "weight")) * (_x select 1));} forEach _items;
if (_weight > _freeWeight) exitWith {["STR_Plant_NoSpace"] call _fnc_fail;};

//Remove it, so nobody else can harvest it too
_plant setVariable ["life_plant",[],true];
private _grid = mapGridPosition _plant;
deleteVehicle _plant;
life_plants = (missionNamespace getVariable ["life_plants",[]]) select {!isNull _x};

["harvest",true,"STR_Plant_Harvested","",[_items,_type]] remoteExecCall ["life_fnc_plantResult",_owner];
diag_log format ["[PLANTING] %1 (%2) harvested %3's %4 at %5: %6",_unit getVariable ["realname",name _unit],getPlayerUID _unit,_name,_type,_grid,_items];

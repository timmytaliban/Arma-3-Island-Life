/*
    File: fn_plantPlace.sqf

    Description:
    Planting System: plants a seed for a player (client: core\planting\fn_plantSeed.sqf,
    which has already used up the seed). The spot is checked again here
    (life_fnc_plantCanPlace: water, buildings, roads, exclusion zones, other plants,
    the player's limit; mission Config_Planting.hpp). If it's refused, the player's
    game gives the seed back (life_fnc_plantResult).
    The plant can't be damaged and has no simulation (vehicles can't run it over). It
    starts under the ground and fn_plantLoop.sqf raises it as it grows, then removes it
    once it rots. Each plant has "life_plant" = [type, planter UID, planter name, planted at (serverTime)].
    Plants are kept in life_plants (server only).

    PARAMETERS:
        0: OBJECT - The player
        1: STRING - Plant type (class in Planting >> Plants)
        2: ARRAY  - Position (ATL)
*/
params [
    ["_unit",objNull,[objNull]],
    ["_type","",[""]],
    ["_pos",[],[[]],[2,3]]
];

if (isNull _unit || {!isPlayer _unit} || {!alive _unit}) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _unit))}) exitWith {};
private _owner = owner _unit;
private _cfg = missionConfigFile >> "Planting";
private _plantCfg = _cfg >> "Plants" >> _type;
if (_type isEqualTo "" || {!isClass _plantCfg}) exitWith {};
private _seed = getText (_plantCfg >> "seed");
private _fnc_fail = {
    params ["_key",["_arg",""]];
    ["place",false,_key,_arg,_seed] remoteExecCall ["life_fnc_plantResult",_owner];
};

if !((getNumber (missionConfigFile >> "Life_Settings" >> "enable_planting")) isEqualTo 1) exitWith {["STR_Plant_Disabled"] call _fnc_fail;};

private _class = getText (_plantCfg >> "className");
if !(isClass (configFile >> "CfgVehicles" >> _class)) exitWith {
    diag_log format ["[PLANTING] Plant ""%1"": className ""%2"" doesn't exist (Config_Planting.hpp)",_type,_class];
    ["STR_Plant_InZone"] call _fnc_fail;
};

_pos = [_pos select 0,_pos select 1,0];
if ((_unit distance2D _pos) > 4) exitWith {["STR_Plant_TooFar"] call _fnc_fail;};

//The spot, and the player's limit
private _uid = getPlayerUID _unit;
private _why = [_pos,_uid] call life_fnc_plantCanPlace;
if !(_why isEqualTo []) exitWith {_why call _fnc_fail;};

//Plant it, for everyone
private _depth = getNumber (_cfg >> "growDepth") max 0;
private _obj = createVehicle [_class,[0,0,0],[],0,"CAN_COLLIDE"];
_obj setDir (random 360);
_obj setPosATL [_pos select 0,_pos select 1,(getNumber (_plantCfg >> "heightOffset")) - _depth]; //heightOffset: per-plant model fix
_obj allowDamage false;
_obj enableSimulationGlobal false;
private _ownerName = _unit getVariable ["realname",name _unit];
_obj setVariable ["life_plant",[_type,_uid,_ownerName,serverTime],true];

if (isNil "life_plants") then {life_plants = [];};
life_plants = life_plants select {!isNull _x};
life_plants pushBack _obj;
if (isNil "life_plant_loop") then {life_plant_loop = [] spawn TON_fnc_plantLoop;};

private _name = getText (_plantCfg >> "displayName");
if (isLocalized _name) then {_name = localize _name;};
["place",true,"STR_Plant_Planted",_name] remoteExecCall ["life_fnc_plantResult",_owner];
diag_log format ["[PLANTING] %1 (%2) planted %3 at %4",_ownerName,_uid,_type,mapGridPosition _obj];

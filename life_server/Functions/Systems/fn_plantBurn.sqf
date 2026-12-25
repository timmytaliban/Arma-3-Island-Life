/*
    File: fn_plantBurn.sqf

    Description:
    Planting System: burns a plant (client: core\planting\fn_plantMenu.sqf, after the
    burn bar). Civilians can burn any plant. Police can only burn illegal ones: the
    officer gets copRewardShare of the harvest's value in the bank, and the planter is
    set wanted for the plant's wantedCharge (mission Config_Planting.hpp).
    Harvest value = for each harvestItems: average amount x sellPrice (or, if it can't
    be sold, the sellPrice of its processedItem; Config_vItems.hpp).
    The plant catches fire and smokes (life_fnc_plantBurnFx, on every player's game). It
    stays where it is until the smoke has cleared (BURN_SECONDS + SMOKE_SECONDS), then it's deleted.

    PARAMETERS:
        0: OBJECT - The player
        1: OBJECT - The plant
*/
//How long the fire burns
#define BURN_SECONDS 30
//How long the smoke lingers after the fire is out
#define SMOKE_SECONDS 10
params [["_unit",objNull,[objNull]],["_plant",objNull,[objNull]]];

if (isNull _unit || {!isPlayer _unit} || {!alive _unit}) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _unit))}) exitWith {};
private _owner = owner _unit;
private _fnc_fail = {
    params ["_key"];
    ["burn",false,_key,"",0] remoteExecCall ["life_fnc_plantResult",_owner];
};

if (isNull _plant || {(_plant getVariable ["life_plant",[]]) isEqualTo []}) exitWith {["STR_Plant_Gone"] call _fnc_fail;};
private _side = side _unit;
if !(_side in [civilian,west]) exitWith {};
private _cfg = missionConfigFile >> "Planting";
if ((_unit distance2D _plant) > ((getNumber (_cfg >> "useDistance")) + 3)) exitWith {["STR_Plant_TooFar"] call _fnc_fail;};

(_plant getVariable "life_plant") params ["_type","_uid","_name","_planted"];
private _plantCfg = _cfg >> "Plants" >> _type;
if !(isClass _plantCfg) exitWith {["STR_Plant_Gone"] call _fnc_fail;};
private _illegal = (getNumber (_plantCfg >> "illegal")) isEqualTo 1;
if (_side isEqualTo west && {!_illegal}) exitWith {};

//It's no longer a plant (can't be burned / harvested twice, no menu), and the grow / rot loop leaves it alone
_plant setVariable ["life_plant",[],true];
private _pos = getPosATL _plant;
_pos set [2,0];
private _grid = mapGridPosition _plant;
life_plants = (missionNamespace getVariable ["life_plants",[]]) select {!isNull _x && {!(_x isEqualTo _plant)}};

//Fire and smoke for everyone (life_fnc_plantBurnFx); the plant stays until the smoke has cleared, then it's deleted
[_pos,BURN_SECONDS,SMOKE_SECONDS] remoteExecCall ["life_fnc_plantBurnFx",0];
[_plant] spawn {
    params ["_plant"];
    uiSleep (BURN_SECONDS + SMOKE_SECONDS);
    deleteVehicle _plant;
};

private _who = _unit getVariable ["realname",name _unit];
if (_side isEqualTo civilian) exitWith {
    ["burn",true,"STR_Plant_Burned","",0] remoteExecCall ["life_fnc_plantResult",_owner];
    diag_log format ["[PLANTING] %1 (%2) burned %3's %4 at %5",_who,getPlayerUID _unit,_name,_type,_grid];
};

//Police: reward = share of the harvest's value
private _value = 0;
{
    _x params [["_item","",[""]],["_min",0,[0]],["_max",0,[0]]];
    private _itemCfg = missionConfigFile >> "VirtualItems" >> _item;
    private _price = getNumber (_itemCfg >> "sellPrice");
    if (_price <= 0) then {
        private _processed = getText (_itemCfg >> "processedItem");
        if !(_processed isEqualTo "") then {_price = getNumber (missionConfigFile >> "VirtualItems" >> _processed >> "sellPrice");};
    };
    _value = _value + (((_min + (_max max _min)) / 2) * (_price max 0));
} forEach getArray (_plantCfg >> "harvestItems");
private _reward = round (_value * getNumber (_cfg >> "copRewardShare"));

["burn",true,["STR_Plant_Burned","STR_Plant_BurnedReward"] select (_reward > 0),"",_reward] remoteExecCall ["life_fnc_plantResult",_owner];

//The planter is wanted
private _charge = getText (_plantCfg >> "wantedCharge");
if (!(_charge isEqualTo "") && {!(_uid isEqualTo "")}) then {
    if (life_HC_isActive) then {
        [_uid,_name,_charge] remoteExecCall ["HC_fnc_wantedAdd",HC_Life];
    } else {
        [_uid,_name,_charge] spawn life_fnc_wantedAdd;
    };
};
diag_log format ["[PLANTING] Officer %1 (%2) burned %3's (%4) %5 at %6: reward $%7, charge %8",_who,getPlayerUID _unit,_name,_uid,_type,_grid,_reward,_charge];
private _plantName = getText (_plantCfg >> "displayName");
if (isLocalized _plantName) then {_plantName = localize _plantName;};
if (_plantName isEqualTo "") then {_plantName = _type;};
[_unit,"burn",format ["%1 (%2)",_name,_uid],format ["%1, $%2",_plantName,[_reward] call life_fnc_numberText]] call TON_fnc_policeLogWrite;

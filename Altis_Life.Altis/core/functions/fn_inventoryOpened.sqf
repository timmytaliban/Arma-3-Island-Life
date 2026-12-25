#include "..\..\script_macros.hpp"
/*
    File: fn_inventoryOpened.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    For the mean time it blocks the player from opening another persons backpack
*/
params [
    ["_unit", objNull, [objNull]],
    ["_container", objNull, [objNull]],
    ["_secContainer", objNull, [objNull]]
];

scopeName "main";
private _list = ["LandVehicle", "Ship", "Air"];

//Evidence Vault (Config_Evidence.hpp): police put things in with Evidence Bags, but can't take anything out
if (playerSide isEqualTo west && {!isNil "evidencebox"} && {evidencebox in [_container, _secContainer]}) exitWith {
    hint localize "STR_Evi_VaultPolice";
    true
};

{
    if (isNull _x) then {false breakOut "main"};

    private _containerType = typeOf _x;

    if (FETCH_CONFIG2(getNumber, "CfgVehicles", _containerType, "isBackpack") isEqualTo 1) exitWith {
        hint localize "STR_MISC_Backpack";
        true breakOut "main";
    };

    //House Placeables without gear storage (Config_Placeables.hpp gearStorage = 0): no gear inventory (it wouldn't be saved)
    private _placeable = _x getVariable ["life_placeable",[]];
    if (!(_placeable isEqualTo []) && {!((getNumber (missionConfigFile >> "Placeables" >> "Objects" >> (_placeable select 1) >> "gearStorage")) isEqualTo 1)}) exitWith {
        hint localize "STR_Place_NoGear";
        true breakOut "main";
    };

    //Storage boxes and House Placeables with gear storage: like a house's boxes, not while the house is locked (unless you have its keys)
    if (_containerType in ["Box_IND_Grenades_F", "B_supplyCrate_F"] || {!(_placeable isEqualTo [])}) exitWith {
        private _house = nearestObject [player, "House"];
        if (!(_house in life_vehicles) && {_house getVariable ["locked",true]}) exitWith {
            hint localize "STR_House_ContainerDeny";
            true breakOut "main";
        };
    };

    if (KINDOF_ARRAY(_x, _list)) exitWith {
        if (!(_x in life_vehicles) && {locked _x isEqualTo 2}) exitWith {
            hint localize "STR_MISC_VehInventory";
            true breakOut "main";
        };
    };

    //Allow alive players who've been knocked out to be looted, just not the dead ones
    if (_x isKindOf "CAManBase" && {!alive _x}) exitWith {
        hint localize "STR_NOTF_NoLootingPerson";
        true breakOut "main";
    };
} count [_container, _secContainer];

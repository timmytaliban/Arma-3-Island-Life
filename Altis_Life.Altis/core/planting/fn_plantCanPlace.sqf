/*
    File: fn_plantCanPlace.sqf

    Description:
    Planting System: can a seed be planted at this spot? (Config_Planting.hpp)
    Used by the player's game before planting (fn_plantSeed.sqf) and again by the
    server (life_server fn_plantPlace.sqf).
    Checks: water, inside a building, on / next to a road, exclusion zones, another
    plant too close, too many plants nearby, and (server only) the player's limit.

    PARAMETERS:
        0: ARRAY  - The spot (ATL; the height is ignored)
        1: STRING - (Optional) The planter's UID, for the limit (server only)

    RETURNS:
        ARRAY - [] = OK, or [stringtable key, text for %1] for why not
*/
params [["_pos",[],[[]]],["_uid","",[""]]];
if (count _pos < 2) exitWith {["STR_Plant_InZone",""]};
private _cfg = missionConfigFile >> "Planting";
_pos = [_pos select 0,_pos select 1,0];

//Water
if (surfaceIsWater _pos) exitWith {["STR_Plant_InWater",""]};

//Inside a building: anything with a roof above the spot
private _from = AGLToASL _pos vectorAdd [0,0,0.3];
private _roof = (lineIntersectsSurfaces [_from,_from vectorAdd [0,0,30],objNull,objNull,true,-1,"GEOM","NONE"]) findIf {
    private _obj = _x select 2;
    !isNull _obj && {_obj isKindOf "Building"}
};
if (_roof > -1) exitWith {["STR_Plant_InBuilding",""]};

//Road: the spot and points around it, roadBuffer away
private _buffer = getNumber (_cfg >> "roadBuffer");
private _onRoad = isOnRoad _pos || {[[0,1],[1,0],[0,-1],[-1,0],[0.7,0.7],[0.7,-0.7],[-0.7,0.7],[-0.7,-0.7]] findIf {
    isOnRoad (_pos vectorAdd [(_x select 0) * _buffer,(_x select 1) * _buffer,0])
} > -1};
if (_onRoad) exitWith {["STR_Plant_OnRoad",""]};

//Zones (Config_Master.hpp): {marker, radius}; a marker that doesn't exist is ignored
private _fnc_inZones = {
    params ["_zones"];
    (_zones findIf {
        _x params [["_marker","",[""]],["_radius",0,[0]]];
        !(getMarkerType _marker isEqualTo "") && {((getMarkerPos _marker) distance2D _pos) < _radius}
    }) > -1
};
//Planting zones: only inside one, unless plant_anywhere
if (!((getNumber (missionConfigFile >> "Life_Settings" >> "plant_anywhere")) isEqualTo 1)
    && {!([getArray (missionConfigFile >> "Life_Settings" >> "planting_zones")] call _fnc_inZones)}) exitWith {["STR_Plant_NotInZone",""]};
//Exclusion zones
if ([getArray (missionConfigFile >> "Life_Settings" >> "planting_exclusionZones")] call _fnc_inZones) exitWith {["STR_Plant_InZone",""]};

//Other plants: not overlapping, and not too many nearby
private _classes = ("true" configClasses (_cfg >> "Plants")) apply {getText (_x >> "className")};
private _radius = getNumber (_cfg >> "nearbyRadius");
private _plants = (nearestObjects [_pos,_classes,_radius + 2]) select {
    !isNil {_x getVariable "life_plant"} && {(_x distance2D _pos) < _radius}
};
if (_plants findIf {(_x distance2D _pos) < getNumber (_cfg >> "minSpacing")} > -1) exitWith {["STR_Plant_TooClose",""]};
if ((count _plants) >= getNumber (_cfg >> "maxNearby")) exitWith {["STR_Plant_TooMany",""]};

//The player's limit (the server keeps the list)
private _result = [];
if (isServer && {!(_uid isEqualTo "")}) then {
    private _max = getNumber (_cfg >> "maxPerPlayer");
    private _mine = {!isNull _x && {((_x getVariable ["life_plant",[]]) param [1,""]) isEqualTo _uid}} count (missionNamespace getVariable ["life_plants",[]]);
    if (_mine >= _max) then {_result = ["STR_Plant_Limit",str _max];};
};
_result

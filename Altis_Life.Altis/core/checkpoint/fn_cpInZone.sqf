/*
    File: fn_cpInZone.sqf

    Description:
    Checkpoint Builder: is a position inside a building exclusion zone
    (Config_Checkpoints.hpp exclusionZones[]: {marker, radius})? Markers that
    don't exist in the mission are ignored. The server checks the same.

    PARAMETERS:
        0: ARRAY - Position (ASL or AGL: only x / y are used)

    RETURNS:
        STRING - The zone's marker, or "" if it's not in one
*/
params [["_pos",[0,0,0],[[]]]];
private _zone = "";
{
    _x params [["_marker","",[""]],["_radius",0,[0]]];
    if (!(getMarkerType _marker isEqualTo "") && {((getMarkerPos _marker) distance2D [_pos select 0,_pos select 1,0]) < _radius}) exitWith {_zone = _marker;};
} forEach (getArray (missionConfigFile >> "Checkpoints" >> "exclusionZones"));
_zone

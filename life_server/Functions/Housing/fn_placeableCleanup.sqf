/*
    File: fn_placeableCleanup.sqf

    Description:
    House Placeables: removes a player's placeables from the world when they leave
    (fn_clientDisconnect.sqf, like their storage boxes, fn_houseCleanup.sqf). They
    stay saved and come back when they join (fn_placeableFetch.sqf).

    PARAMETERS:
        0: STRING - The player's UID
*/
params [["_uid","",[""]]];
if (_uid isEqualTo "") exitWith {};

private _mine = (missionNamespace getVariable ["life_placeables",[]]) select {
    !isNull _x && {((_x getVariable ["life_placeable",[]]) param [2,""]) isEqualTo _uid}
};
{
    private _house = nearestObject [_x,"House"];
    if (!isNull _house) then {
        _house setVariable ["placeables",(_house getVariable ["placeables",[]]) select {!isNull _x && {!(_x in _mine)}},true];
    };
    deleteVehicle _x;
} forEach _mine;
life_placeables = (missionNamespace getVariable ["life_placeables",[]]) select {!isNull _x && {!(_x in _mine)}};

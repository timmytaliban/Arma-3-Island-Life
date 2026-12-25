/*
    File: fn_evidenceSources.sqf

    Description:
    Evidence Bag (Config_Evidence.hpp): where things can be seized from. Used by the
    menu (fn_evidenceMenu.sqf) and checked again by the server (fn_evidenceSeize.sqf).
        The target is a vehicle, storage box or placeable close enough: that
        Anything else: the ground around the player. Virtual items: dropped items and
        cash (not ones being picked up right now). Gear: weapon holders.

    PARAMETERS:
        0: OBJECT - The police officer
        1: STRING - "v" virtual items, "g" gear
        2: OBJECT - What they're looking at
        3: NUMBER - Extra distance allowed (server: they may have moved a little)

    RETURNS:
        ARRAY - ["target" or "ground", [objects, nearest first], stringtable key of why not ("" = fine)]
*/
params [["_unit",objNull,[objNull]],["_tab","v",[""]],["_target",objNull,[objNull]],["_slack",0,[0]]];
private _cfg = missionConfigFile >> "Evidence";
private _vault = missionNamespace getVariable ["evidencebox",objNull];
private _distance = _unit distance _target;
private _out = [];

if (!isNull _target && {alive _target} && {!(_target isEqualTo _vault)}) then {
    private _placeable = _target getVariable ["life_placeable",[]];
    private _isStorage = !(_placeable isEqualTo []) || {_target isKindOf "Box_IND_Grenades_F"} || {_target isKindOf "B_supplyCrate_F"};
    private _isVehicle = !_isStorage && {(["LandVehicle","Ship","Air"] findIf {_target isKindOf _x}) > -1};

    if (_isVehicle && {_distance <= ((getNumber (_cfg >> "vehicleDistance")) + _slack)}) then {
        _out = ["target",[_target],["","STR_Evi_Locked"] select ((locked _target) > 1)];
    };
    if (_isStorage && {_distance <= ((getNumber (_cfg >> "storageDistance")) + _slack)}) then {
        private _type = missionConfigFile >> "Placeables" >> "Objects" >> (_placeable param [1,""]);
        private _why = switch (true) do {
            case ((nearestObject [_target,"House"]) getVariable ["locked",false]): {"STR_House_ContainerDeny"};
            case (_placeable isEqualTo []): {""};
            case (_tab isEqualTo "v" && {(getNumber (_type >> "storage")) <= 0}): {"STR_Evi_NoStorage"};
            case (_tab isEqualTo "g" && {!((getNumber (_type >> "gearStorage")) isEqualTo 1)}): {"STR_Place_NoGear"};
            default {""};
        };
        _out = ["target",[_target],_why];
    };
};
if !(_out isEqualTo []) exitWith {_out};

private _radius = (getNumber (_cfg >> "radius")) + _slack;
private _found = if (_tab isEqualTo "v") then {
    (nearestObjects [_unit,[],_radius]) select {
        private _item = _x getVariable ["item",[]];
        _item isEqualType [] && {count _item isEqualTo 2} && {(_item select 0) isEqualType ""} && {(_item select 1) isEqualType 0}
            && {(_item select 0) isEqualTo "money" || {isClass (missionConfigFile >> "VirtualItems" >> (_item select 0))}} && {!(_x getVariable ["inUse",false])}
    }
} else {
    nearestObjects [_unit,["WeaponHolder","WeaponHolderSimulated"],_radius]
};
["ground",_found,""]

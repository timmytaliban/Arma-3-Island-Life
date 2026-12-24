/*
    File: fn_placeableSave.sqf

    Description:
    House Placeables: saves a placeable's storage (table placeables). Sent when its
    virtual storage menu closes (fn_openInventory.sqf), its gear inventory closes
    (fn_inventoryClosed.sqf, gearStorage objects only) and after a police search
    (fn_containerInvSearch.sqf).
        inventory  Virtual items: the "Trunk" variable [[[item, amount], ...], weight]
        gear       Gear (only if its gearStorage = 1): [items, magazines, weapons, backpacks]
        data       Crafting stations (crafting = 1): [tools, ingredients] (life_craft_slots)
    Not saved until its database id is known (a moment after it's placed).

    PARAMETERS:
        0: OBJECT - The placeable
*/
params [["_obj",objNull,[objNull]]];
private _data = _obj getVariable ["life_placeable",[]];
if (isNull _obj || {_data isEqualTo []}) exitWith {};
_data params ["_id","_type","_uid"];
if !(_id isEqualType 0 && {_id > -1}) exitWith {};
private _typeCfg = missionConfigFile >> "Placeables" >> "Objects" >> _type;

private _trunk = [_obj getVariable ["Trunk",[[],0]]] call DB_fnc_mresArray;
//Crafting stations: their Tools / Ingredients columns go in the data column (Config_Crafting.hpp)
private _craft = if ((getNumber (_typeCfg >> "crafting")) isEqualTo 1) then {
    format [", data='%1'",[_obj getVariable ["life_craft_slots",[[],[]]]] call DB_fnc_mresArray]
} else {""};
private _query = if ((getNumber (_typeCfg >> "gearStorage")) isEqualTo 1) then {
    private _gear = [[getItemCargo _obj,getMagazineCargo _obj,getWeaponCargo _obj,getBackpackCargo _obj]] call DB_fnc_mresArray;
    format ["UPDATE placeables SET inventory='%1', gear='%2'%5 WHERE id='%3' AND pid='%4'",_trunk,_gear,_id,_uid,_craft]
} else {
    format ["UPDATE placeables SET inventory='%1'%4 WHERE id='%2' AND pid='%3'",_trunk,_id,_uid,_craft]
};
[_query,1] call DB_fnc_asyncCall;

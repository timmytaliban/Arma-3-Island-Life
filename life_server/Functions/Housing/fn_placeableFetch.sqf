/*
    File: fn_placeableFetch.sqf

    Description:
    House Placeables: creates a player's saved placeables when they join (called from
    fn_fetchPlayerHouses.sqf, like their storage boxes). Each one joins the
    "placeables" list of the house it stands in. Skips any that are already in the
    world (e.g. rejoining quickly) and types no longer in Config_Placeables.hpp.

    PARAMETERS:
        0: STRING - The player's UID
*/
params [["_uid","",[""]]];
if (_uid isEqualTo "") exitWith {};

private _rows = [format ["SELECT id, type, pos, dir, inventory, gear, data FROM placeables WHERE pid='%1'",_uid],2,true] call DB_fnc_asyncCall;

//Saved storage (fn_placeableSave.sqf) back to an array; anything unreadable (empty / NULL) = the default
private _fnc_array = {
    params ["_v","_default"];
    if (isNil "_v" || {!(_v isEqualType "") && {!(_v isEqualType [])}}) exitWith {_default};
    private _out = [_v] call DB_fnc_mresToArray;
    if (_out isEqualType "") then {_out = call compile format ["%1",_out];};
    if (isNil "_out" || {!(_out isEqualType [])}) then {_default} else {_out}
};
if !(_rows isEqualType []) exitWith {};
if (isNil "life_placeables") then {life_placeables = [];};
life_placeables = life_placeables select {!isNull _x};

private _unit = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _uid},objNull];
private _ownerName = if (isNull _unit) then {""} else {_unit getVariable ["realname",name _unit]};

{
    _x params ["_id","_type","_pos","_dir","_inv","_gear",["_craftData",""]];
    if (_id isEqualType "") then {_id = parseNumber _id;};
    private _typeCfg = missionConfigFile >> "Placeables" >> "Objects" >> _type;
    private _class = getText (_typeCfg >> "className");
    if (_pos isEqualType "") then {_pos = parseSimpleArray _pos;};
    if (_dir isEqualType "") then {_dir = parseSimpleArray _dir;};
    private _exists = life_placeables findIf {((_x getVariable ["life_placeable",[]]) param [0,-2]) isEqualTo _id} > -1;

    if (isClass _typeCfg && {isClass (configFile >> "CfgVehicles" >> _class)} && {count _pos isEqualTo 3} && {!_exists}) then {
        private _obj = createVehicle [_class,[0,0,0],[],0,"CAN_COLLIDE"];
        if (count _dir isEqualTo 2) then {_obj setVectorDirAndUp _dir;};
        _obj setPosATL _pos;
        _obj allowDamage false;
        _obj enableRopeAttach false;
        _obj enableSimulationGlobal false;
        _obj setVariable ["life_placeable",[_id,_type,_uid,_ownerName],true];

        //Storage: virtual items, and gear for gearStorage objects
        private _trunk = [_inv,[[],0]] call _fnc_array;
        if (count _trunk < 2) then {_trunk = [[],0];};
        //Workbenches used to keep Tools / Ingredients columns in the data column: put those back in the storage
        //(saved straight away below, which also empties the data column, so it only happens once)
        private _old = [_craftData,[]] call _fnc_array;
        private _merged = false;
        if (_old isEqualType [] && {count _old isEqualTo 2} && {(_old select 0) isEqualType []} && {(_old select 1) isEqualType []}) then {
            private _items = +(_trunk select 0);
            {
                {
                    if (_x isEqualType [] && {count _x >= 2} && {(_x select 1) isEqualType 0} && {(_x select 1) > 0} && {isClass (missionConfigFile >> "VirtualItems" >> (_x select 0))}) then {
                        _items = [_items,_x select 0,_x select 1] call life_fnc_craftList;
                        _merged = true;
                    };
                } forEach _x;
            } forEach _old;
            if (_merged) then {_trunk = [_items,[_items] call life_fnc_craftWeight];};
        };
        _obj setVariable ["Trunk",_trunk,true];
        clearWeaponCargoGlobal _obj;
        clearMagazineCargoGlobal _obj;
        clearItemCargoGlobal _obj;
        clearBackpackCargoGlobal _obj;
        if ((getNumber (_typeCfg >> "gearStorage")) isEqualTo 1) then {
            private _g = [_gear,[]] call _fnc_array;
            if (count _g isEqualTo 4) then {
                _g params ["_items","_mags","_weapons","_backpacks"];
                {_obj addItemCargoGlobal [_x,(_items select 1) select _forEachIndex];} forEach (_items param [0,[]]);
                {_obj addMagazineCargoGlobal [_x,(_mags select 1) select _forEachIndex];} forEach (_mags param [0,[]]);
                {_obj addWeaponCargoGlobal [_x,(_weapons select 1) select _forEachIndex];} forEach (_weapons param [0,[]]);
                {_obj addBackpackCargoGlobal [_x,(_backpacks select 1) select _forEachIndex];} forEach (_backpacks param [0,[]]);
            };
        };
        life_placeables pushBack _obj;
        if (_merged) then {[_obj] spawn TON_fnc_placeableSave;};
        private _house = nearestObject [_pos,"House"];
        if (!isNull _house) then {
            private _list = (_house getVariable ["placeables",[]]) select {!isNull _x};
            _list pushBack _obj;
            _house setVariable ["placeables",_list,true];
        };
    };
} forEach _rows;

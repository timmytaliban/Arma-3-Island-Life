#include "\life_server\script_macros.hpp"
/*
    File: fn_adminPlayerEdit.sqf

    Description:
    Super Admin Menu: a player's licenses and virtual items for one side,
    online or offline. Admin level 5 only, checked in the database.

      - Online AND playing that side: their game holds those values, so it
        makes the change and saves it (life_fnc_adminLicenseClient /
        life_fnc_adminPlayerItemsClient / life_fnc_adminItemReceive), and
        replies to the Super Admin Menu (life_fnc_adminPanelData).
      - Offline, or playing another side: that side's columns in the
        database are read / changed directly (<side>_licenses, and the
        virtual items in <side>_gear). Their game only ever saves the side
        it's playing, so this isn't overwritten; they get it next time.

    PARAMETERS:
        0: OBJECT - The admin's unit
        1: STRING - Player UID
        2: STRING - Side: "civ", "cop" or "med"
        3: STRING - "setCopLevel" / "setMedLevel" (4: [level])   Saved; applies next time they join that side
                    "setCash" / "setBank"         (4: [amount])  Online: set live in their game; offline: saved
                    "addCash" / "addBank"         (4: [amount])  The same, but added to what they have
                    "removeCash" / "removeBank"   (4: [amount])  The same, but taken off (never below 0)
                    "blacklist"                   (4: [true / false])  BLUFOR blacklist
                    "vehicles"                    Their vehicles for that side (not destroyed)
                    "vehRepair" / "vehRefuel" / "vehDelete" (4: [vehicle ids])  In the garage and, if out, in the world too
                    "vehItemsRemove" (4: [[[vehicle id, item class], ...]])  Remove those virtual item stacks from the trunks
                    "houses"                      Civilian houses they own, their storage boxes and what's in them (side ignored)
                    "houseItemsRemove" (4: [[[box id, "v" or gear 0-3, class], ...], amount])  Remove up to that many of each from storage boxes
                    "houseSell"   (4: [house id, compensate])  Force Sale (pay them) / Delete (no pay) a house and its storage
                    "licenses"      List their licenses
                    "licenseGive"   (4: [license class])
                    "licenseRemove" (4: [license class])
                    "items"         List their virtual items
                    "itemsRemove"   (4: [item classes, amount of each, justification])
                    "itemsGive"     (4: [item class, amount])
        4: ARRAY  - Arguments (see above)

    REPLIES (database): ["licenses" or "items", uid, side, data, true] to life_fnc_adminPanelData
*/
//Admin levels: the Super Admin Menu (licenses, items, levels, blacklist, ...), then its own commands.
//Keep in step with its command list (mission: core/admin/superadmin/fn_adminCommandList.sqf)
#define MIN_ADMIN_LEVEL 4
#define LEVEL_LEVELS_BLACKLIST 1 //Set BLUFOR / INDEP Level, BLUFOR Blacklist (mission: fn_adminCommands.sqf)
#define LEVEL_LICENSES_ITEMS 3   //Manage Licenses, Virtual Items (Manager)
#define LEVEL_SPAWNER 2          //Virtual Items (Spawner): giving items
#define LEVEL_MANAGE_HOUSES 4
#define LEVEL_MANAGE_VEHICLES 4
#define LEVEL_SET_BANK 4
#define LEVEL_SET_CASH 4
#define LEVEL_SET_ADMIN 5

params [
    ["_admin",objNull,[objNull]],
    ["_uid","",[""]],
    ["_flag","",[""]],
    ["_action","",[""]],
    ["_args",[],[[]]]
];

if (_uid isEqualTo "" || {count _uid > 17} || {((toArray _uid) findIf {_x < 48 || {_x > 57}}) > -1}) exitWith {};
if !(_flag in ["civ","cop","med"]) exitWith {};
if !(_action in ["licenses","licenseGive","licenseRemove","items","itemsRemove","itemsGive","setCopLevel","setMedLevel","setAdminLevel","setCash","setBank","addCash","addBank","removeCash","removeBank","blacklist","vehicles","vehRepair","vehRefuel","vehDelete","vehItemsRemove","houses","houseItemsRemove","houseSell"]) exitWith {};
//Level needed: each command's (same as the Super Admin Menu's command list, fn_adminCommandList.sqf)
private _needLevel = switch (true) do {
    case (_action in ["houses","houseItemsRemove","houseSell"]): {LEVEL_MANAGE_HOUSES};
    case (_action in ["vehicles","vehRepair","vehRefuel","vehDelete","vehItemsRemove"]): {LEVEL_MANAGE_VEHICLES};
    case (_action in ["setBank","addBank","removeBank"]): {LEVEL_SET_BANK};
    case (_action in ["setCash","addCash","removeCash"]): {LEVEL_SET_CASH};
    case (_action isEqualTo "setAdminLevel"): {LEVEL_SET_ADMIN};
    case (_action in ["setCopLevel","setMedLevel","blacklist"]): {LEVEL_LEVELS_BLACKLIST};
    case (_action isEqualTo "itemsGive"): {LEVEL_SPAWNER};
    case (_action in ["licenses","licenseGive","licenseRemove","items","itemsRemove"]): {LEVEL_LICENSES_ITEMS};
    default {MIN_ADMIN_LEVEL};
};
if !([_admin,_needLevel,"TON_fnc_adminPlayerEdit"] call TON_fnc_adminCheckLevel) exitWith {};

private _unit = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _uid},objNull];

//--- Houses (civilian): every house they own, the storage boxes in each, and what's in them.
//Boxes belong to the house they stand in (same as when they're set up, fn_fetchPlayerHouses.sqf).
//While the owner is online the boxes exist in the world: their contents are read live; otherwise from the database.
//Replies ["houses", uid, side, [[house id, house class, position, garage, [[box id, box class, virtual items, gear], ...],
//  [[placeable id, placeable type, virtual items, gear], ...]], ...], true]   (House Placeables: Config_Placeables.hpp)
//  virtual items [[class, amount], ...]; gear [[classes],[counts]] x4: items, magazines, weapons, backpacks
if (_action in ["houses","houseItemsRemove","houseSell"]) exitWith {
    private _fnc_pos = {
        params ["_v"];
        private _p = if (_v isEqualType []) then {_v} else {call compile format ["%1",_v]};
        if (isNil "_p" || {!(_p isEqualType [])} || {count _p < 2}) then {[]} else {_p}
    };
    private _fnc_array = {
        params ["_v"];
        private _out = [_v] call DB_fnc_mresToArray;
        if (_out isEqualType "") then {_out = call compile format ["%1",_out];};
        if (isNil "_out" || {!(_out isEqualType [])}) then {[]} else {_out}
    };

    //--- Force Sale / Delete a house: args [house id, compensate]. Like the owner selling it (fn_sellHouse.sqf /
    //TON_fnc_sellHouse / TON_fnc_sellHouseContainer): the house and its storage boxes stop being theirs, the boxes
    //(and the gear in them) are removed. Compensate = paid into their bank: half the house price (what selling pays),
    //the garage sell price if it has one, and the sell price of the virtual items in its boxes. Delete = no payment.
    if (_action isEqualTo "houseSell") then {
        private _houseId = round (_args param [0,-1,[0]]);
        private _pay = _args param [1,false,[false]];
        private _hRow = [format ["SELECT pos, garage FROM houses WHERE id='%1' AND pid='%2' AND owned='1'",_houseId,_uid],2] call DB_fnc_asyncCall;
        if (!(_hRow isEqualType []) || {count _hRow < 2}) exitWith {};
        _hRow params ["_hPos","_garage"];
        _hPos = [_hPos] call _fnc_pos;
        if (_hPos isEqualTo []) exitWith {};
        if (_garage isEqualType "") then {_garage = parseNumber _garage;};
        private _house = nearestObject [_hPos,"House"];
        private _hClass = typeOf _house;

        //Its storage boxes (the ones standing in this house)
        private _boxRows = [format ["SELECT id, pos, inventory FROM containers WHERE pid='%1' AND owned='1'",_uid],2,true] call DB_fnc_asyncCall;
        if !(_boxRows isEqualType []) then {_boxRows = [];};
        private _boxIds = [];
        private _itemsValue = 0;
        {
            _x params ["_bId","_bPos","_inv"];
            if (_bId isEqualType "") then {_bId = parseNumber _bId;};
            _bPos = [_bPos] call _fnc_pos;
            if (!(_bPos isEqualTo []) && {(nearestObject [_bPos,"House"]) isEqualTo _house}) then {
                _boxIds pushBack _bId;
                private _live = objNull;
                {if ((_x getVariable ["container_id",-1]) isEqualTo _bId) exitWith {_live = _x;};} forEach (_house getVariable ["containers",[]]);
                private _items = if (isNull _live) then {([_inv] call _fnc_array) param [0,[]]} else {(_live getVariable ["Trunk",[[],0]]) param [0,[]]};
                {
                    if (_x isEqualType [] && {count _x >= 2} && {(_x select 1) isEqualType 0}) then {
                        _itemsValue = _itemsValue + (((getNumber (missionConfigFile >> "VirtualItems" >> (_x select 0) >> "sellPrice")) max 0) * (_x select 1));
                    };
                } forEach _items;
            };
        } forEach _boxRows;

        //Its House Placeables: the virtual items stored in them count too (the placeables themselves are deleted, not paid)
        private _plCount = 0;
        private _plRows = [format ["SELECT id, pos, inventory FROM placeables WHERE pid='%1'",_uid],2,true] call DB_fnc_asyncCall;
        if !(_plRows isEqualType []) then {_plRows = [];};
        {
            _x params ["_pId","_pPos","_inv"];
            if (_pId isEqualType "") then {_pId = parseNumber _pId;};
            _pPos = [_pPos] call _fnc_pos;
            if (!(_pPos isEqualTo []) && {(nearestObject [_pPos,"House"]) isEqualTo _house}) then {
                _plCount = _plCount + 1;
                private _live = objNull;
                {if (((_x getVariable ["life_placeable",[]]) param [0,-2]) isEqualTo _pId) exitWith {_live = _x;};} forEach (_house getVariable ["placeables",[]]);
                private _items = if (isNull _live) then {([_inv] call _fnc_array) param [0,[]]} else {(_live getVariable ["Trunk",[[],0]]) param [0,[]]};
                {
                    if (_x isEqualType [] && {count _x >= 2} && {(_x select 1) isEqualType 0}) then {
                        _itemsValue = _itemsValue + (((getNumber (missionConfigFile >> "VirtualItems" >> (_x select 0) >> "sellPrice")) max 0) * (_x select 1));
                    };
                } forEach _items;
            };
        } forEach _plRows;

        //Value: half the house (or garage building) price, like selling it
        private _cfg = [missionConfigFile >> "Garages" >> worldName >> _hClass,missionConfigFile >> "Housing" >> worldName >> _hClass] select {isClass _x};
        private _houseValue = if (_cfg isEqualTo []) then {0} else {round ((getNumber ((_cfg select 0) >> "price")) / 2)};
        private _garageValue = if (_garage isEqualTo 1) then {getNumber (missionConfigFile >> "Life_Settings" >> "houseGarage_sellPrice")} else {0};
        private _total = round (_houseValue + _garageValue + _itemsValue);

        //Database: no longer theirs (cleaned up by the database's own procedures, as when selling)
        [format ["UPDATE houses SET owned='0', pos='[]' WHERE id='%1'",_houseId],1] call DB_fnc_asyncCall;
        if !(_boxIds isEqualTo []) then {
            [format ["UPDATE containers SET owned='0', pos='[]' WHERE pid='%1' AND id IN (%2)",_uid,(_boxIds apply {str _x}) joinString ","],1] call DB_fnc_asyncCall;
        };
        ["CALL deleteOldHouses",1] call DB_fnc_asyncCall;
        ["CALL deleteOldContainers",1] call DB_fnc_asyncCall;

        //The owner's game (online): forget the house (keys, marker) and get paid. Offline: paid into the saved bank
        private _marker = format ["house_%1",_house getVariable ["uid",-1]];
        if (isNull _unit) then {
            if (_pay && {_total > 0}) then {[format ["UPDATE players SET bankacc = bankacc + %1 WHERE pid='%2'",_total,_uid],1] call DB_fnc_asyncCall;};
        } else {
            [_house,str _hPos,_marker,[0,_total] select _pay,_admin getVariable ["realname",name _admin]] remoteExecCall ["life_fnc_adminHouseRemoved",owner _unit];
        };

        //The world: same as TON_fnc_sellHouse / TON_fnc_sellHouseContainer
        {deleteVehicle _x;} forEach (_house getVariable ["containers",[]]);
        [_house,_uid] spawn TON_fnc_placeableHouseClear; //House Placeables in it (world and database)
        _house setVariable ["containers",[],true];
        _house setVariable ["house_id",nil,true];
        _house setVariable ["house_owner",nil,true];
        _house setVariable ["garageBought",false,true];
        _house setVariable ["locked",false,true];
        _house setVariable ["uid",nil,true];
        for "_i" from 1 to (getNumber (configFile >> "CfgVehicles" >> _hClass >> "numberOfDoors")) do {
            _house setVariable [format ["bis_disabled_Door_%1",_i],0,true];
        };

        [_admin,["Super Admin: Manage Houses (Delete)","Super Admin: Manage Houses (Force Sale)"] select _pay,[_uid,_unit] select !(isNull _unit),
            format ["%1 (id %2) at %3, %4 storage boxes, %6 placeables%5",_hClass,_houseId,mapGridPosition _hPos,count _boxIds,
                ["",format [". Paid $%1 (house $%2, garage $%3, items $%4)",[_total] call life_fnc_numberText,_houseValue,_garageValue,_itemsValue]] select _pay,_plCount]] call TON_fnc_adminLogWrite;
        [1,["STR_SA_HouseDeletedDone","STR_SA_HouseSoldDone"] select _pay,true,[[_total] call life_fnc_numberText]] remoteExecCall ["life_fnc_broadcast",owner _admin];
        uiSleep 0.5; //Let the database changes land before the house list is read again
    };

    //--- Remove items from storage boxes: args [[[box id, "v" (virtual) or 0-3 (gear: items, magazines, weapons, backpacks), class], ...], amount of each]
    if (_action isEqualTo "houseItemsRemove") then {
        //Each: [id, kind, class, placeable? (optional, true = a House Placeable)]
        private _picks = ((_args param [0,[],[[]]]) select {
            _x isEqualType [] && {count _x >= 3} && {(_x select 0) isEqualType 0} && {(_x select 2) isEqualType ""}
            && {(_x select 1) isEqualTo "v" || {(_x select 1) in [0,1,2,3]}} && {(_x param [3,false]) isEqualType false}
        }) select [0,200];
        private _amount = floor (_args param [1,0,[0]]);
        if (_picks isEqualTo [] || {_amount <= 0}) exitWith {};

        //[[classes],[counts]] minus up to _amount of each class in _classes
        private _fnc_takeCargo = {
            params ["_cargo","_classes"];
            _cargo params [["_cls",[]],["_cnt",[]]];
            private _newCls = [];
            private _newCnt = [];
            {
                private _n = _cnt param [_forEachIndex,0];
                if (_x in _classes) then {_n = (_n - _amount) max 0;};
                if (_n > 0) then {_newCls pushBack _x; _newCnt pushBack _n;};
            } forEach _cls;
            [_newCls,_newCnt]
        };
        private _fnc_weight = {
            params ["_items"];
            private _w = 0;
            {_w = _w + ((getNumber (missionConfigFile >> "VirtualItems" >> (_x select 0) >> "weight")) * (_x select 1));} forEach _items;
            _w
        };

        //[id, placeable?]: storage boxes (table containers) and House Placeables (table placeables) each have their own ids
        private _boxIds = _picks apply {[round (_x select 0),_x param [3,false]]};
        _boxIds = _boxIds arrayIntersect _boxIds;
        private _log = [];
        {
            _x params ["_boxId","_isPl"];
            private _mine = _picks select {round (_x select 0) isEqualTo _boxId && {(_x param [3,false]) isEqualTo _isPl}};
            private _vClasses = (_mine select {(_x select 1) isEqualTo "v"}) apply {_x select 2};
            private _gClasses = [0,1,2,3] apply {private _k = _x; (_mine select {(_x select 1) isEqualTo _k}) apply {_x select 2}};
            private _table = ["containers","placeables"] select _isPl;

            //Only this player's box / placeable
            private _row = [format [["SELECT pos, inventory, gear FROM %1 WHERE id='%2' AND pid='%3' AND owned='1'","SELECT pos, inventory, gear FROM %1 WHERE id='%2' AND pid='%3'"] select _isPl,_table,_boxId,_uid],2] call DB_fnc_asyncCall;
            if (_row isEqualType [] && {count _row >= 3}) then {
                _row params ["_pos","_inv","_gear"];
                _pos = [_pos] call _fnc_pos;
                private _live = objNull;
                if !(_pos isEqualTo []) then {
                    if (_isPl) then {
                        {if (((_x getVariable ["life_placeable",[]]) param [0,-2]) isEqualTo _boxId) exitWith {_live = _x;};} forEach ((nearestObject [_pos,"House"]) getVariable ["placeables",[]]);
                    } else {
                        {if ((_x getVariable ["container_id",-1]) isEqualTo _boxId) exitWith {_live = _x;};} forEach ((nearestObject [_pos,"House"]) getVariable ["containers",[]]);
                    };
                };

                if (isNull _live) then {
                    //Offline: the saved box
                    private _items = (([_inv] call _fnc_array) param [0,[]]) select {_x isEqualType [] && {count _x >= 2}};
                    _items = (_items apply {[_x select 0,[_x select 1,((_x select 1) - _amount) max 0] select ((_x select 0) in _vClasses)]}) select {(_x select 1) > 0};
                    private _cargo = [_gear] call _fnc_array;
                    while {count _cargo < 4} do {_cargo pushBack [[],[]];};
                    _cargo = _cargo apply {[_x,_gClasses select _forEachIndex] call _fnc_takeCargo};
                    [format ["UPDATE %5 SET inventory='%1', gear='%2' WHERE id='%3' AND pid='%4'",
                        [[_items,[_items] call _fnc_weight]] call DB_fnc_mresArray,[_cargo] call DB_fnc_mresArray,_boxId,_uid,_table],1] call DB_fnc_asyncCall;
                } else {
                    //Online: the box in the world (Arma can't take single gear items out of a box, so its gear is rebuilt)
                    private _items = ((_live getVariable ["Trunk",[[],0]]) param [0,[]]) select {_x isEqualType [] && {count _x >= 2}};
                    _items = (_items apply {[_x select 0,[_x select 1,((_x select 1) - _amount) max 0] select ((_x select 0) in _vClasses)]}) select {(_x select 1) > 0};
                    _live setVariable ["Trunk",[_items,[_items] call _fnc_weight],true];

                    if !((_gClasses select {!(_x isEqualTo [])}) isEqualTo []) then {
                        private _cargo = [getItemCargo _live,getMagazineCargo _live,getWeaponCargo _live,getBackpackCargo _live];
                        _cargo = _cargo apply {[_x,_gClasses select _forEachIndex] call _fnc_takeCargo};
                        clearItemCargoGlobal _live;
                        clearMagazineCargoGlobal _live;
                        clearWeaponCargoGlobal _live;
                        clearBackpackCargoGlobal _live;
                        {
                            private _cmd = _forEachIndex;
                            _x params ["_cls","_cnt"];
                            {
                                private _n = _cnt select _forEachIndex;
                                switch (_cmd) do {
                                    case 0: {_live addItemCargoGlobal [_x,_n];};
                                    case 1: {_live addMagazineCargoGlobal [_x,_n];};
                                    case 2: {_live addWeaponCargoGlobal [_x,_n];};
                                    case 3: {_live addBackpackCargoGlobal [_x,_n];};
                                };
                            } forEach _cls;
                        } forEach _cargo;
                    };
                    //Save it the game's usual way
                    if (_isPl) then {
                        [_live] call TON_fnc_placeableSave;
                    } else {
                        [_live] call TON_fnc_updateHouseTrunk;
                        [_live] call TON_fnc_updateHouseContainers;
                    };
                };
                _log pushBack format ["%1 %2: %3",["box","placeable"] select _isPl,_boxId,(_mine apply {_x select 2}) joinString ", "];
            };
        } forEach _boxIds;

        if !(_log isEqualTo []) then {
            [_admin,"Super Admin: Manage Houses (Remove Items)",[_uid,_unit] select !(isNull _unit),format ["Removed up to %1 of each: %2",_amount,_log joinString " | "]] call TON_fnc_adminLogWrite;
        };
    };

    private _houseRows = [format ["SELECT id, pos, garage FROM houses WHERE pid='%1' AND owned='1' ORDER BY id",_uid],2,true] call DB_fnc_asyncCall;
    private _boxRows = [format ["SELECT id, classname, pos, inventory, gear FROM containers WHERE pid='%1' AND owned='1' ORDER BY id",_uid],2,true] call DB_fnc_asyncCall;
    if !(_houseRows isEqualType []) then {_houseRows = [];};
    if !(_boxRows isEqualType []) then {_boxRows = [];};

    //Boxes: [house object, row]
    private _boxes = [];
    {
        _x params ["_id","_class","_pos","_inv","_gear"];
        _pos = [_pos] call _fnc_pos;
        if !(_pos isEqualTo []) then {
            if (_id isEqualType "") then {_id = parseNumber _id;};
            private _house = nearestObject [_pos,"House"];
            //Live box in the world (spawned when the owner joined), matched by its database id
            private _live = objNull;
            {if ((_x getVariable ["container_id",-1]) isEqualTo _id) exitWith {_live = _x;};} forEach (_house getVariable ["containers",[]]);

            private _vItems = [];
            private _gearOut = [];
            if (isNull _live) then {
                _vItems = ([_inv] call _fnc_array) param [0,[]];
                _gearOut = [_gear] call _fnc_array;
            } else {
                _vItems = (_live getVariable ["Trunk",[[],0]]) param [0,[]];
                _gearOut = [getItemCargo _live,getMagazineCargo _live,getWeaponCargo _live,getBackpackCargo _live];
            };
            _vItems = _vItems select {_x isEqualType [] && {count _x >= 2} && {((_x select 1) isEqualType 0) && {(_x select 1) > 0}}};
            _boxes pushBack [_house,[_id,_class,_vItems,_gearOut]];
        };
    } forEach _boxRows;

    //House Placeables (Config_Placeables.hpp): [house object, [id, type, virtual items, gear]]. Live ones while the owner is online
    private _plRows = [format ["SELECT id, type, pos, inventory, gear FROM placeables WHERE pid='%1' ORDER BY id",_uid],2,true] call DB_fnc_asyncCall;
    if !(_plRows isEqualType []) then {_plRows = [];};
    private _placeables = [];
    {
        _x params ["_id","_type","_pos","_inv","_gear"];
        _pos = [_pos] call _fnc_pos;
        if !(_pos isEqualTo []) then {
            if (_id isEqualType "") then {_id = parseNumber _id;};
            private _house = nearestObject [_pos,"House"];
            private _live = objNull;
            {if (((_x getVariable ["life_placeable",[]]) param [0,-2]) isEqualTo _id) exitWith {_live = _x;};} forEach (_house getVariable ["placeables",[]]);
            private _hasGear = (getNumber (missionConfigFile >> "Placeables" >> "Objects" >> _type >> "gearStorage")) isEqualTo 1;
            private _vItems = [];
            private _gearOut = [];
            if (isNull _live) then {
                _vItems = ([_inv] call _fnc_array) param [0,[]];
                if (_hasGear) then {_gearOut = [_gear] call _fnc_array;};
            } else {
                _vItems = (_live getVariable ["Trunk",[[],0]]) param [0,[]];
                if (_hasGear) then {_gearOut = [getItemCargo _live,getMagazineCargo _live,getWeaponCargo _live,getBackpackCargo _live];};
            };
            _vItems = _vItems select {_x isEqualType [] && {count _x >= 2} && {((_x select 1) isEqualType 0) && {(_x select 1) > 0}}};
            _placeables pushBack [_house,[_id,_type,_vItems,_gearOut]];
        };
    } forEach _plRows;

    private _out = [];
    {
        _x params ["_id","_pos","_garage"];
        _pos = [_pos] call _fnc_pos;
        if (_id isEqualType "") then {_id = parseNumber _id;};
        if (_garage isEqualType "") then {_garage = parseNumber _garage;};
        private _house = if (_pos isEqualTo []) then {objNull} else {nearestObject [_pos,"House"]};
        private _inHouse = (_boxes select {(_x select 0) isEqualTo _house}) apply {_x select 1};
        private _plInHouse = (_placeables select {(_x select 0) isEqualTo _house}) apply {_x select 1};
        _out pushBack [_id,if (isNull _house) then {""} else {typeOf _house},_pos,_garage isEqualTo 1,_inHouse,_plInHouse];
    } forEach _houseRows;

    ["houses",_uid,_flag,_out,true] remoteExecCall ["life_fnc_adminPanelData",owner _admin];
};

//--- Vehicles for that side (not destroyed): list, repair, refuel, delete. Always the database; vehicles
//that are out in the world are also changed / removed there. Replies ["vehicles", uid, side, rows, true]
if (_action in ["vehicles","vehRepair","vehRefuel","vehDelete","vehItemsRemove"]) exitWith {
    private _targetText = if (isNull _unit) then {format ["%1 (offline)",_uid]} else {_unit};

    //The vehicle in the world for a row (spawned vehicles carry dbInfo [owner UID, plate])
    private _fnc_world = {
        params ["_plate"];
        private _index = vehicles findIf {
            private _info = _x getVariable ["dbInfo",[]];
            count _info >= 2 && {(_info select 0) isEqualTo _uid} && {str (_info select 1) isEqualTo str _plate || {(_info select 1) isEqualTo _plate}}
        };
        if (_index < 0) then {objNull} else {vehicles select _index}
    };
    private _fnc_rows = {
        private _rows = [format ["SELECT id, classname, plate, active, fuel, damage, inventory FROM vehicles WHERE pid='%1' AND side='%2' AND alive='1' ORDER BY active, classname",_uid,_flag],2,true] call DB_fnc_asyncCall;
        if !(_rows isEqualType []) then {_rows = [];};
        _rows apply {
            _x params ["_id","_class","_plate","_active","_fuel","_damage",["_inventory",""]];
            if (_id isEqualType "") then {_id = parseNumber _id;};
            if (_active isEqualType "") then {_active = parseNumber _active;};
            if (_fuel isEqualType "") then {_fuel = parseNumber _fuel;};
            private _veh = if (_active isEqualTo 1) then {[_plate] call _fnc_world} else {objNull};
            private _dmg = 0;
            if (isNull _veh) then {
                //Saved hit point damage -> the worst part
                private _parts = [_damage] call DB_fnc_mresToArray;
                if (_parts isEqualType "") then {_parts = call compile format ["%1",_parts];};
                if (!isNil "_parts" && {_parts isEqualType []}) then {{if (_x isEqualType 0) then {_dmg = _dmg max _x;};} forEach _parts;};
            } else {
                //Out in the world: its live fuel / damage (overall or the worst part)
                _fuel = fuel _veh;
                _dmg = damage _veh;
                {if (_x isEqualType 0) then {_dmg = _dmg max _x;};} forEach ((getAllHitPointsDamage _veh) param [2,[]]);
            };
            //Virtual items in the trunk: [[[class, amount], ...], weight]. Out in the world: what's in it now
            private _trunk = if (isNull _veh) then {
                private _t = [_inventory] call DB_fnc_mresToArray;
                if (_t isEqualType "") then {_t = call compile format ["%1",_t];};
                if (isNil "_t" || {!(_t isEqualType [])}) then {[]} else {_t}
            } else {
                _veh getVariable ["Trunk",[[],0]]
            };
            private _items = (_trunk param [0,[]]) select {_x isEqualType [] && {count _x >= 2} && {((_x select 1) isEqualType 0) && {(_x select 1) > 0}}};

            [_id,_class,str _plate,_active isEqualTo 1,_fuel,_dmg,!isNull _veh,_items]
        }
    };

    //Remove virtual items from trunks: args [[[vehicle id, item class], ...]], whole stacks
    if (_action isEqualTo "vehItemsRemove") then {
        private _pairs = ((_args param [0,[],[[]]]) select {_x isEqualType [] && {count _x >= 2} && {(_x select 0) isEqualType 0} && {(_x select 1) isEqualType ""}}) select [0,200];
        private _ids = _pairs apply {round (_x select 0)};
        _ids = _ids arrayIntersect _ids;
        if (_ids isEqualTo []) exitWith {};

        private _fnc_weight = { //Trunk weight of [[class, amount], ...]
            params ["_items"];
            private _w = 0;
            {_w = _w + ((getNumber (missionConfigFile >> "VirtualItems" >> (_x select 0) >> "weight")) * (_x select 1));} forEach _items;
            _w
        };

        private _removedLog = [];
        {
            private _id = _x;
            private _classes = (_pairs select {round (_x select 0) isEqualTo _id}) apply {_x select 1};
            //Only this player's vehicle for this side
            private _row = [format ["SELECT plate, active, inventory, classname FROM vehicles WHERE id='%1' AND pid='%2' AND side='%3' AND alive='1'",_id,_uid,_flag],2] call DB_fnc_asyncCall;
            if (_row isEqualType [] && {count _row >= 3}) then {
                _row params ["_plate","_active","_inventory","_vClass"];
                if (_active isEqualType "") then {_active = parseNumber _active;};
                private _veh = if (_active isEqualTo 1) then {[_plate] call _fnc_world} else {objNull};

                if (isNull _veh) then {
                    private _trunk = [_inventory] call DB_fnc_mresToArray;
                    if (_trunk isEqualType "") then {_trunk = call compile format ["%1",_trunk];};
                    if (isNil "_trunk" || {!(_trunk isEqualType [])}) then {_trunk = [[],0];};
                    private _items = (_trunk param [0,[]]) select {_x isEqualType [] && {count _x >= 2} && {!((_x select 0) in _classes)}};
                    [format ["UPDATE vehicles SET inventory='%1' WHERE id='%2' AND pid='%3'",[[_items,[_items] call _fnc_weight]] call DB_fnc_mresArray,_id,_uid],1] call DB_fnc_asyncCall;
                } else {
                    //Out in the world: change what's in it now (saved when it's stored)
                    private _items = ((_veh getVariable ["Trunk",[[],0]]) param [0,[]]) select {!((_x select 0) in _classes)};
                    _veh setVariable ["Trunk",[_items,[_items] call _fnc_weight],true];
                };
                _removedLog pushBack format ["%1 (id %2): %3",_vClass,_id,_classes joinString ", "];
            };
        } forEach _ids;

        if !(_removedLog isEqualTo []) then {
            [_admin,"Super Admin: Manage Vehicles (Remove Trunk Items)",_targetText,format ["%1 vehicles: %2",_flag,_removedLog joinString " | "]] call TON_fnc_adminLogWrite;
        };
    };

    if !(_action in ["vehicles","vehItemsRemove"]) then {
        //Vehicle ids: numbers only, and only this player's for this side (checked in the WHERE)
        private _ids = ((_args param [0,[],[[]]]) select {_x isEqualType 0}) apply {round _x};
        _ids = (_ids arrayIntersect _ids) select [0,100];
        if (_ids isEqualTo []) exitWith {};
        private _where = format ["pid='%1' AND side='%2' AND id IN (%3)",_uid,_flag,(_ids apply {str _x}) joinString ","];

        //Out in the world: change / remove the vehicle itself too
        private _rows = [format ["SELECT id, plate, classname FROM vehicles WHERE %1",_where],2,true] call DB_fnc_asyncCall;
        if !(_rows isEqualType []) then {_rows = [];};
        {
            _x params ["","_plate"];
            private _veh = [_plate] call _fnc_world;
            if !(isNull _veh) then {
                switch (_action) do {
                    case "vehRepair": {_veh setDamage 0;};
                    case "vehRefuel": {[_veh,1] remoteExecCall ["life_fnc_setFuel",_veh];};
                    case "vehDelete": {
                        {moveOut _x;} forEach (crew _veh);
                        deleteVehicle _veh;
                    };
                };
            };
        } forEach _rows;

        switch (_action) do {
            case "vehRepair": {[format ["UPDATE vehicles SET damage='""[]""' WHERE %1",_where],1] call DB_fnc_asyncCall;};
            case "vehRefuel": {[format ["UPDATE vehicles SET fuel='1' WHERE %1",_where],1] call DB_fnc_asyncCall;};
            case "vehDelete": {[format ["DELETE FROM vehicles WHERE %1",_where],1] call DB_fnc_asyncCall;};
        };
        [_admin,format ["Super Admin: Manage Vehicles (%1)",["Repair","Refuel","Delete"] select (["vehRepair","vehRefuel","vehDelete"] find _action)],_targetText,
            format ["%1 vehicles: %2",_flag,(_rows apply {format ["%1 (id %2, plate %3)",_x select 2,_x select 0,_x select 1]}) joinString ", "]] call TON_fnc_adminLogWrite;
    };

    ["vehicles",_uid,_flag,call _fnc_rows,true] remoteExecCall ["life_fnc_adminPanelData",owner _admin];
};

//--- Levels, money, blacklist (not per side). Afterwards the admin gets the fresh record (TON_fnc_adminPlayerInfo)
if (_action in ["setCopLevel","setMedLevel","setAdminLevel","setCash","setBank","addCash","addBank","removeCash","removeBank","blacklist"]) exitWith {
    private _targetText = if (isNull _unit) then {format ["%1 (offline)",_uid]} else {_unit};
    private _adminName = _admin getVariable ["realname",name _admin];
    private _value = _args param [0,-1,[0,false]];

    switch (_action) do {
        case "setCopLevel";
        case "setMedLevel": {
            //The player's game only loads its level when joining that side, so it applies next time they join
            private _cop = _action isEqualTo "setCopLevel";
            if (!(_value isEqualType 0) || {_value < 0} || {_value > ([5,7] select _cop)}) exitWith {}; //Database: coplevel 0-7, mediclevel 0-5
            _value = round _value;
            [format ["UPDATE players SET %1='%2' WHERE pid='%3'",["mediclevel","coplevel"] select _cop,_value,_uid],1] call DB_fnc_asyncCall;
            [_admin,["Super Admin: Set Indep Level","Super Admin: Set Cop Level"] select _cop,_targetText,str _value] call TON_fnc_adminLogWrite;
            if !(isNull _unit) then {
                [1,["STR_NOTF_AdminSetLevelMed","STR_NOTF_AdminSetLevelCop"] select _cop,true,[_adminName,_value]] remoteExecCall ["life_fnc_broadcast",owner _unit];
            };
        };

        case "setAdminLevel": {
            //Their game loads its admin level when they join, so it applies next time they join. Database: adminlevel 0-5
            //Fail-safe: nobody changes their own admin level (no locking yourself out); another level 5 admin can
            if (_uid isEqualTo getPlayerUID _admin) exitWith {[1,"STR_SA_AdminLevelSelf",true,[]] remoteExecCall ["life_fnc_broadcast",owner _admin];};
            if (!(_value isEqualType 0) || {_value < 0} || {_value > 5}) exitWith {};
            _value = round _value;
            [format ["UPDATE players SET adminlevel='%1' WHERE pid='%2'",_value,_uid],1] call DB_fnc_asyncCall;
            [_admin,"Super Admin: Set Admin Level",_targetText,str _value] call TON_fnc_adminLogWrite;
            if !(isNull _unit) then {
                [1,"STR_NOTF_AdminSetAdminLevel",true,[_adminName,_value]] remoteExecCall ["life_fnc_broadcast",owner _unit];
            };
        };

        case "setCash";
        case "setBank";
        case "addCash";
        case "addBank";
        case "removeCash";
        case "removeBank": {
            //Set: replace the amount. Add: add to it (never above 999,999,999). Remove: take it off (never below 0)
            if (!(_value isEqualType 0) || {_value < 0} || {_value > 999999999}) exitWith {};
            _value = round _value;
            private _mode = ["cash","bank"] select (_action in ["setBank","addBank","removeBank"]);
            private _op = switch (true) do {
                case (_action in ["addCash","addBank"]): {"add"};
                case (_action in ["removeCash","removeBank"]): {"remove"};
                default {"set"};
            };
            private _column = ["cash","bankacc"] select (_mode isEqualTo "bank");
            [_admin,format ["Super Admin: %1 %2",["Set","Add","Remove"] select (["set","add","remove"] find _op),["Cash","Bank"] select (_mode isEqualTo "bank")],_targetText,
                format ["%1$%2",["","+","-"] select (["set","add","remove"] find _op),[_value] call life_fnc_numberText]] call TON_fnc_adminLogWrite;
            if (isNull _unit) then {
                switch (_op) do {
                    case "add": {[format ["UPDATE players SET %1 = LEAST(%1 + %2, 999999999) WHERE pid='%3'",_column,_value,_uid],1] call DB_fnc_asyncCall;};
                    case "remove": {[format ["UPDATE players SET %1 = GREATEST(%1 - %2, 0) WHERE pid='%3'",_column,_value,_uid],1] call DB_fnc_asyncCall;};
                    default {[format ["UPDATE players SET %1='%2' WHERE pid='%3'",_column,_value,_uid],1] call DB_fnc_asyncCall;};
                };
            } else {
                //Online: their game holds the money (and would overwrite the database), so it changes it and saves
                [_value,_mode,_op] remoteExecCall ["life_fnc_adminMoneyReceive",owner _unit];
                uiSleep 1.5; //Let their save reach the database before the record is read again
            };
        };

        case "blacklist": {
            if !(_value isEqualType true) exitWith {};
            [format ["UPDATE players SET blacklist='%1' WHERE pid='%2'",[0,1] select _value,_uid],1] call DB_fnc_asyncCall;
            [_admin,"Super Admin: Blacklist",_targetText,["remove","set"] select _value] call TON_fnc_adminLogWrite;
            if !(isNull _unit) then {[_value,_adminName] remoteExecCall ["life_fnc_adminBlacklistReceive",owner _unit];}; //A cop gets sent out of the slot
        };
    };

    [_admin,_uid] call TON_fnc_adminPlayerInfo;
};
private _playing = if (isNull _unit) then {""} else {switch (side _unit) do {case west: {"cop"}; case independent: {"med"}; default {"civ"};}};
private _live = _playing isEqualTo _flag;
private _targetText = if (isNull _unit) then {format ["%1 (offline)",_uid]} else {_unit};
private _where = ["(saved, not playing that side)",""] select _live;

//--- Check the arguments and log changes
private _license = "";
private _classes = [];
private _amount = 0;
private _justification = "";
private _item = "";
switch (_action) do {
    case "licenseGive";
    case "licenseRemove": {
        _license = _args param [0,"",[""]];
        if (!isClass (missionConfigFile >> "Licenses" >> _license) || {!(M_CONFIG(getText,"Licenses",_license,"side") isEqualTo _flag)}) exitWith {_action = "";};
        [_admin,"Super Admin: License Menu",_targetText,format ["%1 %2 license %3 %4",["remove","give"] select (_action isEqualTo "licenseGive"),_flag,_license,_where]] call TON_fnc_adminLogWrite;
    };
    case "itemsRemove": {
        _classes = ((_args param [0,[],[[]]]) select {_x isEqualType "" && {isClass (missionConfigFile >> "VirtualItems" >> _x)}}) select [0,50];
        _amount = floor (_args param [1,0,[0]]);
        _justification = (_args param [2,"",[""]]) select [0,100];
        if (_classes isEqualTo [] || {_amount <= 0}) exitWith {_action = "";};
        [_admin,"Super Admin: Manage Virtual Items",_targetText,format ["Removed up to %1 of %2 (%3) %4. Justification: %5",_amount,_classes,_flag,_where,_justification]] call TON_fnc_adminLogWrite;
    };
    case "itemsGive": {
        _item = _args param [0,"",[""]];
        _amount = floor (_args param [1,0,[0]]);
        if (!isClass (missionConfigFile >> "VirtualItems" >> _item) || {_amount <= 0} || {_amount > 100000}) exitWith {_action = "";};
        [_admin,"Super Admin: Virtual Item Spawner",_targetText,format ["Gave %1x %2 (%3) %4",_amount,_item,_flag,_where]] call TON_fnc_adminLogWrite;
    };
};
if (_action isEqualTo "") exitWith {};

//--- Live: their game does it (and replies to the Super Admin Menu)
if (_live) exitWith {
    switch (_action) do {
        case "licenses":      {[_admin,"query","",_flag,"sa"] remoteExecCall ["life_fnc_adminLicenseClient",owner _unit];};
        case "licenseGive":   {[_admin,"give",_license,_flag,"sa"] remoteExecCall ["life_fnc_adminLicenseClient",owner _unit];};
        case "licenseRemove": {[_admin,"remove",_license,_flag,"sa"] remoteExecCall ["life_fnc_adminLicenseClient",owner _unit];};
        case "items":         {[_admin,"query",[],0,"","sa"] remoteExecCall ["life_fnc_adminPlayerItemsClient",owner _unit];};
        case "itemsRemove":   {[_admin,"remove",_classes,_amount,_justification,"sa"] remoteExecCall ["life_fnc_adminPlayerItemsClient",owner _unit];};
        case "itemsGive":     {[_admin,_item,_amount] remoteExecCall ["life_fnc_adminItemReceive",owner _unit];};
    };
};

//--- Database
private _fnc_read = { //Saved array column -> array
    params ["_column"];
    private _row = [format ["SELECT %1 FROM players WHERE pid='%2'",_column,_uid],2] call DB_fnc_asyncCall;
    if (count _row isEqualTo 0) exitWith {nil};
    private _out = [_row select 0] call DB_fnc_mresToArray;
    if (_out isEqualType "") then {_out = call compile format ["%1",_out];};
    if (isNil "_out" || {!(_out isEqualType [])}) then {_out = [];};
    _out
};
private _fnc_reply = {
    params ["_kind","_data"];
    [_kind,_uid,_flag,_data,true] remoteExecCall ["life_fnc_adminPanelData",owner _admin];
};

if (_action in ["licenses","licenseGive","licenseRemove"]) exitWith {
    private _column = format ["%1_licenses",_flag];
    private _saved = [_column] call _fnc_read;
    if (isNil "_saved") exitWith {};
    _saved = _saved apply {[_x select 0,[_x select 1,1] call DB_fnc_bool]};

    if !(_action isEqualTo "licenses") then {
        private _var = LICENSE_VARNAME(_license,_flag);
        private _has = _action isEqualTo "licenseGive";
        private _index = _saved findIf {(_x select 0) isEqualTo _var};
        if (_index > -1) then {(_saved select _index) set [1,_has];} else {_saved pushBack [_var,_has];};
        private _value = [_saved apply {[_x select 0,[_x select 1] call DB_fnc_bool]}] call DB_fnc_mresArray;
        [format ["UPDATE players SET %1='%2' WHERE pid='%3'",_column,_value,_uid],1] call DB_fnc_asyncCall;
    };

    private _owned = (_saved select {_x select 1}) apply {_x select 0};
    private _entries = [];
    {
        _entries pushBack [configName _x,(LICENSE_VARNAME(configName _x,_flag)) in _owned];
    } forEach (format ["getText(_x >> 'side') isEqualTo '%1'",_flag] configClasses (missionConfigFile >> "Licenses"));
    ["licenses",_entries] call _fnc_reply;
};

//Virtual items: the last entry (16) of the saved gear, [[class, amount], ...]
private _column = format ["%1_gear",_flag];
private _gear = [_column] call _fnc_read;
if (isNil "_gear") exitWith {};
private _items = (_gear param [16,[]]) select {_x isEqualType [] && {count _x >= 2}};

if (_action in ["itemsRemove","itemsGive"]) then {
    //No saved gear for that side yet (never played it): writing one would replace their starting loadout
    if (count _gear < 16) exitWith {
        [1,"STR_SA_NoSavedGear",true,[]] remoteExecCall ["life_fnc_broadcast",owner _admin];
        _action = "items";
    };

    if (_action isEqualTo "itemsRemove") then {
        _items = _items apply {
            _x params ["_class","_qty"];
            [_class,[_qty,(_qty - _amount) max 0] select (_class in _classes)]
        };
    } else {
        private _index = _items findIf {(_x select 0) isEqualTo _item};
        if (_index > -1) then {(_items select _index) set [1,((_items select _index) select 1) + _amount];} else {_items pushBack [_item,_amount];};
    };
    _items = _items select {(_x select 1) > 0};

    while {count _gear < 16} do {_gear pushBack [];};
    _gear set [16,_items];
    [format ["UPDATE players SET %1='%2' WHERE pid='%3'",_column,[_gear] call DB_fnc_mresArray,_uid],1] call DB_fnc_asyncCall;
    if (_action isEqualTo "itemsGive") then {[1,"STR_SA_ItemsSaved",true,[_amount,_item]] remoteExecCall ["life_fnc_broadcast",owner _admin];};
};

["items",_items] call _fnc_reply;

#include "\life_server\script_macros.hpp"
/*
    File: fn_evidenceSeize.sqf

    Description:
    Evidence Bag (Config_Evidence.hpp): moves what a police officer ticked in the
    menu (client core\cop\fn_evidenceMenu.sqf) to the Evidence Vault ("evidencebox").
    Only takes what is really there, up to the amounts asked for. All in one go, so
    nothing can be taken twice. Saves the vehicle / storage it came from. The vault
    itself isn't saved: it's empty after a restart.
        Virtual items  Into the vault's Trunk, if they fit. Refused while someone has the
                       vault's or that storage's virtual inventory open.
        Gear           Weapons keep their attachments and loaded magazines, magazines their
                       rounds, and uniforms / vests / backpacks what's in them.
                       Things inside those can also be seized on their own.
    Cash on the ground (class "money") is only deleted: it doesn't go to the vault and pays nothing.
    Illegal virtual items pay the officer a reward: half the sell price of every one seized
    (like searching a vehicle, fn_vehInvSearch.sqf).

    PARAMETERS:
        0: OBJECT - The police officer
        1: STRING - "v" virtual items, "g" gear
        2: OBJECT - The vehicle / storage (objNull = the ground around the officer)
        3: ARRAY  - [[kind, class, amount, in], ...]. Kind: "v", or 0 weapon, 1 magazine, 2 item, 3 backpack.
                    In: class of the uniform / vest / backpack it's inside, "" = not inside one
*/
params [["_unit",objNull,[objNull]],["_tab","",[""]],["_target",objNull,[objNull]],["_picks",[],[[]]]];

if (isNull _unit || {!isPlayer _unit} || {!alive _unit}) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _unit))}) exitWith {};
if (!((side (group _unit)) isEqualTo west) || {!(_tab in ["v","g"])}) exitWith {};
private _owner = owner _unit;
private _fnc_answer = {
    params ["_ok","_key",["_n",0],["_reward",0],["_cash",0]];
    [_ok,_key,_n,_reward,_cash] remoteExecCall ["life_fnc_evidenceResult",_owner];
};

private _vault = missionNamespace getVariable ["evidencebox",objNull];
if (isNull _vault) exitWith {[false,"STR_Evi_NoVault"] call _fnc_answer;};

([_unit,_tab,_target,2] call life_fnc_evidenceSources) params ["_kind","_sources","_why"];
if !(_why isEqualTo "") exitWith {[false,_why] call _fnc_answer;};
//Too far from the vehicle / storage now
if (!isNull _target && {_kind isEqualTo "ground"}) exitWith {[false,"STR_Evi_Gone"] call _fnc_answer;};

private _kinds = if (_tab isEqualTo "v") then {["v"]} else {[0,1,2,3]};
_picks = _picks select {
    _x isEqualType [] && {count _x isEqualTo 4} && {(_x select 3) isEqualType ""} && {(_x select 0) in _kinds} && {(_x select 1) isEqualType ""} && {(_x select 2) isEqualType 0} && {(_x select 2) >= 1}
};
private _count = 0;
private _taken = []; //[[class, amount], ...] for the Police Logs
private _from = if (_kind isEqualTo "ground") then {localize "STR_PLog_Ground"} else {_sources select 0};

if (_tab isEqualTo "v") exitWith {
    //Someone has a virtual inventory open: that menu changes it on their side
    private _busy = ([_vault] + ([[],_sources] select (_kind isEqualTo "target"))) findIf {
        (_x getVariable ["trunk_in_use",false]) && {
            private _by = _x getVariable ["trunk_in_use_by",objNull];
            !isNull _by && {alive _by} && {(_by distance _x) < 10}
        }
    };
    if (_busy > -1 && {(_picks findIf {!((_x select 1) isEqualTo "money")}) > -1}) exitWith {[false,"STR_Evi_Busy"] call _fnc_answer;};

    private _cash = 0;
    private _illegal = []; //Illegal items seized: [class, amount]
    private _vaultInv = (_vault getVariable ["Trunk",[[],0]]) param [0,[]];
    private _inv = if (_kind isEqualTo "target") then {((_sources select 0) getVariable ["Trunk",[[],0]]) param [0,[]]} else {[]};
    private _ground = if (_kind isEqualTo "ground") then {_sources apply {private _i = _x getVariable "item"; [_x,_i select 0,_i select 1,false]}} else {[]};
    {
        _x params ["","_class","_want"];
        _want = floor _want;
        private _got = 0;
        private _isCash = _class isEqualTo "money" && {_kind isEqualTo "ground"};
        if (_isCash || {isClass (missionConfigFile >> "VirtualItems" >> _class)}) then {
            if (_kind isEqualTo "target") then {
                private _i = _inv findIf {(_x param [0,""]) isEqualTo _class};
                if (_i > -1) then {
                    _got = _want min ((_inv select _i) param [1,0]);
                    _inv = [_inv,_class,-_got] call life_fnc_craftList;
                };
            } else {
                {
                    if (_got < _want && {(_x select 1) isEqualTo _class}) then {
                        private _n = (_want - _got) min (_x select 2);
                        _x set [2,(_x select 2) - _n];
                        _x set [3,true];
                        _got = _got + _n;
                    };
                } forEach _ground;
            };
        };
        if (_isCash) then {_cash = _cash + _got;};
        if (_got > 0 && {!_isCash}) then {
            _vaultInv = [_vaultInv,_class,_got] call life_fnc_craftList;
            _count = _count + _got;
            _taken = [_taken,_class,_got] call life_fnc_craftList;
            if ((getNumber (missionConfigFile >> "VirtualItems" >> _class >> "illegal")) isEqualTo 1) then {_illegal pushBack [_class,_got];};
        };
    } forEach _picks;
    if (_count < 1 && {_cash < 1}) exitWith {[false,"STR_Evi_Gone"] call _fnc_answer;};

    private _weight = [_vaultInv] call life_fnc_craftWeight;
    if (_count > 0 && {_weight > ([typeOf _vault] call life_fnc_vehicleWeightCfg)}) exitWith {[false,"STR_Evi_VaultFull"] call _fnc_answer;};

    if (_count > 0) then {_vault setVariable ["Trunk",[_vaultInv,_weight],true];}; //Only cash: the vault doesn't change
    {
        _x params ["_obj","_class","_left","_changed"];
        if (_changed) then {
            if (_left > 0) then {_obj setVariable ["item",[_class,_left],true];} else {deleteVehicle _obj;};
        };
    } forEach _ground;
    if (_kind isEqualTo "target") then {
        private _obj = _sources select 0;
        _obj setVariable ["Trunk",[_inv,[_inv] call life_fnc_craftWeight],true];
        switch (true) do {
            case !((_obj getVariable ["life_placeable",[]]) isEqualTo []): {[_obj] spawn TON_fnc_placeableSave;};
            case ((_obj getVariable ["container_id",-1]) > -1): {[_obj] spawn TON_fnc_updateHouseTrunk;};
            default {if (LIFE_SETTINGS(getNumber,"save_vehicle_virtualItems") isEqualTo 1) then {[_obj,2] spawn TON_fnc_vehicleUpdate;};};
        };
    };
    //Reward. Unprocessed drugs have no price of their own: the processed one's, like the police searches
    private _reward = 0;
    {
        _x params ["_class","_got"];
        private _cfg = missionConfigFile >> "VirtualItems" >> _class;
        if (isText (_cfg >> "processedItem")) then {_cfg = missionConfigFile >> "VirtualItems" >> (getText (_cfg >> "processedItem"));};
        _reward = _reward + (round (_got * ((getNumber (_cfg >> "sellPrice")) max 0) / 2));
    } forEach _illegal;
    if (_cash > 0) then {_taken pushBack ["money",_cash];};
    [_unit,"evidence",_from,_taken] call TON_fnc_policeLogWrite;
    [true,["STR_Evi_Seized","STR_Evi_SeizedReward"] select (_reward > 0),_count,_reward,_cash] call _fnc_answer;
};

//--- Gear. Contents = [weapons, magazines, items, containers]:
//    weapons as weaponsItemsCargo, magazines [class, rounds], items [class], containers (uniforms, vests, backpacks) [class, contents]
private _fnc_read = {
    params ["_from"];
    private _containers = (everyContainer _from) apply {[_x select 0,[_x select 1] call _fnc_read]};
    private _items = (itemCargo _from) apply {[_x]};
    //Uniforms and vests are in both: keep the one with its contents
    {
        private _class = _x select 0;
        private _i = _items findIf {(_x select 0) == _class};
        if (_i > -1) then {_items deleteAt _i;};
    } forEach _containers;
    [weaponsItemsCargo _from,magazinesAmmoCargo _from,_items,_containers]
};
private _fnc_clear = {
    params ["_obj"];
    clearWeaponCargoGlobal _obj;
    clearMagazineCargoGlobal _obj;
    clearItemCargoGlobal _obj;
    clearBackpackCargoGlobal _obj;
};
private _fnc_put = {
    params ["_to","_contents"];
    _contents params ["_weapons","_mags","_items","_containers"];
    {
        //Plain weapon class + its attachments (preset classes would get their own attachments back)
        private _weapon = +_x;
        _weapon set [0,[_weapon select 0] call BIS_fnc_baseWeapon];
        _to addWeaponWithAttachmentsCargoGlobal [_weapon,1];
    } forEach _weapons;
    {_to addMagazineAmmoCargo [_x select 0,1,_x select 1];} forEach _mags;
    {_to addItemCargoGlobal [_x select 0,1];} forEach _items;
    {
        _x params ["_class","_inside"];
        private _before = (everyContainer _to) apply {_x select 1};
        if ((getNumber (configFile >> "CfgVehicles" >> _class >> "isBackpack")) isEqualTo 1) then {
            _to addBackpackCargoGlobal [_class,1];
        } else {
            _to addItemCargoGlobal [_class,1];
        };
        private _new = ((everyContainer _to) apply {_x select 1}) select {!(_x in _before)};
        if (_new isEqualTo []) then {
            [_to,_inside] call _fnc_put; //Can't get at it: its contents go next to it, not lost
        } else {
            [_new select 0] call _fnc_clear; //Some backpacks come filled
            [_new select 0,_inside] call _fnc_put;
        };
    } forEach _containers;
};

//The contents to take from: the source's own (_in = ""), or those of every container of that class in it
private _fnc_inside = {
    params ["_contents","_in"];
    if (_in isEqualTo "") exitWith {[_contents]};
    private _out = [];
    {
        _x params ["_class","_inside"];
        if (_class == _in) then {_out pushBack _inside;};
        _out append ([_inside,_in] call _fnc_inside);
    } forEach (_contents select 3);
    _out
};

//Things inside containers first: a container takes the rest of its contents with it
_picks = (_picks select {!((_x select 3) isEqualTo "")}) + (_picks select {(_x select 3) isEqualTo ""});

private _seized = [[],[],[],[]];
private _changed = [];
{
    private _source = _x;
    private _contents = [_source] call _fnc_read;
    private _took = false;
    {
        private _pick = _x;
        _pick params ["_k","_class","_want","_in"];
        {
            private _from = _x;
            //Items: loose ones and uniforms / vests. Backpacks are containers
            {
                private _part = _x;
                private _list = _from select _part;
                for "_i" from ((count _list) - 1) to 0 step -1 do {
                    if (_want < 1) exitWith {};
                    if (((_list select _i) select 0) == _class) then {
                        (_seized select _part) pushBack (_list deleteAt _i);
                        _want = _want - 1;
                        _count = _count + 1;
                        _took = true;
                    };
                };
            } forEach ([[0],[1],[2,3],[3]] select _k);
        } forEach ([_contents,_in] call _fnc_inside);
        _pick set [2,_want]; //The rest from the next weapon holder
    } forEach _picks;
    if (_took) then {_changed pushBack [_source,_contents];};
} forEach _sources;
if (_count < 1) exitWith {[false,"STR_Evi_Gone"] call _fnc_answer;};

{
    _x params ["_source","_contents"];
    if (_kind isEqualTo "ground") then {
        //Weapon holders disappear when emptied: what's left goes in a new one in the same place
        private _pos = getPosASL _source;
        deleteVehicle _source;
        if ((_contents findIf {!(_x isEqualTo [])}) > -1) then {
            private _holder = createVehicle ["GroundWeaponHolder",ASLToATL _pos,[],0,"CAN_COLLIDE"];
            _holder setPosASL _pos;
            [_holder,_contents] call _fnc_put;
        };
    } else {
        [_source] call _fnc_clear;
        [_source,_contents] call _fnc_put;
        switch (true) do {
            case !((_source getVariable ["life_placeable",[]]) isEqualTo []): {[_source] spawn TON_fnc_placeableSave;};
            case ((_source getVariable ["container_id",-1]) > -1): {[_source] spawn TON_fnc_updateHouseContainers;};
            default {if (LIFE_SETTINGS(getNumber,"save_vehicle_inventory") isEqualTo 1) then {[_source,1] spawn TON_fnc_vehicleUpdate;};};
        };
    };
} forEach _changed;
[_vault,_seized] call _fnc_put;
{
    {_taken = [_taken,_x select 0,1] call life_fnc_craftList;} forEach _x;
} forEach _seized;
[_unit,"evidence",_from,_taken] call TON_fnc_policeLogWrite;
[true,"STR_Evi_Seized",_count] call _fnc_answer;

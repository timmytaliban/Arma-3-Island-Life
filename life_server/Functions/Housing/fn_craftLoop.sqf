#include "\life_server\script_macros.hpp"
/*
    File: fn_craftLoop.sqf

    Description:
    Crafting (Config_Crafting.hpp): works through a workbench's queue, one item at a
    time (started by fn_craft.sqf "start"; only one runs per workbench).
    For each item:
        1. Checks the tools and ingredients are there for one.
        2. Waits the recipe's time (life_craft_current shows the progress). Nothing is used up yet.
           Cancelling the entry stops it here.
        3. Waits while someone has the workbench's storage (trunk) menu open (up to a minute).
        4. Checks again that the tools and ingredients are there and the result fits in the storage.
           Then, in one go: takes the ingredients, puts the result in the Inventory, and saves it
           (fn_placeableSave.sqf). So a crash or restart before this loses nothing.
    An entry that can't go on (missing items, storage full) is removed and its player told.
    Ends when the queue is empty or the workbench is gone (owner left, picked up).

    PARAMETERS:
        0: OBJECT - The workbench
*/
params [["_bench",objNull,[objNull]]];
if (isNull _bench || {_bench getVariable ["life_craft_running",false]}) exitWith {};
_bench setVariable ["life_craft_running",true]; //Server only

private _recipes = missionConfigFile >> "Crafting" >> "Recipes";
private _fnc_first = {(_bench getVariable ["life_craft_queue",[]]) param [0,[]]};
private _fnc_msg = {
    params ["_uid","_key",["_fmt",[]]];
    private _u = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _uid},objNull];
    if (!isNull _u) then {[1,_key,true,_fmt] remoteExecCall ["life_fnc_broadcast",owner _u];};
};
private _fnc_busy = {
    (_bench getVariable ["trunk_in_use",false]) && {
        private _by = _bench getVariable ["trunk_in_use_by",objNull];
        !isNull _by && {alive _by} && {(_by distance _bench) < 10}
    }
};
private _fnc_name = {
    params ["_recipe"];
    private _n = getText (_recipes >> _recipe >> "displayName");
    if (isLocalized _n) then {_n = localize _n;};
    [_n,_recipe] select (_n isEqualTo "")
};
//Remove a queue entry (by id)
private _fnc_drop = {
    params ["_id"];
    private _queue = +(_bench getVariable ["life_craft_queue",[]]);
    private _i = _queue findIf {(_x select 0) isEqualTo _id};
    if (_i > -1) then {_queue deleteAt _i; _bench setVariable ["life_craft_queue",_queue,true];};
};

//Make one: "" = done, "gone" = cancelled meanwhile, otherwise the stringtable key of why not. Run unscheduled (isNil)
private _fnc_complete = {
    params ["_id","_recipe"];
    private _queue = +(_bench getVariable ["life_craft_queue",[]]);
    private _i = _queue findIf {(_x select 0) isEqualTo _id};
    if (_i < 0) exitWith {"gone"};
    private _rCfg = _recipes >> _recipe;
    private _slots = +(_bench getVariable ["life_craft_slots",[[],[]]]);
    if (([_slots select 0,_slots select 1,_recipe] call life_fnc_craftMax) < 1) exitWith {"STR_Craft_Missing"};

    private _ingredients = getArray (_rCfg >> "ingredients");
    (getArray (_rCfg >> "result")) params [["_rItem",""],["_rQty",1]];
    if !(isClass (missionConfigFile >> "VirtualItems" >> _rItem)) exitWith {"STR_Craft_Unknown"};
    private _inv = (_bench getVariable ["Trunk",[[],0]]) param [0,[]];

    //Fits in the storage? (Inventory + Tools + Ingredients, minus what's used up, plus what's made)
    private _used = ([_inv] call life_fnc_craftWeight) + ([_slots select 0] call life_fnc_craftWeight) + ([_slots select 1] call life_fnc_craftWeight);
    private _space = getNumber (missionConfigFile >> "Placeables" >> "Objects" >> ((_bench getVariable ["life_placeable",["",""]]) select 1) >> "storage");
    if ((_used - ([_ingredients apply {[_x param [0,""],(_x param [1,1]) max 1]}] call life_fnc_craftWeight) + ([[[_rItem,_rQty]]] call life_fnc_craftWeight)) > _space) exitWith {"STR_Craft_Full"};

    //Take the ingredients (tools stay), add the result
    private _ing = _slots select 1;
    {_ing = [_ing,_x param [0,""],-((_x param [1,1]) max 1)] call life_fnc_craftList;} forEach _ingredients;
    _slots set [1,_ing];
    _inv = [_inv,_rItem,_rQty max 1] call life_fnc_craftList;
    _bench setVariable ["life_craft_slots",_slots,true];
    _bench setVariable ["Trunk",[_inv,[_inv] call life_fnc_craftWeight],true];

    //Count it
    private _entry = +(_queue select _i);
    _entry set [3,(_entry select 3) + 1];
    if ((_entry select 3) >= (_entry select 2)) then {_queue deleteAt _i;} else {_queue set [_i,_entry];};
    _bench setVariable ["life_craft_queue",_queue,true];
    ""
};

while {!isNull _bench && {!((call _fnc_first) isEqualTo [])}} do {
    (call _fnc_first) params ["_id","_recipe","_total","_made","_name","_uid"];
    private _rName = [_recipe] call _fnc_name;
    private _slots = _bench getVariable ["life_craft_slots",[[],[]]];

    if (!isClass (_recipes >> _recipe) || {([_slots select 0,_slots select 1,_recipe] call life_fnc_craftMax) < 1}) then {
        //Can't make the next one
        [_id] call _fnc_drop;
        [_uid,["STR_Craft_Missing","STR_Craft_Unknown"] select !(isClass (_recipes >> _recipe)),[_rName]] call _fnc_msg;
    } else {
        private _end = serverTime + ((getNumber (_recipes >> _recipe >> "time")) max 1);
        _bench setVariable ["life_craft_current",[_id,_recipe,serverTime,_end],true];
        waitUntil {uiSleep 0.25; isNull _bench || {serverTime >= _end} || {!(((call _fnc_first) param [0,-1]) isEqualTo _id)}};

        //Still this entry (not cancelled)?
        if (!isNull _bench && {((call _fnc_first) param [0,-1]) isEqualTo _id}) then {
            private _wait = serverTime + 60;
            waitUntil {uiSleep 0.5; isNull _bench || {!(call _fnc_busy)} || {serverTime > _wait}};
            if (isNull _bench) exitWith {};

            private _result = "";
            isNil {_result = [_id,_recipe] call _fnc_complete;};
            switch (true) do {
                case (_result isEqualTo "gone"): {};
                case (_result isEqualTo ""): {
                    [_bench] call TON_fnc_placeableSave;
                    if ((_made + 1) >= _total) then {
                        [_uid,"STR_Craft_Done",[_total,_rName]] call _fnc_msg;
                    };
                };
                default {
                    [_id] call _fnc_drop;
                    [_uid,_result,[_rName]] call _fnc_msg;
                };
            };
        };
    };
};

if (!isNull _bench) then {
    _bench setVariable ["life_craft_current",[],true];
    _bench setVariable ["life_craft_running",false];
    //Something was added just as this ended: carry on
    if !((_bench getVariable ["life_craft_queue",[]]) isEqualTo []) then {[_bench] spawn TON_fnc_craftLoop;};
};

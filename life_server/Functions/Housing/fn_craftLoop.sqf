#include "\life_server\script_macros.hpp"
/*
    File: fn_craftLoop.sqf

    Description:
    Crafting (Config_Crafting.hpp): works through a workbench's queue, one item at a
    time (started by fn_craft.sqf "start"; only one runs per workbench).
    Ingredients and tools come from the workbench and the other storages of its
    house (fn_craftSources.sqf); what's made always goes in the workbench.
    For each item:
        1. Checks the tools and ingredients are there for one.
        2. Waits the recipe's time (life_craft_current shows the progress). Nothing is used up yet.
           Cancelling the entry stops it here.
        3. Waits while someone has one of those storages' menus open (T key), and while the
           workbench is too full for what's made. The queue shows why it's waiting
           (life_craft_current status); it carries on by itself, or can be cancelled.
        4. Checks again that the tools and ingredients are there. Then, in one go: takes the
           ingredients (workbench first, then the other storages), puts the result in the
           workbench, and saves every storage that changed. So a crash before this loses nothing.
    An entry whose items are missing is removed and its player told.
    Ends when the queue is empty or the workbench is gone (owner left, picked up).

    PARAMETERS:
        0: OBJECT - The workbench
*/
params [["_bench",objNull,[objNull]]];
if (isNull _bench || {_bench getVariable ["life_craft_running",false]}) exitWith {};
_bench setVariable ["life_craft_running",true]; //Server only

private _recipes = missionConfigFile >> "Crafting" >> "Recipes";
private _fnc_first = {(_bench getVariable ["life_craft_queue",[]]) param [0,[]]};
private _fnc_firstId = {(call _fnc_first) param [0,-1]};
private _fnc_msg = {
    params ["_uid","_key",["_fmt",[]]];
    private _u = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _uid},objNull];
    if (!isNull _u) then {[1,_key,true,_fmt] remoteExecCall ["life_fnc_broadcast",owner _u];};
};
//Someone has one of the storages' menus open: that menu changes the storage on their side
private _fnc_busy = {
    params ["_sources"];
    (_sources findIf {
        (_x getVariable ["trunk_in_use",false]) && {
            private _by = _x getVariable ["trunk_in_use_by",objNull];
            !isNull _by && {alive _by} && {(_by distance _x) < 10}
        }
    }) > -1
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
//Save a storage: placeables (workbench etc.) or storage boxes
private _fnc_save = {
    params ["_obj"];
    if ((_obj getVariable ["life_placeable",[]]) isEqualTo []) then {
        [_obj] call TON_fnc_updateHouseTrunk;
    } else {
        [_obj] call TON_fnc_placeableSave;
    };
};

//Make one: "" = done, "gone" = cancelled meanwhile, otherwise the stringtable key of why not.
//Run unscheduled (isNil). Sets _changed (the storages to save).
private _fnc_complete = {
    params ["_id","_recipe"];
    private _queue = +(_bench getVariable ["life_craft_queue",[]]);
    private _i = _queue findIf {(_x select 0) isEqualTo _id};
    if (_i < 0) exitWith {"gone"};
    private _rCfg = _recipes >> _recipe;
    private _sources = [_bench] call life_fnc_craftSources;
    if (([[_sources] call life_fnc_craftStock,_recipe] call life_fnc_craftMax) < 1) exitWith {"STR_Craft_Missing"};

    private _ingredients = getArray (_rCfg >> "ingredients");
    (getArray (_rCfg >> "result")) params [["_rItem",""],["_rQty",1]];
    if !(isClass (missionConfigFile >> "VirtualItems" >> _rItem)) exitWith {"STR_Craft_Unknown"};

    //Take the ingredients (tools stay): workbench first, then the other storages
    private _invs = _sources apply {+((_x getVariable ["Trunk",[[],0]]) param [0,[]])};
    private _touched = _sources apply {false};
    {
        _x params [["_item",""],["_qty",1]];
        private _left = _qty max 1;
        {
            if (_left < 1) exitWith {};
            private _list = _invs select _forEachIndex;
            private _j = _list findIf {(_x param [0,""]) isEqualTo _item};
            if (_j > -1) then {
                private _n = _left min (((_list select _j) param [1,0]) max 0);
                if (_n > 0) then {
                    _invs set [_forEachIndex,[_list,_item,-_n] call life_fnc_craftList];
                    _touched set [_forEachIndex,true];
                    _left = _left - _n;
                };
            };
        } forEach _sources;
    } forEach _ingredients;

    //The result goes in the workbench: does it fit?
    private _benchInv = [_invs select 0,_rItem,_rQty max 1] call life_fnc_craftList;
    private _weight = [_benchInv] call life_fnc_craftWeight;
    private _space = getNumber (missionConfigFile >> "Placeables" >> "Objects" >> ((_bench getVariable ["life_placeable",["",""]]) select 1) >> "storage");
    if (_weight > _space) exitWith {"STR_Craft_WaitFull"};
    _invs set [0,_benchInv];
    _touched set [0,true];

    {
        if (_touched select _forEachIndex) then {
            private _list = _invs select _forEachIndex;
            _x setVariable ["Trunk",[_list,[_list] call life_fnc_craftWeight],true];
            _changed pushBack _x;
        };
    } forEach _sources;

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
    private _stock = [[_bench] call life_fnc_craftSources] call life_fnc_craftStock;

    if (!isClass (_recipes >> _recipe) || {([_stock,_recipe] call life_fnc_craftMax) < 1}) then {
        //Can't make the next one
        [_id] call _fnc_drop;
        [_uid,["STR_Craft_Missing","STR_Craft_Unknown"] select !(isClass (_recipes >> _recipe)),[_rName]] call _fnc_msg;
    } else {
        private _start = serverTime;
        private _end = _start + ((getNumber (_recipes >> _recipe >> "time")) max 1);
        _bench setVariable ["life_craft_current",[_id,_recipe,_start,_end,""],true];
        waitUntil {uiSleep 0.25; isNull _bench || {serverTime >= _end} || {!((call _fnc_firstId) isEqualTo _id)}};

        //Finish it: wait (showing why) while a storage is open or the workbench is full
        private _result = "gone";
        private _status = "";
        private _toldFull = false;
        while {!isNull _bench && {(call _fnc_firstId) isEqualTo _id}} do {
            _result = "STR_Craft_WaitBusy";
            if !([[_bench] call life_fnc_craftSources] call _fnc_busy) then {
                private _changed = [];
                isNil {_result = [_id,_recipe] call _fnc_complete;};
                if (_result isEqualTo "") then {{[_x] call _fnc_save;} forEach _changed;};
            };
            if !(_result in ["STR_Craft_WaitBusy","STR_Craft_WaitFull"]) exitWith {};
            if !(_result isEqualTo _status) then {
                _status = _result;
                _bench setVariable ["life_craft_current",[_id,_recipe,_start,_end,_status],true];
            };
            if (_result isEqualTo "STR_Craft_WaitFull" && {!_toldFull}) then {
                _toldFull = true;
                [_uid,"STR_Craft_Full",[_rName]] call _fnc_msg;
            };
            uiSleep 1;
            _result = "gone";
        };

        switch (true) do {
            case (_result isEqualTo "gone"): {};
            case (_result isEqualTo ""): {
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

if (!isNull _bench) then {
    _bench setVariable ["life_craft_current",[],true];
    _bench setVariable ["life_craft_running",false];
    //Something was added just as this ended: carry on
    if !((_bench getVariable ["life_craft_queue",[]]) isEqualTo []) then {[_bench] spawn TON_fnc_craftLoop;};
};

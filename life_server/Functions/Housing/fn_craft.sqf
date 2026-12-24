#include "\life_server\script_macros.hpp"
/*
    File: fn_craft.sqf

    Description:
    Crafting (Config_Crafting.hpp): a request from the workbench menu (client
    core\placeables\fn_craftMenu.sqf). Everything that changes a workbench's
    storage, tools, ingredients or queue happens here on the server, so two
    players at one workbench can't duplicate items.

    The workbench's variables (all set here / in fn_craftLoop.sqf, public):
        Trunk              Inventory: [[[item, amount], ...], weight] (the normal storage)
        life_craft_slots   [tools, ingredients], each [[item, amount], ...]. Saved with it (fn_placeableSave.sqf)
        life_craft_queue   [[id, recipe, amount, made, player name, player UID], ...]. The first is being made
        life_craft_current [id, recipe, start serverTime, end serverTime] or []: the item being made now

    Modes:
        "move"   [item, amount, true]           Inventory -> Tools (crafting tools) or Ingredients (anything else)
                 [item, amount, false, column]  Tools (0) / Ingredients (1) -> Inventory
                 Up to the amount there is. Refused while someone has its storage (trunk) menu open.
        "start"  [recipe, amount]  Add to the queue, if the tools and ingredients are there for all of it
        "cancel" [queue id]        Remove a queue entry (nothing is used up)

    PARAMETERS:
        0: STRING - Mode
        1: OBJECT - The player
        2: OBJECT - The workbench
        3: ARRAY  - Arguments (above)
*/
params [["_mode","",[""]],["_unit",objNull,[objNull]],["_bench",objNull,[objNull]],["_args",[],[[]]]];

if (isNull _unit || {!isPlayer _unit} || {!alive _unit} || {isNull _bench}) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo (owner _unit))}) exitWith {};
private _owner = owner _unit;
private _fnc_msg = {
    params ["_key",["_fmt",[]]];
    [1,_key,true,_fmt] remoteExecCall ["life_fnc_broadcast",_owner];
};

private _data = _bench getVariable ["life_placeable",[]];
if (_data isEqualTo []) exitWith {};
private _typeCfg = missionConfigFile >> "Placeables" >> "Objects" >> (_data select 1);
if !((getNumber (_typeCfg >> "crafting")) isEqualTo 1) exitWith {};
//At the workbench (inside the house: only people who got in can use it)
if ((_unit distance _bench) > 5) exitWith {["STR_Craft_TooFar"] call _fnc_msg;};
private _cfg = missionConfigFile >> "Crafting";

//Someone has its storage (trunk) menu open: that menu changes the storage on their side
private _fnc_busy = {
    (_bench getVariable ["trunk_in_use",false]) && {
        private _by = _bench getVariable ["trunk_in_use_by",objNull];
        !isNull _by && {alive _by} && {(_by distance _bench) < 10}
    }
};

switch (_mode) do {
    case "move": {
        _args params [["_item","",[""]],["_qty",0,[0]],["_toSlots",true,[true]],["_from",0,[0]]];
        _qty = floor _qty;
        if (_qty < 1 || {!isClass (missionConfigFile >> "VirtualItems" >> _item)} || {!(_from in [0,1])}) exitWith {};
        if (call _fnc_busy) exitWith {["STR_Craft_StorageInUse"] call _fnc_msg;};

        private _inv = (_bench getVariable ["Trunk",[[],0]]) param [0,[]];
        private _slots = +(_bench getVariable ["life_craft_slots",[[],[]]]);
        private _fnc_have = {
            params ["_list"];
            private _i = _list findIf {(_x param [0,""]) isEqualTo _item};
            if (_i < 0) then {0} else {(_list select _i) param [1,0]}
        };

        if (_toSlots) then {
            private _n = _qty min ([_inv] call _fnc_have);
            if (_n < 1) exitWith {};
            private _col = [1,0] select ((getNumber (missionConfigFile >> "VirtualItems" >> _item >> "craftingTool")) isEqualTo 1);
            _inv = [_inv,_item,-_n] call life_fnc_craftList;
            _slots set [_col,[_slots select _col,_item,_n] call life_fnc_craftList];
        } else {
            private _n = _qty min ([_slots select _from] call _fnc_have);
            if (_n < 1) exitWith {};
            _slots set [_from,[_slots select _from,_item,-_n] call life_fnc_craftList];
            _inv = [_inv,_item,_n] call life_fnc_craftList;
        };

        //Same total weight (it only moves within the workbench)
        _bench setVariable ["Trunk",[_inv,[_inv] call life_fnc_craftWeight],true];
        _bench setVariable ["life_craft_slots",_slots,true];
        [_bench] spawn TON_fnc_placeableSave;
    };

    case "start": {
        _args params [["_recipe","",[""]],["_amount",1,[0]]];
        _amount = floor _amount;
        private _rCfg = _cfg >> "Recipes" >> _recipe;
        if !(isClass _rCfg) exitWith {["STR_Craft_Unknown"] call _fnc_msg;};
        if (_amount < 1) exitWith {};
        private _maxAmount = (getNumber (_cfg >> "maxAmount")) max 1;
        if (_amount > _maxAmount) exitWith {["STR_Craft_MaxAmount",[_maxAmount]] call _fnc_msg;};
        private _queue = +(_bench getVariable ["life_craft_queue",[]]);
        private _maxQueue = (getNumber (_cfg >> "maxQueue")) max 1;
        if (count _queue >= _maxQueue) exitWith {["STR_Craft_QueueFull",[_maxQueue]] call _fnc_msg;};

        //Enough tools and ingredients for all of it (checked again for each item, fn_craftLoop.sqf)
        private _slots = _bench getVariable ["life_craft_slots",[[],[]]];
        private _can = [_slots select 0,_slots select 1,_recipe] call life_fnc_craftMax;
        if (_can < _amount) exitWith {["STR_Craft_NotEnough",[_can min _maxAmount]] call _fnc_msg;};

        life_craft_nextId = (missionNamespace getVariable ["life_craft_nextId",0]) + 1;
        _queue pushBack [life_craft_nextId,_recipe,_amount,0,_unit getVariable ["realname",name _unit],getPlayerUID _unit];
        _bench setVariable ["life_craft_queue",_queue,true];
        [_bench] spawn TON_fnc_craftLoop;
    };

    case "cancel": {
        _args params [["_id",-1,[0]]];
        private _queue = +(_bench getVariable ["life_craft_queue",[]]);
        private _i = _queue findIf {(_x select 0) isEqualTo _id};
        if (_i < 0) exitWith {};
        _queue deleteAt _i;
        _bench setVariable ["life_craft_queue",_queue,true];
        ["STR_Craft_Cancelled"] call _fnc_msg;
    };
};

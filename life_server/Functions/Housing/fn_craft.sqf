#include "\life_server\script_macros.hpp"
/*
    File: fn_craft.sqf

    Description:
    Crafting (Config_Crafting.hpp): a request from the workbench menu (client
    core\placeables\fn_craftMenu.sqf). Everything that changes a workbench's
    queue happens here on the server, so two players at one workbench can't
    duplicate items. Recipes use what's in the workbench and the other storages of
    its house (fn_craftSources.sqf, the Inventory). Crafting
    tools (craftingTool = 1, Config_vItems.hpp) are needed but not used up.

    The workbench's variables (all set here / in fn_craftLoop.sqf, public):
        Trunk              Inventory: [[[item, amount], ...], weight] (the normal storage)
        life_craft_queue   [[id, recipe, amount, made, player name, player UID], ...]. The first is being made
        life_craft_current [id, recipe, start serverTime, end serverTime, status] or []: the item being made now.
                           status: "" = crafting, otherwise the stringtable key of why it's waiting
                           (STR_Craft_WaitFull: the workbench is full, STR_Craft_WaitBusy: a storage is open)

    Modes:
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

switch (_mode) do {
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
        private _can = [[[_bench] call life_fnc_craftSources] call life_fnc_craftStock,_recipe] call life_fnc_craftMax;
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

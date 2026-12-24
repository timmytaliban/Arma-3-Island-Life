/*
    File: fn_craftMax.sqf

    Description:
    Crafting (Config_Crafting.hpp): how many times a recipe can be made from a
    workbench's storage. Tools must be there (they aren't used up); 0 if one is
    missing. If an item is both a tool and an ingredient of the recipe, the tool's
    amount is kept back. A recipe without ingredients gives 999999. Used by the
    workbench menu (fn_craftMenu.sqf) and the server (fn_craft.sqf / fn_craftLoop.sqf).

    PARAMETERS:
        0: ARRAY  - The storage [[virtual item, amount], ...] (Trunk select 0)
        1: STRING - Recipe class

    RETURNS:
        NUMBER
*/
params [["_inv",[],[[]]],["_recipe","",[""]]];
private _cfg = missionConfigFile >> "Crafting" >> "Recipes" >> _recipe;
if !(isClass _cfg) exitWith {0};

private _fnc_have = {
    params ["_list","_item"];
    private _i = _list findIf {(_x param [0,""]) isEqualTo _item};
    if (_i < 0) then {0} else {(_list select _i) param [1,0]}
};

private _tools = getArray (_cfg >> "tools");
private _max = 999999;
{
    _x params [["_item",""],["_qty",1]];
    if (([_inv,_item] call _fnc_have) < (_qty max 1)) exitWith {_max = 0;};
} forEach _tools;

if (_max > 0) then {
    {
        _x params [["_item",""],["_qty",1]];
        private _have = ([_inv,_item] call _fnc_have) - ([_tools,_item] call _fnc_have);
        _max = _max min (floor ((_have max 0) / (_qty max 1)));
    } forEach (getArray (_cfg >> "ingredients"));
};
_max

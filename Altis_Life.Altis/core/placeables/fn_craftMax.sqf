/*
    File: fn_craftMax.sqf

    Description:
    Crafting (Config_Crafting.hpp): how many times a recipe can be made with these
    tools and ingredients. 0 if a tool is missing. A recipe without ingredients
    gives 999999. Used by the workbench menu (fn_craftMenu.sqf) and the server
    (fn_craft.sqf / fn_craftLoop.sqf).

    PARAMETERS:
        0: ARRAY  - Tools       [[virtual item, amount], ...]
        1: ARRAY  - Ingredients [[virtual item, amount], ...]
        2: STRING - Recipe class

    RETURNS:
        NUMBER
*/
params [["_tools",[],[[]]],["_ingredients",[],[[]]],["_recipe","",[""]]];
private _cfg = missionConfigFile >> "Crafting" >> "Recipes" >> _recipe;
if !(isClass _cfg) exitWith {0};

private _fnc_have = {
    params ["_list","_item"];
    private _i = _list findIf {(_x param [0,""]) isEqualTo _item};
    if (_i < 0) then {0} else {(_list select _i) param [1,0]}
};

private _max = 999999;
{
    _x params [["_item",""],["_qty",1]];
    if (([_tools,_item] call _fnc_have) < (_qty max 1)) exitWith {_max = 0;};
} forEach (getArray (_cfg >> "tools"));

if (_max > 0) then {
    {
        _x params [["_item",""],["_qty",1]];
        _max = _max min (floor (([_ingredients,_item] call _fnc_have) / (_qty max 1)));
    } forEach (getArray (_cfg >> "ingredients"));
};
_max

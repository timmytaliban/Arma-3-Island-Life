/*
    File: fn_craftList.sqf

    Description:
    Crafting: adds to / takes from a list of virtual items. Never goes below 0;
    items that reach 0 are dropped from the list. Returns a new list (the one
    passed in isn't changed).

    PARAMETERS:
        0: ARRAY  - [[virtual item, amount], ...]
        1: STRING - Virtual item
        2: NUMBER - Amount to add (negative = take)

    RETURNS:
        ARRAY - The new list
*/
params [["_list",[],[[]]],["_item","",[""]],["_delta",0,[0]]];
private _out = +_list;
private _i = _out findIf {(_x param [0,""]) isEqualTo _item};
if (_i < 0) then {
    if (_delta > 0) then {_out pushBack [_item,_delta];};
} else {
    private _n = (((_out select _i) param [1,0]) + _delta) max 0;
    if (_n > 0) then {_out set [_i,[_item,_n]];} else {_out deleteAt _i;};
};
_out

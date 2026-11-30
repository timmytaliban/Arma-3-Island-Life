/*
    File: fn_buffRemove.sqf

    Description:
    Ends a buff on THIS player early (e.g. an antidote), or all of them.

    PARAMETERS:
        0: STRING - (Optional) Buff class. Leave out to end every buff

    EXAMPLES:
        ["steroids"] call life_fnc_buffRemove;
        [] call life_fnc_buffRemove;
*/
params [["_buff","",[""]]];

if (_buff isEqualTo "") then {
    life_buffs = [];
} else {
    life_buffs = life_buffs select {!((_x select 0) isEqualTo _buff)};
};
[] call life_fnc_buffRefresh;

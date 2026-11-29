/*
    File: fn_survivalModifier.sqf

    Description:
    Speeds up or slows down how fast THIS player gets thirsty / hungry, for a
    while. Meant for usable items (e.g. drugs): call it from the item's code in
    fn_useItem.sqf. The survival loop (fn_survival.sqf) multiplies the normal
    rate by every active modifier, and removes them when they run out or the
    player dies.

    Using the same id again replaces that modifier (so taking the same drug
    twice refreshes it instead of stacking). Different ids stack (multiply).

    PARAMETERS:
        0: STRING - Id, e.g. the item's class name ("cocaine")
        1: NUMBER - Thirst rate multiplier: 1 = normal, 2 = twice as fast, 0.5 = half as fast, 0 = no thirst
        2: NUMBER - Hunger rate multiplier (same as above)
        3: NUMBER - How long it lasts, in seconds (-1 = until the player dies)

    EXAMPLES:
        ["cocaine",2,0.5,300] call life_fnc_survivalModifier;  //5 min: thirsty twice as fast, hungry half as fast
        ["cocaine"] call life_fnc_survivalModifier;             //Remove it early (no multipliers = remove)

    RETURNS:
        Nothing. Read the current totals with life_fnc_survivalRates: [thirst multiplier, hunger multiplier]
*/
params [
    ["_id","",[""]],
    ["_thirstMult",-1,[0]],
    ["_hungerMult",-1,[0]],
    ["_duration",-1,[0]]
];
if (_id isEqualTo "") exitWith {};

//[id, thirst multiplier, hunger multiplier, expires at (time), -1 = until death]
private _index = life_survival_mods findIf {(_x select 0) isEqualTo _id};
if (_index > -1) then {life_survival_mods deleteAt _index;};

//Called with just an id: remove it
if (_thirstMult < 0 && {_hungerMult < 0}) exitWith {};

//Only one multiplier given: the other one stays normal
if (_thirstMult < 0) then {_thirstMult = 1;};
if (_hungerMult < 0) then {_hungerMult = 1;};

life_survival_mods pushBack [_id, _thirstMult max 0, _hungerMult max 0, [-1, time + _duration] select (_duration > 0)];

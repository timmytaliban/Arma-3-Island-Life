/*
    File: fn_buffCanApply.sqf

    Description:
    Checks whether THIS player can get a buff right now (Config_Buffs.hpp
    rules: blockedBy[], reuse = "block"). Check before taking the item so it
    isn't used up for nothing.

    PARAMETERS:
        0: STRING - Buff class (Config_Buffs.hpp)

    RETURNS:
        STRING - "" if it can, otherwise the reason to show the player
*/
params [["_buff","",[""]]];

private _cfg = missionConfigFile >> "Buffs" >> _buff;
if !(isClass _cfg) exitWith {"Unknown buff: " + _buff};

private _fnc_name = {
    params ["_class"];
    private _name = getText (missionConfigFile >> "Buffs" >> _class >> "displayName");
    if (isLocalized _name) then {localize _name} else {[_class,_name] select !(_name isEqualTo "")}
};

private _active = life_buffs apply {_x select 0};

//Blocked by an active buff
private _blocker = (getArray (_cfg >> "blockedBy")) findIf {_x in _active};
if (_blocker > -1) exitWith {
    format [localize "STR_Buff_Blocked",[_buff] call _fnc_name,[(getArray (_cfg >> "blockedBy")) select _blocker] call _fnc_name]
};

//Already active and can't be reused
if (_buff in _active && {(toLower getText (_cfg >> "reuse")) isEqualTo "block"}) exitWith {
    format [localize "STR_Buff_AlreadyActive",[_buff] call _fnc_name]
};

""

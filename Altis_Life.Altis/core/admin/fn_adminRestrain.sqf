#include "..\..\script_macros.hpp"
/*
    File: fn_adminRestrain.sqf

    Description:
    Restrains the player selected in the admin menu's player list, the same
    way a cop does (fn_restrainAction.sqf / fn_restrain.sqf). If they're
    already restrained, unrestrains them instead (fn_unrestrain.sqf).
    Works on yourself too (e.g. to unrestrain yourself: Y opens the admin menu while restrained).
*/
if (FETCH_CONST(life_adminlevel) < 1) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

private _unit = [] call life_fnc_adminTarget; //Selected player (admin menu list, or the Super Admin Menu's if that's open)
if (isNil "_unit" || {isNull _unit}) exitWith {hint localize "STR_ANOTF_SelectPlayer";};
if (!alive _unit) exitWith {hint localize "STR_ANOTF_PlayerDead";};

private _name = _unit getVariable ["realname",name _unit];

if (_unit getVariable ["restrained",false]) then {
    _unit setVariable ["restrained",false,true];
    _unit setVariable ["Escorting",false,true];
    _unit setVariable ["transporting",false,true];
    _unit setVariable ["ziptied",false,true];
    _unit setVariable ["restrainedDown",false,true];
    detach _unit;
    hint format [localize "STR_ANOTF_Unrestrained",_name];
} else {
    _unit setVariable ["playerSurrender",false,true];
    _unit setVariable ["restrained",true,true];
    [player] remoteExec ["life_fnc_restrain",_unit];
    hint format [localize "STR_ANOTF_Restrained",_name];
};

#include "..\..\script_macros.hpp"
/*
    File: fn_adminKill.sqf

    Description:
    Kills the player selected in the admin menu's player list.
*/
if (FETCH_CONST(life_adminlevel) < 4) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

private _unit = lbData[2902,lbCurSel (2902)];
_unit = call compile format ["%1", _unit];
if (isNil "_unit") exitWith {hint localize "STR_ANOTF_SelectPlayer";};
if (isNull _unit) exitWith {hint localize "STR_ANOTF_SelectPlayer";};
if (_unit == player) exitWith {hint localize "STR_ANOTF_Error";};
if (!alive _unit) exitWith {hint localize "STR_ANOTF_PlayerDead";};

_unit setDamage 1; //setDamage works on remote units (and ignores god mode / allowDamage)
hint format [localize "STR_ANOTF_Killed",_unit getVariable ["realname",name _unit]];

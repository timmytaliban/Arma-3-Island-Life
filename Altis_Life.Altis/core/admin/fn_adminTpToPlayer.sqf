#include "..\..\script_macros.hpp"
/*
    File: fn_adminTpToPlayer.sqf

    Description:
    Teleports the admin to the player selected in the admin menu's player list.
    If that player is in a vehicle with a free seat, the admin is put in it;
    otherwise the admin is placed next to them.
*/
if (FETCH_CONST(life_adminlevel) < 1) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

private _target = [] call life_fnc_adminTarget; //Selected player (admin menu list, or the Super Admin Menu's if that's open)
if (isNil "_target" || {isNull _target}) exitWith {hint localize "STR_ANOTF_SelectPlayer";};
if (_target == player) exitWith {hint localize "STR_ANOTF_Error";};

if !(isNull objectParent player) then {moveOut player;};

private _veh = vehicle _target;
if (!(_veh isEqualTo _target) && {(_veh emptyPositions "") > 0}) then {
    player moveInAny _veh;
} else {
    //Just behind the player, or beside their vehicle if it's full
    private _pos = if (_veh isEqualTo _target) then {
        _target modelToWorld [0,-1.5,0]
    } else {
        _veh modelToWorld [((boundingBoxReal _veh) select 1 select 0) + 1.5, 0, 0]
    };
    player setPosASL (AGLToASL _pos);
    player setDir (player getDir _target);
};

hint format [localize "STR_ANOTF_TpToPlayer",_target getVariable ["realname",name _target]];

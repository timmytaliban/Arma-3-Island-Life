#include "..\..\script_macros.hpp"
/*
    File: fn_adminHeal.sqf

    Description:
    Fully heals the player selected in the admin menu's player list:
    damage, hunger, thirst, and removes being tazed or restrained.
    Hunger, thirst etc. live on that player's machine, so this goes through
    the server (TON_fnc_adminHeal), which checks your admin level and runs
    fn_adminHealReceive.sqf on them.
*/
if (FETCH_CONST(life_adminlevel) < 1) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

private _unit = [] call life_fnc_adminTarget; //Selected player (admin menu list, or the Super Admin Menu's if that's open)
if (isNil "_unit") exitWith {hint localize "STR_ANOTF_SelectPlayer";};
if (isNull _unit) exitWith {hint localize "STR_ANOTF_SelectPlayer";};
if (!alive _unit) exitWith {hint localize "STR_ANOTF_PlayerDead";};

if (_unit isEqualTo player) exitWith {[""] call life_fnc_adminHealReceive;};

[player,_unit] remoteExec ["TON_fnc_adminHeal",RSERV];
hint format [localize "STR_ANOTF_Healed",_unit getVariable ["realname",name _unit]];

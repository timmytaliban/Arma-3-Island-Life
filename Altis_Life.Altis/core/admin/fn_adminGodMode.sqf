#include "..\..\script_macros.hpp"
/*
    File: fn_adminGodMode.sqf
    Author: Tobias 'Xetoxyc' Sittenauer

    Description: Enables God mode for Admin
*/

if (FETCH_CONST(life_adminlevel) < 2) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

//The admin menu stays open; fn_adminExecute.sqf refreshes the list so God Mode shows green when on

if (life_god) then {
    life_god = false;
    ["STR_Admin_God",false] call life_fnc_adminToggleMsg;
    player allowDamage true;
} else {
    life_god = true;
    ["STR_Admin_God",true] call life_fnc_adminToggleMsg;
    player allowDamage false;
};
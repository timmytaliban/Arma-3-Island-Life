#include "..\..\script_macros.hpp"
/*
    File: fn_adminHealSelf.sqf

    Description:
    Fully heals the admin using the menu: damage, hunger, thirst, and
    removes being tazed or restrained (fn_adminHealReceive.sqf).
*/
if (FETCH_CONST(life_adminlevel) < 3) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

[""] call life_fnc_adminHealReceive;

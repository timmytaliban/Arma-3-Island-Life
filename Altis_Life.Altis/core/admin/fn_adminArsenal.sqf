#include "..\..\script_macros.hpp"
/*
    File: fn_adminArsenal.sqf

    Description:
    Opens the full Virtual Arsenal for the admin.
*/
if (FETCH_CONST(life_adminlevel) < 3) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

closeDialog 0;
["Open", true] spawn BIS_fnc_arsenal;

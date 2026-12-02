#include "..\..\script_macros.hpp"
/*
    File: fn_adminWanted.sqf

    Description:
    Opens the police Wanted Menu (wanted_list.hpp / fn_wantedMenu.sqf) for an
    admin, even if they aren't a cop. While it's open in admin mode, adding
    or pardoning someone announces it to the whole server
    (fn_wantedAddP.sqf / fn_pardon.sqf). Admin mode ends when the menu closes.
*/
#define MIN_ADMIN_LEVEL 1

if (FETCH_CONST(life_adminlevel) < MIN_ADMIN_LEVEL) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

life_admin_wantedMode = true;
[] call life_fnc_wantedMenu;
